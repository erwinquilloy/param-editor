--[[
  Param Editor: your own list (setting "Parameter list" = User), as OmniDeck's PARAMS page reads it.
  Loaded only in User mode. One params.txt beside the editor, a part per flight controller / vehicle:

    @plane  @copter  @rover        ArduPilot (rows before any @ line are the plane's)
    @px4_copter  @px4_plane        PX4 (a VTOL reads @px4_plane, then @px4_copter as "MC ..." groups)
    @inav  @bf                     INAV, Betaflight
    [GROUP]  /  [GROUP] flight     the rows below go to this tab ("flight" is OmniDeck's in-flight mark;
                                   here Air edits decides)
    NAME | label | step | min | max | unit | options      only NAME is needed

  A built-in name keeps everything its row has (options, the arming-check editor, INAV's scale,
  Betaflight's block); the line may set its label, step and unit (ArduPilot / PX4 also min and max;
  PX4 options as value:name pairs "1:Hold,2:Return"). Other names: ArduPilot, PX4 and INAV read them
  as they are; Betaflight has only its own settings (other names are skipped). At most 100 rows.

  Returns function(text, parts, each, o) -> list module { GROUPS, QG, rows(g) }, "Your list: ..." text,
  or nil when the parts have no rows.
    parts  { { "plane", "" } } or { { "px4_plane", "" }, { "px4_copter", "MC " } } (part, group prefix)
    each   each(fn) calls fn(row) for every built-in row
    o      up (names upper case), ni (where the name is in a row: 1, Betaflight's 2), new (other names
           allowed), minmax, opts (PX4 options), inav (new rows get INAV's scale k = 1)
]]
local function trim(s) return (string.match(s, "^%s*(.-)%s*$")) end
local function decOf(step)
  local f = string.match(string.format("%.4f", step), "%.(%d+)$") or ""
  return #(string.gsub(f, "0+$", ""))
end

return function(text, parts, each, o)
  local sel = {}
  for i, p in ipairs(parts) do sel[p[1]] = i end
  -- 1) the lines of the parts wanted, with their line numbers
  local lines, cur, ln = {}, "plane", 0
  for line in string.gmatch(text .. "\n", "([^\n]*)\n") do
    ln = ln + 1
    line = trim(string.gsub(string.gsub(line, "\r", ""), "#.*$", ""))
    local at = string.match(line, "^@%s*([%w_]+)$")
    if at then cur = string.lower(at)
    elseif line ~= "" and sel[cur] then lines[#lines + 1] = { sel[cur], ln, line } end
  end
  -- 2) the names in them, then only those built-in rows (copied)
  local need, ni = {}, o.ni
  for _, l in ipairs(lines) do
    if string.sub(l[3], 1, 1) ~= "[" then
      local n = trim(string.match(l[3], "^([^|]*)"))
      need[o.up and string.upper(n) or string.lower(n)] = true
    end
  end
  local have = {}
  each(function(r)
    local n = r[ni]
    if need[n] and not have[n] then
      local c = {}
      for k, v in pairs(r) do c[k] = v end
      have[n] = c
    end
  end)
  -- 3) the list
  local G, by, used, skipped, bad, nrows = {}, {}, {}, 0, nil, 0
  local grp, prefix, part = "OTHER", "", nil
  for _, l in ipairs(lines) do
    if l[1] ~= part then part, grp, prefix = l[1], "OTHER", parts[l[1]][2] or "" end
    local s = l[3]
    local g, rest = string.match(s, "^%[([^%]]*)%](.*)$")
    if g then
      rest = string.lower(trim(rest))
      if trim(g) == "" or (rest ~= "" and rest ~= "flight") then skipped, bad = skipped + 1, bad or l[2]
      else grp = string.sub(prefix .. string.upper(trim(g)), 1, 12) end
    else
      local f = {}
      for x in string.gmatch(s .. "|", "([^|]*)|") do f[#f + 1] = trim(x) end
      local name = o.up and string.upper(f[1]) or string.lower(f[1])
      local step, mn, mx = tonumber(f[3] or ""), tonumber(f[4] or ""), tonumber(f[5] or "")
      local okName = #name <= (o.up and 16 or 40)   -- BF: simplified_dterm_filter_multiplier = 34
        and string.match(name, o.up and "^[A-Z][A-Z0-9_]*$" or "^[a-z][a-z0-9_]*$")
      local b = have[name]
      if not okName or used[name] or nrows >= 100 or (not b and not o.new)
         or ((f[3] or "") ~= "" and not (step and step > 0))
         or ((f[4] or "") ~= "" and not mn) or ((f[5] or "") ~= "" and not mx) then
        skipped, bad = skipped + 1, bad or l[2]
      else
        local r = b or { name, name, "", nil, nil, 1, nil, free = true, k = o.inav and 1 or nil }
        used[name] = true
        if (f[2] or "") ~= "" then r[ni + 1] = f[2] end
        if step then
          r[ni + 5], r[ni + 6] = step, decOf(step)
          if r.free then r.st, r.dec = step, decOf(step) end
        end
        if (f[6] or "") ~= "" then r[ni + 2] = f[6] end
        if o.minmax then
          if mn then r[ni + 3] = mn end
          if mx then r[ni + 4] = mx end
        end
        if o.opts and (f[7] or "") ~= "" then   -- PX4: "1:Hold,2:Return"
          local names, vs = {}, {}
          for v, nm in string.gmatch(f[7], "(%-?%d+)%s*:%s*([^,]+)") do vs[#vs + 1] = tonumber(v) names[#names + 1] = trim(nm) end
          if #vs > 0 then r[ni + 7], r[ni + 9], r.free = table.concat(names, "|"), vs, nil end
        end
        if ni == 2 then r[1] = grp end   -- Betaflight's rows carry their group
        if not by[grp] then
          if #G >= 14 then grp = G[#G] else G[#G + 1] = grp by[grp] = {} end
        end
        local t = by[grp]
        t[#t + 1] = r
        nrows = nrows + 1
      end
    end
  end
  if nrows == 0 then return nil end
  local info = "Your list: params.txt @" .. parts[1][1]
  if skipped > 0 then info = info .. " (" .. skipped .. " skipped, line " .. bad .. ")" end
  return { GROUPS = G, QG = {}, rows = function(g) return by[g] or {} end }, info
end
