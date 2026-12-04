#!/usr/bin/env python3
"""The Param Editor's vehicle lists, made from OmniDeck's built-in lists (the colour widget's
cplist.lua / rplist.lua / px4clist.lua / px4plist.lua, which are checked against ArduPilot 4.7.3's and
PX4 1.17's parameter metadata there), in the Param Editor's row layout:

    { name, label, unit, min, max, step, decimals, options, kind, values }
      options  "a|b|c": shown by name; values nil = 0, 1, 2 ..., else values[i] is option i (PX4's gaps)
      kind     "bits" = ARMING_SKIPCHK check-by-check editor

    clist.lua   ArduCopter and helicopters        rlist.lua   Rover and boats
    px4c.lua    PX4 multicopter                   px4p.lua    PX4 fixed wing
    px4v.lua    PX4 VTOL: the plane groups, then the copter rows the plane list lacks, groups "MC ..."

    python tools/gen_lists.py [path to OmniDeck's targets/edgetx/WIDGETS/OmniDeck]
"""
import os
import sys

from lupa import lua54

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'src', 'common')
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', '..', 'omnideck-params', 'targets', 'edgetx',
                                                         'WIDGETS', 'OmniDeck')


def load(fname):
    L = lua54.LuaRuntime()
    L.execute('OD_ENV = _ENV')
    m = L.execute(open(os.path.join(SRC, fname), encoding='utf-8').read())
    out = []
    for i in range(1, len(m) + 1):
        r = m[i]
        opts, vals = r[9], None
        if r.om is not None and r.ov is not None:
            ov = [r.ov[k] for k in range(1, len(r.ov) + 1)]
            opts, vals = '|'.join(r.om[v] for v in ov), ov
        elif opts == 'px4':
            opts = None
        out.append(dict(g=r[1], name=r[2], label=r[3], unit=r[4] or '', mn=r[5], mx=r[6], step=r[7], dec=r[8],
                        opts=opts, kind=r[10] if r[10] == 'bits' else None, vals=vals))
    return out


def lua_val(v):
    if v is None:
        return 'nil'
    if isinstance(v, str):
        return '"' + v.replace('\\', '\\\\').replace('"', '\\"') + '"'
    if isinstance(v, float) and v == int(v) and abs(v) < 1e15:
        return str(int(v))
    return repr(v)


def row(r):
    f = [r['name'], r['label'], r['unit'], r['mn'], r['mx'], r['step'], r['dec'], r['opts'], r['kind']]
    if r['vals'] is not None:
        f.append(None)
    while f and f[-1] is None:
        f.pop()
    s = ', '.join(lua_val(x) for x in f)
    if r['vals'] is not None:
        s += (', ' if f else '') + ('nil, ' * (9 - len(f))) + '{ ' + ', '.join(lua_val(x) for x in r['vals']) + ' }'
    return '    { ' + s + ' },'


def write(fname, what, rows, note):
    groups = []
    for r in rows:
        if r['g'] not in groups:
            groups.append(r['g'])
    lines = ['--[[',
             '  Param Editor: %s (%d parameters). Made by tools/gen_lists.py from OmniDeck\'s built-in list;' % (what, len(rows)),
             '  do not edit by hand. %s' % note,
             '  M.rows(tab) builds only that tab\'s rows. Row: { name, label, unit, min, max, step, decimals,',
             '  options, kind, values }: options "a|b|c" shown by name, values[i] = option i\'s value (nil: 0, 1, 2 ...)',
             ']]',
             'local M = {}',
             'M.GROUPS = { %s }' % ', '.join(lua_val(g) for g in groups),
             'M.QG = {}',
             'function M.rows(g)']
    for g in groups:
        lines.append('  if g == %s then return {' % lua_val(g))
        lines += [row(r) for r in rows if r['g'] == g]
        lines.append('  } end')
    lines += ['  return {}', 'end', 'return M', '']
    with open(os.path.join(OUT, fname), 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(lines))
    print('%s: %d rows, %d groups' % (fname, len(rows), len(groups)))


cp, rp = load('cplist.lua'), load('rplist.lua')
write('clist.lua', 'the ArduCopter list (copters and helicopters, ArduPilot 4.7.3)', cp,
      'Loaded only for MAV_TYPE 2, 3, 4, 13, 14, 15, 29, 35.')
write('rlist.lua', 'the Rover list (rovers and boats, ArduPilot 4.7.3)', rp, 'Loaded only for MAV_TYPE 10, 11.')
xc, xp = load('px4clist.lua'), load('px4plist.lua')
write('px4c.lua', 'the PX4 multicopter list (PX4 1.17)', xc, 'Loaded only for a PX4 multicopter (mLRS cbridge).')
write('px4p.lua', 'the PX4 fixed-wing list (PX4 1.17)', xp, 'Loaded only for a PX4 fixed wing (mLRS cbridge).')
have = {r['name'] for r in xp}
vt = xp + [dict(r, g=('MC ' + r['g'])[:12]) for r in xc if r['name'] not in have]
write('px4v.lua', 'the PX4 VTOL list (PX4 1.17): plane groups, then the copter rows it lacks', vt,
      'Loaded only for a PX4 VTOL (MAV_TYPE 19-25).')
