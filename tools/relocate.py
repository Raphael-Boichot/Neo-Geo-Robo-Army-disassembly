#!/usr/bin/env python3
"""Relocation test: build the program with every module moved, to prove that no address is left as a number.

usage: relocate.py <src_dir> <out_dir> [pad bytes, default 16]

Copies the source to <out_dir>/src, adds <pad> bytes in front of each module after header.s, and lets the free blocks
(`.org` lines) absorb the growth. Writes p1.bin (linear) and the P ROMs of game.json (MAME order). The result differs from the original
program and is only for tests: run it in MAME from its own ROM folder (it does not match MAME's checksums).
"""
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import config    # noqa: E402


def main():
    src, out = sys.argv[1], sys.argv[2]
    pad = int(sys.argv[3], 0) if len(sys.argv) > 3 else 16
    dst = os.path.join(out, 'src')
    shutil.rmtree(dst, ignore_errors=True)
    shutil.copytree(src, dst)
    files = re.findall(r'\.include\s+"([a-z0-9_]+\.s)"', open(os.path.join(src, 'p1.s')).read())
    if len(files) < 2:
        sys.exit('relocate.py: the source is in one piece, fill symbols/modules.csv first')
    for f in files:
        p = os.path.join(dst, f)
        t = open(p).read()
        if f != 'header.s':
            t = '\t.rept\t%d\n\tdc.w\t0x4E71\n\t.endr\n' % (pad // 2) + t
        open(p, 'w').write(t)
    obj, elf = os.path.join(out, 'p1.o'), os.path.join(out, 'p1.bin')
    subprocess.run(['m68k-linux-gnu-as', '-m68000', '--register-prefix-optional', '-I', dst, '-o', obj,
                    os.path.join(dst, 'p1.s')], check=True)
    subprocess.run(['m68k-linux-gnu-ld', '--oformat', 'binary', '-Ttext', '0', '-o', elf, obj], check=True)
    b = open(elf, 'rb').read()
    size = sum(config.number(n) for _, n in config.C['program'])
    if len(b) > size and set(b[size:]) <= {0xFF, 0x00}:
        b = b[:size]                     # only the final fill was pushed out
    if len(b) != size:
        sys.exit(f'size {len(b):X}: used bytes pushed past the end of the program')
    open(elf, 'wb').write(b)
    s = bytes(b[i ^ 1] for i in range(len(b)))
    at = 0
    for name, n in config.C['program']:
        open(os.path.join(out, name), 'wb').write(s[at:at + config.number(n)])
        at += config.number(n)
    print(f'{len(files) - 1} modules moved by {pad} bytes or more')


if __name__ == '__main__':
    main()
