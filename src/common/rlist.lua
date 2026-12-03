--[[
  Param Editor: the Rover list (rovers and boats, ArduPilot 4.7.3) (35 parameters). Made by tools/gen_lists.py from OmniDeck's built-in list;
  do not edit by hand. Loaded only for MAV_TYPE 10, 11.
  M.rows(tab) builds only that tab's rows. Row: { name, label, unit, min, max, step, decimals,
  options, kind, values }: options "a|b|c" shown by name, values[i] = option i's value (nil: 0, 1, 2 ...)
]]
local M = {}
M.GROUPS = { "SPEED", "STEERING", "NAV", "FAILSAFE", "ARMING", "STEER PID", "SPEED PID" }
M.QG = {}
function M.rows(g)
  if g == "SPEED" then return {
    { "CRUISE_SPEED", "Cruise speed", "m/s", 0, 100, 0.1, 1 },
    { "CRUISE_THROTTLE", "Cruise throttle", "%", 0, 100, 1, 0 },
    { "WP_SPEED", "WP speed", "m/s", 0, 100, 0.1, 1 },
    { "SPEED_MAX", "Max speed", "m/s", 0, 30, 0.1, 1 },
    { "ATC_ACCEL_MAX", "Max accel", "m/s/s", 0, 10, 0.1, 1 },
    { "ATC_DECEL_MAX", "Max decel", "m/s/s", 0, 10, 0.1, 1 },
  } end
  if g == "STEERING" then return {
    { "ATC_STR_RAT_MAX", "Max turn rate", "deg/s", 0, 1000, 5, 0 },
    { "ACRO_TURN_RATE", "Acro turn rate", "deg/s", 0, 360, 5, 0 },
    { "TURN_RADIUS", "Turn radius", "m", 0, 10, 0.1, 1 },
    { "PILOT_STEER_TYPE", "Steering type", "", 0, 3, 1, 0, "Default|Two paddles|Reversed backing up|Same backing up" },
  } end
  if g == "NAV" then return {
    { "WP_RADIUS", "WP radius", "m", 0, 100, 0.1, 1 },
    { "WP_PIVOT_ANGLE", "Pivot angle", "deg", 0, 360, 1, 0 },
    { "LOIT_TYPE", "Loiter type", "", 0, 2, 1, 0, "Fwd or reverse|Face bow|Face stern" },
    { "LOIT_RADIUS", "Loiter radius", "m", 0, 20, 1, 0 },
    { "RTL_SPEED", "RTL speed", "m/s", 0, 100, 0.1, 1 },
  } end
  if g == "FAILSAFE" then return {
    { "FS_ACTION", "FS action", "", 0, 6, 1, 0, "Nothing|RTL|Hold|SmartRTL/RTL|SmartRTL/Hold|Terminate|Loiter/Hold" },
    { "FS_TIMEOUT", "FS timeout", "s", 1, 100, 0.5, 1 },
    { "FS_THR_ENABLE", "Radio FS", "", 0, 2, 1, 0, "Disabled|Enabled|Continue in Auto" },
    { "FS_GCS_ENABLE", "GCS FS", "", 0, 2, 1, 0, "Disabled|Enabled|Continue in Auto" },
    { "BATT_LOW_VOLT", "Low volt", "V", 0, 60, 0.1, 1 },
    { "BATT_CRT_VOLT", "Critical volt", "V", 0, 60, 0.1, 1 },
    { "BATT_FS_LOW_ACT", "Low batt action", "", 0, 6, 1, 0, "Warn only|RTL|Hold|SmartRTL|SmartRTL/Hold|Terminate|Loiter/Hold" },
    { "BATT_FS_CRT_ACT", "Crit batt action", "", 0, 6, 1, 0, "Warn only|RTL|Hold|SmartRTL|SmartRTL/Hold|Terminate|Loiter/Hold" },
  } end
  if g == "ARMING" then return {
    { "ARMING_SKIPCHK", "Skip checks", "", -1, 1048575, 1, 0, nil, "bits" },
    { "ARMING_RUDDER", "Rudder arming", "", 0, 2, 1, 0, "Disabled|Arming only|Arm or disarm" },
    { "MOT_THR_MIN", "Min throttle", "%", 0, 20, 1, 0 },
    { "MOT_THR_MAX", "Max throttle", "%", 5, 100, 1, 0 },
  } end
  if g == "STEER PID" then return {
    { "ATC_STR_RAT_P", "Steer rate P", "", 0, 2, 0.005, 3 },
    { "ATC_STR_RAT_I", "Steer rate I", "", 0, 2, 0.005, 3 },
    { "ATC_STR_RAT_D", "Steer rate D", "", 0, 0.4, 0.001, 3 },
    { "ATC_STR_RAT_FF", "Steer rate FF", "", 0, 3, 0.005, 3 },
  } end
  if g == "SPEED PID" then return {
    { "ATC_SPEED_P", "Speed P", "", 0.01, 2, 0.01, 2 },
    { "ATC_SPEED_I", "Speed I", "", 0, 2, 0.01, 2 },
    { "ATC_SPEED_D", "Speed D", "", 0, 0.4, 0.001, 3 },
    { "ATC_SPEED_FF", "Speed FF", "", 0, 0.5, 0.01, 2 },
  } end
  return {}
end
return M
