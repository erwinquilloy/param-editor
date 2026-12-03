"""Build the SD-card folders and zips from src/ (src/common is shared byte for byte).
  python tools/build.py  ->  dist/EdgeTX/..., dist/Ethos/..., dist/*.zip"""
import os, re, shutil, zipfile
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
SRC, DIST = os.path.join(ROOT, 'src'), os.path.join(ROOT, 'dist')
ver = re.search(r'local VERSION = "([^"]+)"', open(os.path.join(SRC, 'edgetx', 'ParamEd.lua')).read()).group(1)
ver2 = re.search(r'local VERSION = "([^"]+)"', open(os.path.join(SRC, 'ethos', 'main.lua')).read()).group(1)
assert ver == ver2, 'EdgeTX %s and Ethos %s versions differ' % (ver, ver2)
COMMON = ['pick.lua', 'core.lua', 'mspcore.lua', 'list.lua', 'clist.lua', 'rlist.lua', 'px4c.lua', 'px4p.lua',
          'px4v.lua', 'ilist.lua', 'bflist.lua', 'ui_color.lua',
          'ulist.lua', 'params.txt', 'params_example.txt']
LAYOUT = {
    'EdgeTX': dict([('SCRIPTS/TOOLS/ParamEd.lua', 'edgetx/ParamEd.lua'), ('SCRIPTS/PARAMED/ui_bw.lua', 'edgetx/ui_bw.lua')]
                   + [('SCRIPTS/PARAMED/' + f, 'common/' + f) for f in COMMON]),
    'Ethos': dict([('scripts/parameditor/main.lua', 'ethos/main.lua'), ('scripts/parameditor/icon.png', 'ethos/icon.png')]
                  + [('scripts/parameditor/' + f, 'common/' + f) for f in COMMON]),
}
# EdgeTX: every .lua also as .luac, compiled on the PC by tools/luac32.py (the format EdgeTX 2.12 writes
# on a TX12 MK2 and a TX16S alike: Lua 5.3, 32-bit, stripped), dated 10 s after its .lua so EdgeTX
# loads it. Compiling on the radio needs the parser's memory on top of the rest: 0.3.0's core.lua
# (42 KB source) ran out on a TX12 MK2's first run ("not enough memory"; the second run was fine)
import subprocess, sys, tempfile
T0 = (2026, 12, 4, 12, 0, 0)
T1 = (2026, 12, 4, 12, 0, 10)
def luac(src_path):
    d = tempfile.mkdtemp()
    out = os.path.join(d, 'x.luac')
    subprocess.check_call([sys.executable, os.path.join(ROOT, 'tools', 'luac32.py'), src_path, out], stdout=subprocess.DEVNULL)
    data = open(out, 'rb').read()
    shutil.rmtree(d, ignore_errors=True)
    return data
shutil.rmtree(DIST, ignore_errors=True)
for tgt, files in LAYOUT.items():
    zp = os.path.join(DIST, 'OmniDeck_Param_Editor_%s_v%s.zip' % (tgt, ver))
    os.makedirs(DIST, exist_ok=True)
    with zipfile.ZipFile(zp, 'w', zipfile.ZIP_DEFLATED) as z:
        for dst, src in files.items():
            out = os.path.join(DIST, tgt, dst)
            os.makedirs(os.path.dirname(out), exist_ok=True)
            shutil.copyfile(os.path.join(SRC, src), out)
            z.writestr(zipfile.ZipInfo(dst, T0), open(out, 'rb').read(), zipfile.ZIP_DEFLATED)
            if tgt == 'EdgeTX' and dst.endswith('.lua'):
                z.writestr(zipfile.ZipInfo(dst + 'c', T1), luac(out), zipfile.ZIP_DEFLATED)
        z.write(os.path.join(ROOT, 'INSTALL.txt'), 'INSTALL_Param_Editor.txt')
    print(zp)
