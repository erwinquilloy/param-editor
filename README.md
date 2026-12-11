# OmniDeck Param Editor

Read and change flight controller settings from an EdgeTX or Ethos radio, without a laptop: **ArduPilot (Plane, Copter, Rover), PX4 (over mLRS), INAV 9.1+ and Betaflight 4.5 / 2025.12 / 2026.6**. (Called "Param Editor" in 0.2.0 and "AP Param Editor" up to 0.1.1, when it was ArduPilot only. A companion to [OmniDeck](https://github.com/erwinquilloy/OmniDeck).)

- **Radios:** EdgeTX colour (any screen size, touch) and black-and-white (128x64, 212x64); FrSky Ethos. It is listed as **OmniDeck Params** in SYS > Tools on EdgeTX (EdgeTX allows 16 characters there on black-and-white radios) and **OmniDeck Param Editor** in System > Tools on Ethos.
- **Flight controller:** found by itself. ArduPilot from its own telemetry, PX4 from its HEARTBEAT over mLRS; otherwise the tool asks over MSP whether it is INAV or Betaflight. The tab list shows which. The ArduPilot / PX4 list follows the vehicle type it sends (plane, copter, rover, VTOL).
- **Links:**
  - ArduPilot: S.Port / F.Port passthrough (MAVlite), ELRS / TBS (ArduPlane Stratos v2.2.1+, or stock ArduPilot 4.7+ with the [OmniDeck FC script](#ardupilot-over-elrs--tbs-without-stratos)), mLRS cbridge (MAVLink).
  - PX4: mLRS cbridge only (MAVLink; ELRS, Crossfire and S.Port can't carry PX4's parameters).
  - INAV and Betaflight: MSP over ELRS / TBS, S.Port / F.Port. Over mLRS (cbridge) only with a test mLRS Tx firmware ("MSP over cbridge"): stock mLRS drops the radio's MSP.
  - The telemetry source can be Auto or chosen by hand.
- **Not supported: ELRS in MAVLink mode** (ELRS Lua "Link Mode" = MAVLink), with any firmware: parameter requests never get through. Use Link Mode = Normal (CRSF), S.Port / F.Port, or mLRS with cbridge.
- **Tabs:**
  - ArduPlane: FLIGHT, LAUNCH, RETURN, FAILSAFE, ARMING (check-by-check skip editor), TECS, LANDING, PID, VTOL / Q PID (with Q_ENABLE 1).
  - ArduCopter (and helicopters): FLIGHT, TKO/LAND, RTL, FAILSAFE, ARMING, RATE PID, ANGLE. Rover (and boats): SPEED, STEERING, NAV, FAILSAFE, ARMING, STEER PID, SPEED PID.
  - PX4 1.17: copter FLIGHT, TKO/LAND, RETURN, FAILSAFE, BATTERY, RATE PID, ATTITUDE; plane FLIGHT, TECS, LAUNCH, LANDING, RETURN, FAILSAFE, BATTERY, RATE PID, ATTITUDE; a VTOL both (hover groups as MC ...). Option names with PX4's gaps; whole numbers saved as PX4's INT32.
  - INAV 9.1+: FLIGHT, LAUNCH, NAV THR, RTH, LANDING, MISSION, FW PID, MC PID, EZ TUNE (multirotor EZ Tune: response, damping, stability, aggressiveness, axis ratio, filter, rate, expo, snappiness), with INAV's own limits and option names.
  - Betaflight 4.5 / 2025.12 / 2026.6: SLIDERS (the Configurator's PID and filter sliders: Betaflight works out the PIDs and filters from them), PID, FF D (incl. feedforward smoothing, jitter, boost), TUNE (anti gravity, I-term relax cutoff, TPA, throttle boost, dynamic idle, motor output limit, vbat sag, thrust linear, angle limit), RATES (labels follow the rates type, throttle limit), FILTERS, for the active profile.
- **Your own list:** the **Parameter list** row switches between **Auto** (the built-in lists) and **User**: only the rows you put in `params.txt`, one part per flight controller / vehicle (`@plane`, `@copter`, `@rover`, `@px4_copter`, `@px4_plane`, `@inav`, `@bf`). The same file format as OmniDeck 1.0.1's, so one file works in both. The zip has a starter `params.txt` (short lists, rows off) and `params_example.txt` (every built-in list). See [Your own list](#your-own-list-paramstxt).
- **Safety:** one request at a time; saves verified by read-back and never repeated automatically; view-only while armed unless Air edits is on (OFF again each time the tool opens). INAV and Betaflight changes are stored (EEPROM) only when the flight controller says it is disarmed.

The INAV and Betaflight support is the same as [OmniDeck](https://github.com/erwinquilloy/OmniDeck)'s PARAMS page.

## Download

**1.0.0 is in testing; the current release is [0.2.1](https://github.com/erwinquilloy/param-editor/releases/tag/v0.2.1)** (ArduPlane, INAV and Betaflight lists and the CUSTOM tab; no PX4, copter / rover lists, `params.txt`, stock-ArduPilot ELRS, SLIDERS or EZ TUNE yet). 1.0.0 will be on the releases page as before.

From the [releases page](https://github.com/erwinquilloy/param-editor/releases): `OmniDeck_Param_Editor_EdgeTX_v1.0.0.zip` for EdgeTX (colour and black-and-white) or `OmniDeck_Param_Editor_Ethos_v1.0.0.zip` for FrSky Ethos. Install steps are in [INSTALL.txt](INSTALL.txt), also inside each zip. Updating from AP Param Editor 0.1.x: delete the old `APPARAM` / `apparam` folder (and `APParam.lua` on EdgeTX); the new one is `PARAMED` / `parameditor`. Updating from 0.2.x or 0.3.0: copy the new files over the old ones (on EdgeTX the zip brings its own `.luac` files, compiled for the radio, so nothing is compiled on its first run; on Ethos delete the `.luac` files in `parameditor` so the radio compiles the new code). **From 0.3.0 on, `params.txt` replaces `custom.txt` / `custom_inav.txt` (the CUSTOM tab)**: put your rows under `@plane` (or your vehicle's part) and `@inav` there, and set Parameter list = User. Copying the zip replaces `params.txt` with the starter: keep a copy of yours.

- **ArduPilot over ELRS / TBS (CRSF):** ArduPlane Stratos v2.2.1 or later ([releases](https://github.com/erwinquilloy/ardupilot/releases)), or stock ArduPilot 4.7+ with the OmniDeck FC script (below). Stock ArduPilot over S.Port / F.Port and mLRS works as it is.

### ArduPilot over ELRS / TBS without Stratos

Stock ArduPilot 4.7 and later has no parameter messages over CRSF ([ArduPilot#35160](https://github.com/ArduPilot/ardupilot/pull/35160) is not merged). OmniDeck's flight controller script fills the gap: it adds a CRSF menu entry that the radio writes parameter requests into, and answers in ArduPilot's own CRSF reply. The editor finds it by itself.

1. Copy [`omnideck_params.lua`](https://github.com/erwinquilloy/OmniDeck/blob/main/ardupilot/omnideck_params.lua) to the flight controller's SD card, folder `APM/scripts`.
2. Set `SCR_ENABLE = 1` and reboot. The messages show `OmniDeck params: CRSF mailbox NN`.
3. ELRS in Normal link mode (not MAVLink). About 0.2 s per parameter.

Needs a flight controller with 2 MB flash (H7 / F7): 1 MB F405 boards can't run scripts. Stratos doesn't need it. While disarmed, ArduPilot pauses its telemetry for 5 s after each parameter answer; the editor counts that as a live link.
- **INAV 9.0.x** answers the setting requests without the values over the radio link (fixed in 9.1): update to 9.1 or later.

## Your own list: params.txt

With **Parameter list = User** (a row on the tab list: wheel to it and ENTER, or tap it) the editor shows **only the rows you put in `params.txt`**, for a short list of what you change at the field. One file covers every model and flight controller: it has one part each, and the editor uses the part for what is connected. A flight controller or vehicle with no rows in the file keeps its built-in list, and the tab list says so. With **Auto** the file is not read.

**Where:** `/SCRIPTS/PARAMED/params.txt` on EdgeTX, `/scripts/parameditor/params.txt` on Ethos. The zip has a starter `params.txt` (a short list per part, every row switched off with `#`) and, next to it, `params_example.txt` with every built-in list in the same format, to copy rows from.

1. Connect the radio to the PC (USB, SD card mode) and open `params.txt` in a text editor.
2. Under the line for your aircraft (`@plane`, `@copter` ...), take the `#` off the rows you want, or copy rows from the same part of `params_example.txt`. Delete what you don't need.
3. Save, disconnect, open the editor and set **Parameter list = User**. The file is read when the list is made: after editing it, leave the editor and open it again.

```
@plane
[FIELD]
AIRSPEED_CRUISE | Cruise speed
TRIM_THROTTLE | Cruise throttle
RTL_ALTITUDE | RTL altitude | 5

[TUNE]
PTCH_TRIM_DEG | Pitch trim
RLL_RATE_P | Roll P

@px4_plane
[RETURN]
RTL_RETURN_ALT | Return alt | 5
NAV_RCL_ACT | RC loss
```

| Line | Meaning |
| --- | --- |
| `@plane` | The rows below are for one flight controller or vehicle: `@plane` (ArduPlane, QuadPlane), `@copter` (ArduCopter, helicopters), `@rover` (Rover, boats), `@px4_copter`, `@px4_plane` (a PX4 VTOL reads `@px4_plane`, then `@px4_copter`), `@inav`, `@bf`. Rows before any `@` line are the plane's |
| `[TAB]` | The rows below go to this tab, in the file's order. At most 14 tabs of 12 characters |
| `NAME \| label \| step \| min \| max \| unit \| options` | One row. Only `NAME` is needed (ArduPilot / PX4 16 characters; INAV and Betaflight by their CLI name) |
| `# ...` | A comment |

- **A name from the built-in list keeps what it has:** option names, range and editor (the `ARMING_SKIPCHK` check list, for example). A label, step or unit on the line replaces its own; ArduPilot and PX4 rows also take min / max.
- **Other names:** ArduPilot and INAV read them as they are and check the range themselves. **PX4 checks no ranges:** give a PX4 row its step, min and max, and option rows `value:name` pairs. **Betaflight** has only its own settings over the radio link: other names are skipped.
- **Limits:** 100 rows per part. While armed, **Air edits** ON lets any row be saved.
- **Coming from 0.2.x:** `custom.txt` / `custom_inav.txt` and the CUSTOM tab are gone: move their rows under `@plane` (or your vehicle's part) and `@inav`.
- **Updating:** copying a new zip replaces `params.txt` with the starter. Keep a copy of yours and put it back.

## Versions

| Version | What changed |
| --- | --- |
| 1.0.0 | **Changes since 0.2.1** (0.3.0 was never released; its changes are below, from "PX4 over mLRS"). **Stock ArduPilot 4.7+ over ELRS / TBS** with OmniDeck's FC script (as OmniDeck 1.1.0i): parameters through its CRSF menu entry, no Stratos needed. **Betaflight SLIDERS tab:** the PID and filter sliders (MSP simplified tuning), as the Configurator shows them. **INAV EZ TUNE tab:** multirotor EZ Tune, applied at once after a save; on a VTOL editable in multirotor mode. **PX4 over mLRS** (cbridge): its copter / plane / VTOL parameters (PX4 1.17 lists), option names with PX4's gaps, whole numbers saved as INT32. **Lists per vehicle:** ArduCopter (51) and Rover (35) besides ArduPlane, from the vehicle type ArduPilot sends. **Parameter list Auto / User:** your own list from `params.txt` (OmniDeck's format, a part per vehicle), replacing `custom.txt` / `custom_inav.txt` and the CUSTOM tab. **mLRS:** more frames read while an answer is awaited, a row asked again after 3x the measured answer time (2-8 s), an n/a row asked again after 10 s, lost % on the "No telemetry" line |
| 0.3.0 | (not released) (as OmniDeck 1.0.1): **PX4 over mLRS** (cbridge): its copter / plane / VTOL parameters (PX4 1.17 lists), option names with PX4's gaps, whole numbers saved as INT32. **Lists per vehicle:** ArduCopter (51) and Rover (35) besides ArduPlane, from the vehicle type ArduPilot sends. **Parameter list Auto / User:** your own list from `params.txt` (OmniDeck's format, a part per vehicle), replacing `custom.txt` / `custom_inav.txt` and the CUSTOM tab. **mLRS:** more frames read while an answer is awaited, a row asked again after 3x the measured answer time (2-8 s), an n/a row asked again after 10 s, lost % on the "No telemetry" line |
| 0.2.1 | Renamed **OmniDeck Param Editor**. Betaflight 2026.6 (MSP API 1.48) besides 4.5 and 2025.12, and 19 more Betaflight settings: FF transition / averaging / smoothing / jitter / boost / max rate limit, a TUNE tab (anti gravity, I-term relax cutoff, TPA mode / rate / breakpoint, throttle boost, dynamic idle, motor output limit, vbat sag, thrust linear, angle limit), throttle limit type and percent. Choice settings by name. A Betaflight list that can't be loaded says why |
| 0.2.0 | "Param Editor": INAV 9.1+ and Betaflight 4.5 / 2025.12 besides ArduPilot; mLRS bridge on mLRS's own frames (0x81 / 0x82) |
| 0.1.1 | mLRS bridge on 0x81 / 0x82 (the CRSF MAVLink frames 0xAA are sent wrong by the first mLRS 1.5.00 build) |
| 0.1.0 | "AP Param Editor": ArduPilot over S.Port / F.Port, ELRS / TBS (Stratos) and mLRS |

## Tested on radios

| Radio | Confirmed (ArduPilot) |
| --- | --- |
| EdgeTX colour (RadioMaster TX16S, EdgeTX 2.12.5) | ELRS |
| EdgeTX black and white (RadioMaster TX12 MK2, EdgeTX 2.12.2) | ELRS (Stratos, and stock ArduPlane 4.7.3 with the OmniDeck FC script) |
| FrSky Ethos | ELRS (Stratos, and stock ArduPlane 4.7.3 with the OmniDeck FC script) |
| EdgeTX | mLRS |

S.Port and F.Port are confirmed too (on one of the radios above).

Not yet tested on a radio: INAV and Betaflight, including SLIDERS and EZ TUNE (tested in the simulator against the same fake flight controllers as OmniDeck, every link), mLRS on Ethos, PX4, copter / rover lists and User list (tested off-radio).

## Layout

| Path | What |
| --- | --- |
| `src/common/pick.lua` | which engine: ArduPilot first, MSP when no ArduPilot is heard |
| `src/common/core.lua` | ArduPilot engine: the three links, request scheduler, edit model |
| `src/common/mspcore.lua` | INAV / Betaflight engine: MSP over CRSF, S.Port and the mLRS bridge |
| `src/common/list.lua`, `ilist.lua`, `bflist.lua` | the tabs and their rows (ArduPilot, INAV, Betaflight) |
| `src/common/ui_color.lua` | colour UI, any size, keys + touch (EdgeTX colour and Ethos) |
| `src/edgetx/ParamEd.lua`, `ui_bw.lua` | EdgeTX tool entry, black-and-white UI |
| `src/ethos/main.lua`, `icon.png` | Ethos system tool |
| `tools/build.py` | builds `dist/EdgeTX`, `dist/Ethos` and the zips |
| `tests/` | off-radio tests: ArduPilot's MAVlite, a pymavlink ArduPilot, fake INAV and Betaflight |

```
python tools/build.py
python tests/test_core.py   # ArduPilot engine, every link, Lua 5.2 and 5.4
python tests/test_msp.py    # INAV / Betaflight, every link, Lua 5.2 and 5.4
python tests/test_ui.py     # screens at radio sizes -> tests/out/*.png, both entry scripts
```

## License

GPL-3.0, see [LICENSE](LICENSE).
