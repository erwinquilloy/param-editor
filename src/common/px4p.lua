--[[
  Param Editor: the PX4 fixed-wing list (PX4 1.17) (46 parameters). Made by tools/gen_lists.py from OmniDeck's built-in list;
  do not edit by hand. Loaded only for a PX4 fixed wing (mLRS cbridge).
  M.rows(tab) builds only that tab's rows. Row: { name, label, unit, min, max, step, decimals,
  options, kind, values }: options "a|b|c" shown by name, values[i] = option i's value (nil: 0, 1, 2 ...)
]]
local M = {}
M.GROUPS = { "FLIGHT", "TECS", "LAUNCH", "LANDING", "RETURN", "FAILSAFE", "BATTERY", "RATE PID", "ATTITUDE" }
M.QG = {}
function M.rows(g)
  if g == "FLIGHT" then return {
    { "FW_AIRSPD_STALL", "Stall speed", "m/s", 0.5, nil, 0.5, 1 },
    { "FW_AIRSPD_MIN", "Min airspeed", "m/s", 0.5, nil, 0.5, 1 },
    { "FW_AIRSPD_TRIM", "Cruise airspeed", "m/s", 0.5, nil, 0.5, 1 },
    { "FW_AIRSPD_MAX", "Max airspeed", "m/s", 0.5, nil, 0.5, 1 },
    { "FW_R_LIM", "Max bank", "deg", 35, 75, 1, 0 },
    { "FW_P_LIM_MAX", "Max pitch up", "deg", 0, 80, 1, 0 },
    { "FW_P_LIM_MIN", "Max pitch down", "deg", -60, 0, 1, 0 },
    { "FW_THR_MIN", "Min throttle", "", 0, 1, 0.01, 2 },
    { "FW_THR_TRIM", "Cruise throttle", "", 0, 1, 0.01, 2 },
    { "FW_THR_MAX", "Max throttle", "", 0, 1, 0.01, 2 },
  } end
  if g == "TECS" then return {
    { "FW_T_CLMB_MAX", "Max climb rate", "m/s", 1, nil, 0.5, 1 },
    { "FW_T_SINK_MIN", "Min sink rate", "m/s", 1, nil, 0.1, 1 },
    { "FW_T_SINK_MAX", "Max sink rate", "m/s", 1, 15, 0.5, 1 },
    { "FW_T_SPDWEIGHT", "Speed weight", "", 0, 2, 0.1, 1 },
  } end
  if g == "LAUNCH" then return {
    { "FW_LAUN_DETCN_ON", "Launch detection", "", 0, 1, 1, 0, "Off|On", nil, { 0, 1 } },
    { "FW_LAUN_AC_THLD", "Launch accel", "m/s^2", 0, nil, 1, 0 },
    { "FW_LAUN_MOT_DEL", "Motor delay", "s", 0, 10, 0.1, 1 },
    { "MIS_TAKEOFF_ALT", "Takeoff alt", "m", 0, nil, 1, 0 },
  } end
  if g == "LANDING" then return {
    { "FW_LND_ANG", "Glide slope", "deg", 1, 45, 0.5, 1 },
    { "FW_LND_FLALT", "Flare alt", "m", 0, nil, 0.5, 1 },
    { "FW_LND_AIRSPD", "Landing airspeed", "m/s", -1, nil, 0.5, 1 },
  } end
  if g == "RETURN" then return {
    { "RTL_RETURN_ALT", "Return alt", "m", 0, nil, 5, 0 },
    { "RTL_DESCEND_ALT", "Descend alt", "m", 0, nil, 5, 0 },
    { "RTL_TYPE", "Return type", "", 0, 4, 1, 0, "Home or rally|Not home|Mission landing|Closest|Mission or reverse", nil, { 0, 1, 2, 3, 4 } },
    { "NAV_LOITER_RAD", "Loiter radius", "m", -10000, 10000, 5, 0 },
  } end
  if g == "FAILSAFE" then return {
    { "COM_RC_LOSS_T", "RC loss time", "s", 0, 35, 0.5, 1 },
    { "NAV_RCL_ACT", "RC loss action", "", 1, 6, 1, 0, "Hold|Return|Land|Terminate|Disarm", nil, { 1, 2, 3, 5, 6 } },
    { "COM_DL_LOSS_T", "Data loss time", "s", 5, 300, 1, 0 },
    { "NAV_DLL_ACT", "Data loss action", "", 0, 6, 1, 0, "Disabled|Hold|Return|Land|Terminate|Disarm", nil, { 0, 1, 2, 3, 5, 6 } },
    { "COM_LOW_BAT_ACT", "Low battery action", "", 0, 3, 1, 0, "Warning|Land|Return then land", nil, { 0, 2, 3 } },
    { "GF_ACTION", "Geofence action", "", 0, 5, 1, 0, "None|Warning|Hold|Return|Terminate|Land", nil, { 0, 1, 2, 3, 4, 5 } },
    { "GF_MAX_HOR_DIST", "Fence max dist", "m", 0, 10000, 50, 0 },
    { "GF_MAX_VER_DIST", "Fence max alt", "m", 0, 10000, 10, 0 },
  } end
  if g == "BATTERY" then return {
    { "BAT_LOW_THR", "Low level", "", 0.12, 0.5, 0.01, 2 },
    { "BAT_CRIT_THR", "Critical level", "", 0.05, 0.5, 0.01, 2 },
    { "BAT_EMERGEN_THR", "Emergency level", "", 0.03, 0.5, 0.01, 2 },
  } end
  if g == "RATE PID" then return {
    { "FW_RR_P", "Roll rate P", "%/rad/s", 0, 10, 0.005, 3 },
    { "FW_RR_I", "Roll rate I", "%/rad", 0, 10, 0.005, 3 },
    { "FW_RR_FF", "Roll rate FF", "%/rad/s", 0, 10, 0.05, 2 },
    { "FW_PR_P", "Pitch rate P", "%/rad/s", 0, 10, 0.005, 3 },
    { "FW_PR_I", "Pitch rate I", "%/rad", 0, 10, 0.005, 3 },
    { "FW_PR_FF", "Pitch rate FF", "%/rad/s", 0, 10, 0.05, 2 },
    { "FW_YR_P", "Yaw rate P", "%/rad/s", 0, 10, 0.005, 3 },
    { "FW_YR_FF", "Yaw rate FF", "%/rad/s", 0, 10, 0.05, 2 },
  } end
  if g == "ATTITUDE" then return {
    { "FW_R_TC", "Roll time const", "s", 0.2, 1, 0.05, 2 },
    { "FW_P_TC", "Pitch time const", "s", 0.2, 1, 0.05, 2 },
  } end
  return {}
end
return M
