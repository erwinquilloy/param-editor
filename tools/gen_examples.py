#!/usr/bin/env python3
"""The Param Editor's own-list files (Parameter list = User), in OmniDeck's params.txt format:
 - src/common/params_example.txt: every built-in list of this editor, one @ part each, to copy rows from
 - src/common/params.txt: the file a first install starts with: the short samples of tools/list_samples
   (the same as OmniDeck's), their rows off (#)

    python tools/gen_examples.py
"""
import os

from lupa import lua54

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', 'src', 'common')

PARTS = [   # part, list file, what it is for
    ('plane', 'list.lua', 'ArduPilot plane and quadplane (rows before any @ line are these too)'),
    ('copter', 'clist.lua', 'ArduPilot copter and helicopter'),
    ('rover', 'rlist.lua', 'ArduPilot rover and boat'),
    ('px4_copter', 'px4c.lua', 'PX4 multicopter (a VTOL uses @px4_plane, then @px4_copter)'),
    ('px4_plane', 'px4p.lua', 'PX4 fixed wing and VTOL'),
    ('inav', 'ilist.lua', 'INAV (CLI names)'),
    ('bf', 'bflist.lua', 'Betaflight (only these: Betaflight has no settings by name over the radio link)'),
]

RULES = """#
# Param Editor: the row "Parameter list" on the tab list (wheel to it, ENTER, or tap):
#   Auto   the built-in lists
#   User   this file: the part for the connected flight controller / vehicle is its whole list
#          (only the rows you put there). One with no rows here keeps its built-in list (the tab list
#          says so). The file is read when the list is made: leave the editor and open it again.
# The file: EdgeTX /SCRIPTS/PARAMED/params.txt   Ethos /scripts/parameditor/params.txt
#
#   @copter                 the part for one flight controller / vehicle:
#                             @plane @copter @rover     ArduPilot (rows before any @ line: @plane)
#                             @px4_copter @px4_plane    PX4 (a VTOL: @px4_plane, then @px4_copter)
#                             @inav @bf                 INAV, Betaflight
#   [TAB]                   the rows below go to this tab (at most 14 tabs, 12 characters each)
#   NAME | label | step | min | max | unit | options
#        only NAME is needed (ArduPilot / PX4 16 characters, INAV / Betaflight their CLI name). A name
#        from the built-in list keeps its options, range and editor; a label, step or unit here
#        replaces its own (ArduPilot / PX4: min / max too). options (PX4): value:name, e.g. 1:Hold,2:Return
# Lines starting with # are skipped. At most 100 rows per part. Armed: Air edits ON lets any row be
# saved. The same format as OmniDeck's params.txt: a file from OmniDeck works here.
"""


def rows(fname):
    L = lua54.LuaRuntime()
    m = L.execute(open(os.path.join(SRC, fname), encoding='utf-8').read())
    if fname == 'bflist.lua':
        m.forVersion(47)
    out = []
    for gi in range(1, len(m.GROUPS) + 1):
        g = m.GROUPS[gi]
        rs = m.rows(g)
        for i in range(1, len(rs) + 1):
            r = rs[i]
            if fname == 'bflist.lua':
                out.append((g, r[2], r[3], r[7]))
            else:
                out.append((g, r[1], r[2], r[6]))
    return out


def fmt(v):
    if v is None:
        return ''
    v = float(v)
    return str(int(v)) if v == int(v) else ('%g' % v)


def main():
    ex = ['# Param Editor: every built-in list, as it ships (an example: the editor doesn\'t read it)',
          '# Copy the rows you want into params.txt, under the same @ line.', RULES.rstrip('\n')]
    for part, fname, what in PARTS:
        ex += ['', '# ' + '=' * 94, '# ' + what, '@' + part]
        tab = None
        for g, name, label, step in rows(fname):
            if g != tab:
                ex.append('\n[%s]' % g)
                tab = g
            ex.append('%s | %s | %s' % (name, label, fmt(step)))
    with open(os.path.join(SRC, 'params_example.txt'), 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(ex) + '\n')
    st = ['# Param Editor: your own lists (Parameter list = User). The rows below are off (#): take the #',
          '# away from the ones you want. params_example.txt next to this file has every built-in list.',
          RULES.rstrip('\n')]
    for part, _, what in PARTS:
        body = [l for l in open(os.path.join(HERE, 'list_samples', part + '.txt'), encoding='utf-8').read().strip('\n').splitlines()
                if not l.startswith('#')]
        st += ['', '# ' + '=' * 94, '# ' + what, '@' + part]
        st += [('#' + l) if l.strip() and not l.strip().startswith(('#', '@', '[')) else l for l in body]
    with open(os.path.join(SRC, 'params.txt'), 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(st) + '\n')
    print('params_example.txt: %d lines, params.txt: %d lines' % (len(ex), len(st)))


if __name__ == '__main__':
    main()
