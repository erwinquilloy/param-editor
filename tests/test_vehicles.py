#!/usr/bin/env python3
"""The list follows the vehicle; PX4 over mLRS (core.lua):
  - mLRS HEARTBEAT MAV_TYPE 2 -> the ArduCopter list (clist.lua), Q_ENABLE never asked
  - S.Port passthrough 0x5007 frame type 10 -> the Rover list (rlist.lua)
  - PX4 (HEARTBEAT autopilot 12) multicopter over mLRS -> px4c.lua; INT32 parameters byte for byte,
    an option row with gaps (NAV_RCL_ACT 1, 2, 3, 5, 6) shown by name, stepped over the gap, saved
    as INT32 and verified

    python tests/test_vehicles.py
"""
import struct
import sys

sys.argv = [sys.argv[0]]
src = open(__file__.replace('test_vehicles.py', 'test_core.py'), encoding='utf-8').read()
exec(compile(src[:src.index('\ndef run(')], 'test_core.py', 'exec'))
from fake_mavap import FakeAP as MavAP2


def groups(name):
    L = lupa.lua54.LuaRuntime()
    m = L.execute(open(os.path.join(SRC, name), encoding='utf-8').read())
    return [m.GROUPS[i] for i in range(1, len(m.GROUPS) + 1)]


for ver in (52, 54):
    # 1 mLRS, ArduCopter HEARTBEAT (type 2)
    R = Rig(ver, 'mlrs')
    C = R.C
    orig = R.ap.mv.heartbeat_encode
    R.ap.mv.heartbeat_encode = lambda t, a, bm, cm, ss: orig(2, a, bm, cm, ss)
    R.ap.p['ATC_ANGLE_MAX'] = 30.0
    asked = []
    h0 = R.ap.handle
    def h(m, h0=h0):
        if m.get_type() == 'PARAM_REQUEST_READ': asked.append(m.param_id)
        h0(m)
    R.ap.handle = h
    ok = R.until(lambda: C.blocked is None and C.listKind() == 'copter', 20)
    check(ok and R.tabs() == groups('clist.lua'), 'lua%d mLRS copter list: %s %s' % (ver, C.listKind(), R.tabs()))
    del asked[:]   # (the rig's first HEARTBEAT was a plane's: the copter list from here on)
    C.open('FLIGHT')
    R.until(lambda: R.val('ATC_ANGLE_MAX') is not None, 30)
    check(R.val('ATC_ANGLE_MAX') == 30, 'copter row read (ATC_ANGLE_MAX %s)' % R.val('ATC_ANGLE_MAX'))
    check('Q_ENABLE' not in asked, 'copter: Q_ENABLE not asked with the copter list (%s)' % asked[:5])

    # 2 S.Port, passthrough 0x5007 parameter 1 (frame type) = 10: Rover
    R = Rig(ver, 'sport')
    C = R.C
    for _ in range(5):
        C.sport(0x10, 0x5007, (1 << 24) | 10)
        R.step()
    ok = R.until(lambda: C.blocked is None and C.listKind() == 'rover', 20)
    check(ok and R.tabs() == groups('rlist.lua'), 'lua%d S.Port 0x5007 rover list: %s %s' % (ver, C.listKind(), R.tabs()))

    # 3 PX4 multicopter over mLRS: INT32 byte for byte, options with gaps, INT32 save
    R = Rig(ver, 'mlrs')
    C = R.C
    ap = R.ap
    ints = {'NAV_RCL_ACT': 2, 'COM_LOW_BAT_ACT': 0}
    ap.p = {'MPC_XY_VEL_MAX': 12.0, 'COM_RC_LOSS_T': 0.5}
    origp = ap.mv.param_value_encode
    def pv(name, value, ty, count, index):
        n = name.decode() if isinstance(name, bytes) else name
        if n in ints:   # PX4: the int32's bytes as the float field, type INT32
            return origp(name, struct.unpack('<f', struct.pack('<i', ints[n]))[0], 6, count, index)
        return origp(name, value, ty, count, index)
    ap.mv.param_value_encode = pv
    hb = ap.mv.heartbeat_encode
    ap.mv.heartbeat_encode = lambda t, a, bm, cm, ss: hb(2, 12, bm, cm, ss)   # PX4, quadrotor
    h1 = ap.handle
    def hp(m, h1=h1):
        if m.get_type() == 'PARAM_REQUEST_READ' and m.param_id in ints:
            ap.emit(pv(m.param_id.encode(), 0, 6, 1, 0))
            return
        if m.get_type() == 'PARAM_SET' and m.param_id in ints:
            assert m.param_type == 6, ('PX4 INT32 set', m.param_type)
            ints[m.param_id] = struct.unpack('<i', struct.pack('<f', m.param_value))[0]
            ap.sets += 1
            ap.emit(pv(m.param_id.encode(), 0, 6, 1, 0))
            return
        h1(m)
    ap.handle = hp
    ok = R.until(lambda: C.blocked is None and C.listKind() == 'px4copter', 20)
    check(ok and C.fc == 'PX4' and R.tabs() == groups('px4c.lua'), 'lua%d PX4 copter list: %s %s %s' % (ver, C.fc, C.listKind(), R.tabs()))
    C.open('FAILSAFE')
    rows = R.rows()
    i = [r[1] for r in rows].index('NAV_RCL_ACT') + 1
    R.until(lambda: R.val('NAV_RCL_ACT') is not None, 30)
    check(R.val('NAV_RCL_ACT') == 2 and C.text(rows[i - 1]) == 'Return', 'INT32 read: %s %r' % (R.val('NAV_RCL_ACT'), C.text(rows[i - 1])))
    check(C.beginEdit(i), 'edit NAV_RCL_ACT')
    R.step(10)
    C.nudge(1)
    check(C.editing()[1] == 3 and C.fmt(rows[i - 1], 3) == 'Land', 'next option 3 Land: %s' % C.editing()[1])
    C.nudge(1)
    check(C.editing()[1] == 5 and C.fmt(rows[i - 1], 5) == 'Terminate', 'gap 4 stepped over: %s' % C.editing()[1])
    check(C.save() == 'saving', 'save started')
    ok = R.until(lambda: C.phase == 'Saved and verified', 20)
    check(ok and ints['NAV_RCL_ACT'] == 5, 'INT32 saved 5 and verified: %s %r' % (ints['NAV_RCL_ACT'], C.phase))
    print('lua%d vehicles + PX4 done' % ver)


# the shipped samples (tools/list_samples, the starter params.txt's parts with the # taken away): every
# row loads against this editor's own lists, nothing skipped (ulist.lua)
import glob
L = lupa.lua54.LuaRuntime()
U = L.eval('dofile')(os.path.join(SRC, 'ulist.lua').replace(os.sep, '/'))
SAMP = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'tools', 'list_samples')
for part, fname, up, ni, extra in (('plane', 'list.lua', True, 1, {}), ('copter', 'clist.lua', True, 1, {}),
                                   ('rover', 'rlist.lua', True, 1, {}), ('px4_copter', 'px4c.lua', True, 1, {'opts': True}),
                                   ('px4_plane', 'px4p.lua', True, 1, {'opts': True}), ('inav', 'ilist.lua', False, 1, {'inav': True}),
                                   ('bf', 'bflist.lua', False, 2, {})):
    text = open(os.path.join(SAMP, part + '.txt'), encoding='utf-8').read()
    m = L.eval('dofile')(os.path.join(SRC, fname).replace(os.sep, '/'))
    if fname == 'bflist.lua': m.forVersion(47)
    each = L.eval('function(m) return function(fn) for _, g in ipairs(m.GROUPS) do for _, r in ipairs(m.rows(g)) do fn(r) end end end end')(m)
    o = L.table_from(dict({'up': up, 'ni': ni, 'new': fname != 'bflist.lua', 'minmax': up}, **extra))
    res, info = U('@' + part + '\n' + text, L.table_from([L.table_from([part, ''])]), each, o)
    want = [l.split('|')[0].strip() for l in (x.split('#')[0].strip() for x in text.splitlines()) if l and not l.startswith(('[', '@'))]
    got = []
    if res:
        for gi in range(1, len(res.GROUPS) + 1):
            rs = res.rows(res.GROUPS[gi])
            got += [rs[i][ni] for i in range(1, len(rs) + 1)]
    check(res is not None and 'skipped' not in str(info) and [g.lower() for g in got] == [w.lower() for w in want],
          'sample @%s: %d rows, nothing skipped (%s)' % (part, len(want), info))
print('\nFAILURES: %d' % fails if fails else '\nALL PASS (samples)')
sys.exit(1 if fails else 0)
