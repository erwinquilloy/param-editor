--[[
  Param Editor: the ArduCopter list (copters and helicopters, ArduPilot 4.7.3) (51 parameters). Made by tools/gen_lists.py from OmniDeck's built-in list;
  do not edit by hand. Loaded only for MAV_TYPE 2, 3, 4, 13, 14, 15, 29, 35.
  M.rows(tab) builds only that tab's rows. Row: { name, label, unit, min, max, step, decimals,
  options, kind, values }: options "a|b|c" shown by name, values[i] = option i's value (nil: 0, 1, 2 ...)
]]
local M = {}
M.GROUPS = { "FLIGHT", "TKO/LAND", "RTL", "FAILSAFE", "ARMING", "RATE PID", "ANGLE" }
M.QG = {}
function M.rows(g)
  if g == "FLIGHT" then return {
    { "ATC_ANGLE_MAX", "Max lean angle", "deg", 10, 80, 1, 0 },
    { "LOIT_SPEED_MS", "Loiter speed", "m/s", 0.2, 35, 0.5, 1 },
    { "LOIT_ANG_MAX", "Loiter max angle", "deg", 0, 45, 1, 0 },
    { "PILOT_SPD_UP", "Climb speed", "m/s", 0.5, 5, 0.1, 1 },
    { "PILOT_SPD_DN", "Descent speed", "m/s", 0, 5, 0.1, 1 },
    { "WP_SPD", "WP speed", "m/s", 0.1, 20, 0.5, 1 },
    { "WP_SPD_UP", "WP climb speed", "m/s", 0.1, 10, 0.1, 1 },
    { "WP_SPD_DN", "WP descent speed", "m/s", 0.1, 10, 0.1, 1 },
    { "WP_RADIUS_M", "WP radius", "m", 0.05, 10, 0.1, 2 },
    { "ACRO_RP_RATE", "Acro roll/pitch rate", "deg/s", 1, 1080, 10, 0 },
    { "MOT_THST_HOVER", "Hover thrust", "", 0.125, 0.6875, 0.005, 3 },
  } end
  if g == "TKO/LAND" then return {
    { "PILOT_TKO_ALT_M", "Takeoff alt", "m", 0, 10, 0.1, 1 },
    { "LAND_SPD_MS", "Land speed", "m/s", 0.3, 2, 0.1, 1 },
    { "LAND_SPD_HIGH_MS", "Land speed high", "m/s", 0, 5, 0.1, 1 },
    { "LAND_ALT_LOW_M", "Slow-down alt", "m", 1, 100, 0.5, 1 },
    { "DISARM_DELAY", "Disarm delay", "s", 0, 127, 1, 0 },
  } end
  if g == "RTL" then return {
    { "RTL_ALT_M", "RTL altitude", "m", 0.3, 3000, 1, 1 },
    { "RTL_ALT_FINAL_M", "Final altitude", "m", 0, 10, 0.1, 1 },
    { "RTL_SPEED_MS", "RTL speed", "m/s", 0, 20, 0.5, 1 },
    { "RTL_CLIMB_MIN_M", "Min climb", "m", 0, 30, 0.5, 1 },
    { "RTL_LOIT_TIME", "Loiter time", "ms", 0, 60000, 1000, 0 },
    { "RTL_ALT_TYPE", "Altitude type", "", 0, 1, 1, 0, "Relative|Terrain" },
  } end
  if g == "FAILSAFE" then return {
    { "FS_THR_ENABLE", "Radio FS", "", 0, 7, 1, 0, "Disabled|RTL|(unused)|Land|SmartRTL/RTL|SmartRTL/Land|Land start/RTL|Brake/Land" },
    { "FS_GCS_ENABLE", "GCS FS", "", 0, 7, 1, 0, "Disabled|RTL|(unused)|SmartRTL/RTL|SmartRTL/Land|Land|Land start/RTL|Brake/Land" },
    { "FS_EKF_ACTION", "EKF FS", "", 0, 3, 1, 0, "Report only|Land|AltHold|Land (all modes)" },
    { "BATT_LOW_VOLT", "Low volt", "V", 0, 60, 0.1, 1 },
    { "BATT_CRT_VOLT", "Critical volt", "V", 0, 60, 0.1, 1 },
    { "BATT_FS_LOW_ACT", "Low batt action", "", 0, 7, 1, 0, "Warn only|Land|RTL|SmartRTL/RTL|SmartRTL/Land|Terminate|Land start/RTL|Brake/Land" },
    { "BATT_FS_CRT_ACT", "Crit batt action", "", 0, 7, 1, 0, "Warn only|Land|RTL|SmartRTL/RTL|SmartRTL/Land|Terminate|Land start/RTL|Brake/Land" },
    { "FENCE_ENABLE", "Fence", "", 0, 1, 1, 0, "Off|On" },
    { "FENCE_ALT_MAX", "Fence max alt", "m", 10, 1000, 5, 0 },
    { "FENCE_RADIUS", "Fence radius", "m", 30, 10000, 10, 0 },
    { "FENCE_ACTION", "Fence action", "", 0, 5, 1, 0, "Report only|RTL/Land|Land|SmartRTL/RTL|Brake/Land|SmartRTL/Land" },
  } end
  if g == "ARMING" then return {
    { "ARMING_SKIPCHK", "Skip checks", "", -1, 1048575, 1, 0, nil, "bits" },
    { "ARMING_RUDDER", "Rudder arming", "", 0, 2, 1, 0, "Disabled|Arming only|Arm or disarm" },
    { "MOT_SPIN_ARM", "Spin when armed", "", 0, 0.2, 0.01, 2 },
    { "MOT_SPIN_MIN", "Spin minimum", "", 0, 0.25, 0.01, 2 },
  } end
  if g == "RATE PID" then return {
    { "ATC_RAT_RLL_P", "Roll rate P", "", 0, 0.35, 0.005, 3 },
    { "ATC_RAT_RLL_I", "Roll rate I", "", 0, 0.6, 0.005, 3 },
    { "ATC_RAT_RLL_D", "Roll rate D", "", 0, 0.03, 0.0005, 4 },
    { "ATC_RAT_PIT_P", "Pitch rate P", "", 0, 0.35, 0.005, 3 },
    { "ATC_RAT_PIT_I", "Pitch rate I", "", 0, 0.6, 0.005, 3 },
    { "ATC_RAT_PIT_D", "Pitch rate D", "", 0, 0.03, 0.0005, 4 },
    { "ATC_RAT_YAW_P", "Yaw rate P", "", 0.18, 0.6, 0.005, 3 },
    { "ATC_RAT_YAW_I", "Yaw rate I", "", 0.01, 0.2, 0.005, 3 },
  } end
  if g == "ANGLE" then return {
    { "ATC_ANG_RLL_P", "Roll angle P", "", 3, 12, 0.1, 2 },
    { "ATC_ANG_PIT_P", "Pitch angle P", "", 3, 12, 0.1, 2 },
    { "ATC_ANG_YAW_P", "Yaw angle P", "", 3, 12, 0.1, 2 },
    { "ATC_INPUT_TC", "Input time const", "s", 0, 1, 0.01, 2 },
    { "AUTOTUNE_AGGR", "Autotune aggr", "", 0.05, 0.1, 0.005, 3 },
    { "AUTOTUNE_AXES", "Autotune axes", "", 0, 7, 1, 0, "None|Roll|Pitch|Roll+Pitch|Yaw|Roll+Yaw|Pitch+Yaw|All" },
  } end
  return {}
end
return M
