--[[
  Param Editor: the PX4 multicopter list (PX4 1.17) (40 parameters). Made by tools/gen_lists.py from OmniDeck's built-in list;
  do not edit by hand. Loaded only for a PX4 multicopter (mLRS cbridge).
  M.rows(tab) builds only that tab's rows. Row: { name, label, unit, min, max, step, decimals,
  options, kind, values }: options "a|b|c" shown by name, values[i] = option i's value (nil: 0, 1, 2 ...)
]]
local M = {}
M.GROUPS = { "FLIGHT", "TKO/LAND", "RETURN", "FAILSAFE", "BATTERY", "RATE PID", "ATTITUDE" }
M.QG = {}
function M.rows(g)
  if g == "FLIGHT" then return {
    { "MPC_XY_VEL_MAX", "Max horiz speed", "m/s", 0, 20, 0.5, 1 },
    { "MPC_XY_CRUISE", "Cruise speed", "m/s", 3, 20, 0.5, 1 },
    { "MPC_Z_VEL_MAX_UP", "Max climb", "m/s", 0.5, 8, 0.5, 1 },
    { "MPC_Z_VEL_MAX_DN", "Max descent", "m/s", 0.5, 4, 0.5, 1 },
    { "MPC_TILTMAX_AIR", "Max tilt", "deg", 20, 89, 1, 0 },
    { "MPC_MAN_TILT_MAX", "Max tilt manual", "deg", 1, 70, 1, 0 },
    { "MPC_MAN_Y_MAX", "Max yaw rate", "deg/s", 0, 400, 5, 0 },
    { "MPC_THR_HOVER", "Hover throttle", "", 0.1, 0.8, 0.01, 2 },
  } end
  if g == "TKO/LAND" then return {
    { "MIS_TAKEOFF_ALT", "Takeoff alt", "m", 0, nil, 0.5, 1 },
    { "MPC_TKO_SPEED", "Takeoff speed", "m/s", 1, 5, 0.1, 1 },
    { "MPC_LAND_SPEED", "Land speed", "m/s", 0.6, nil, 0.1, 1 },
    { "MPC_LAND_ALT1", "Slow down alt", "m", 0, 122, 0.5, 1 },
    { "MPC_LAND_ALT2", "Land speed alt", "m", 0, 122, 0.5, 1 },
    { "COM_DISARM_LAND", "Disarm after land", "s", nil, nil, 0.5, 1 },
  } end
  if g == "RETURN" then return {
    { "RTL_RETURN_ALT", "Return alt", "m", 0, nil, 1, 0 },
    { "RTL_DESCEND_ALT", "Descend alt", "m", 0, nil, 1, 0 },
    { "RTL_LAND_DELAY", "Land delay", "s", -1, nil, 1, 0 },
    { "RTL_TYPE", "Return type", "", 0, 4, 1, 0, "Home or rally|Not home|Mission landing|Closest|Mission or reverse", nil, { 0, 1, 2, 3, 4 } },
  } end
  if g == "FAILSAFE" then return {
    { "COM_RC_LOSS_T", "RC loss time", "s", 0, 35, 0.5, 1 },
    { "NAV_RCL_ACT", "RC loss action", "", 1, 6, 1, 0, "Hold|Return|Land|Terminate|Disarm", nil, { 1, 2, 3, 5, 6 } },
    { "COM_DL_LOSS_T", "Data loss time", "s", 5, 300, 1, 0 },
    { "NAV_DLL_ACT", "Data loss action", "", 0, 6, 1, 0, "Disabled|Hold|Return|Land|Terminate|Disarm", nil, { 0, 1, 2, 3, 5, 6 } },
    { "COM_LOW_BAT_ACT", "Low battery action", "", 0, 3, 1, 0, "Warning|Land|Return then land", nil, { 0, 2, 3 } },
    { "GF_ACTION", "Geofence action", "", 0, 5, 1, 0, "None|Warning|Hold|Return|Terminate|Land", nil, { 0, 1, 2, 3, 4, 5 } },
    { "GF_MAX_HOR_DIST", "Fence max dist", "m", 0, 10000, 10, 0 },
    { "GF_MAX_VER_DIST", "Fence max alt", "m", 0, 10000, 5, 0 },
  } end
  if g == "BATTERY" then return {
    { "BAT_LOW_THR", "Low level", "", 0.12, 0.5, 0.01, 2 },
    { "BAT_CRIT_THR", "Critical level", "", 0.05, 0.5, 0.01, 2 },
    { "BAT_EMERGEN_THR", "Emergency level", "", 0.03, 0.5, 0.01, 2 },
  } end
  if g == "RATE PID" then return {
    { "MC_ROLLRATE_P", "Roll rate P", "", 0.01, 0.5, 0.005, 3 },
    { "MC_ROLLRATE_I", "Roll rate I", "", 0, nil, 0.005, 3 },
    { "MC_ROLLRATE_D", "Roll rate D", "", 0, 0.01, 0.0005, 4 },
    { "MC_PITCHRATE_P", "Pitch rate P", "", 0.01, 0.6, 0.005, 3 },
    { "MC_PITCHRATE_I", "Pitch rate I", "", 0, nil, 0.005, 3 },
    { "MC_PITCHRATE_D", "Pitch rate D", "", 0, nil, 0.0005, 4 },
    { "MC_YAWRATE_P", "Yaw rate P", "", 0, 0.6, 0.01, 2 },
    { "MC_YAWRATE_I", "Yaw rate I", "", 0, nil, 0.01, 2 },
  } end
  if g == "ATTITUDE" then return {
    { "MC_ROLL_P", "Roll P", "", 0, 12, 0.1, 1 },
    { "MC_PITCH_P", "Pitch P", "", 0, 12, 0.1, 1 },
    { "MC_YAW_P", "Yaw P", "", 0, 5, 0.1, 1 },
  } end
  return {}
end
return M
