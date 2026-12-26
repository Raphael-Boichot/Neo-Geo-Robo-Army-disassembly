#!/usr/bin/env python3
"""Candidates for hidden features, straight from the trace: run it as soon as the program is traced (`make hidden`).

Usage: hidden.py <build/prom.mame> [report.md]

1. Switches nobody turns on: work RAM that the program tests but only ever clears. Development switches are of this kind
   ($100000 and $100001 in King of the Monsters 2 and Sengoku 2). Writes through a register are not seen: check each candidate.
2. Reads of the DIP switches of the board ($300001) and of the settings kept by the system ROM.
3. Button codes: tables of single buttons or directions, such as the 99 credits code of King of the Monsters 2.
4. Texts that name a tool or a test.
5. Code that nothing calls: whole routines left in the ROM, such as the stage select of Mutation Nation. Until the trace is complete, many are
   only entries that the tracer missed: the first lines (text, buttons) are the ones to read.
6. Tests of the buttons, for codes written as instructions and not as tables. Copies of the pads that the game keeps in RAM are followed once.

Everything here is a candidate, tag ?. In the documentation, keep three separate lists: debug switches (RAM or DIP switches that the
game never sets), genuine menus, and codes that a player can enter.
"""
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_source as G  # noqa: E402
import symbols as S     # noqa: E402
import trace as T       # noqa: E402

SETTINGS = {0x300001: 'DIP switches of the board', 0x10FD82: 'BIOS_MVS_FLAG (0 = AES)', 0x10FD83: 'BIOS_COUNTRY_CODE'}
SETTINGS.update({0x10FD84 + i: f'soft DIP byte {i}' for i in range(16)})
SETTINGS.update({0x380000: 'REG_STATUS_B (Start, Select, card, AES or MVS)'})
BUTTONS = {0x01: 'Up', 0x02: 'Down', 0x04: 'Left', 0x08: 'Right', 0x10: 'A', 0x20: 'B', 0x40: 'C', 0x80: 'D'}
WORDS = re.compile(rb'DEBUG|TEST|EDIT|VIEWER|SELECT|SOUND|CODE|PALET|COLOR|CHECK|OBJECT|CREDIT|MUTEKI|INVINC|STAGE|AREA|ROUND|WARP|VERSION|(?:19|20)[89][0-9]')
SIZE = {'b': 1, 'w': 2, 'l': 4}


def ram_accesses(t):
    """(address, size, kind, instruction): kind = read, clear (0 written, or a bit cleared), write (anything else), address (lea, pea)"""
    for a in sorted(t.insn):
        ins = t.insn[a]
        mn, op = ins.mnemonic, ins.op_str.replace(' ', '')
        base = mn.split('.')[0]
        size = SIZE.get(mn.rsplit('.', 1)[-1], 1 if base in ('btst', 'bclr', 'bset', 'bchg', 'st', 'sf', 'tas') else 2)
        parts = re.split(r',(?![^(]*\))', op)
        for i, p in enumerate(parts):
            k = re.match(r'^\$([0-9a-f]+)\.[lw]$', p)
            if k:
                v = int(k.group(1), 16)
            else:
                k = re.match(r'^(-?)\$([0-9a-f]+)\(a5\)$', p)
                if not k and p != '(a5)' or G.A5_BASE is None or any(f <= a < e for f, e in G.FOREIGN_A5):
                    continue
                v = G.A5_BASE + (int(k.group(2), 16) * (-1 if k.group(1) else 1) if k else 0)
            dest = i == len(parts) - 1
            if base in ('lea', 'pea', 'jsr', 'jmp'):
                kind = 'address'
            elif base in ('clr', 'sf', 'bclr'):
                kind = 'clear'
            elif base in ('tst', 'btst', 'cmp', 'cmpi') or not dest:
                kind = 'read'
            elif base == 'move' and re.match(r'^#\$0+$', parts[0]):
                kind = 'clear'
            elif base == 'andi':
                kind = 'clear'
            else:
                kind = 'write'
            yield v, size, kind, ins


PADS = set(range(0x10FD94, 0x10FDAE))      # the four pads and the Start / Select bytes of the system ROM


def absolute(ins):
    """Operands of an instruction, with the RAM addressed through a5 written as absolute addresses: `-$3fe6(a5)` becomes `$10401a.l`"""
    if G.A5_BASE is None or any(f <= ins.address < e for f, e in G.FOREIGN_A5):
        return ins.op_str
    return re.sub(r'(?<![\w$])(-?)(?:\$([0-9a-f]+))?\(a5\)(?!\+)',
                  lambda k: f'${G.A5_BASE + int(k.group(2) or "0", 16) * (-1 if k.group(1) else 1):x}.l' if k.group(2) or not k.group(1) else k.group(0),
                  ins.op_str)


def operands(ins):
    """Absolute addresses of an instruction"""
    return [int(x, 16) for x in re.findall(r'(?<!#)\$([0-9a-f]{5,6})', absolute(ins))]


def bytes_read(ins):
    """Bytes of absolute addresses that an instruction reads: `move.w $101074,d0` reads $101074 and $101075"""
    a = operands(ins)
    if ins.mnemonic.startswith('move') and re.search(r', \$[0-9a-f]+(\.[lw])?$', absolute(ins)):
        a = a[:-1]
    n = SIZE.get(ins.mnemonic.rsplit('.', 1)[-1], 1)
    return {v + k for v in a for k in range(n)}


def pad_copies(t):
    """The pads of the system ROM and the RAM words where the game copies them (move pad,dN ... move dN,RAM), followed once more."""
    found, order = set(PADS), sorted(t.insn)
    for _ in range(2):
        for n, a in enumerate(order):
            i = t.insn[a]
            if not i.mnemonic.startswith('move') or not bytes_read(i) & found:
                continue
            dest = absolute(i).rsplit(', ', 1)[-1]
            if re.match(r'^\$10[0-9a-f]{4}', dest):
                found.add(int(dest[1:7], 16))
            elif re.match(r'^d[0-7]$', dest):
                for b in order[n + 1:n + 16]:
                    j = t.insn[b]
                    if j.mnemonic in T.STOPPERS:
                        break
                    if j.mnemonic.startswith('move') and absolute(j).startswith(dest + ', $10'):
                        found.add(operands(j)[0])
                    elif j.mnemonic.startswith('move') and absolute(j).endswith(', ' + dest):
                        break
    return {v for v in found if v in PADS or 0x100000 <= v < 0x10F300}


def orphan_body(t, start, limit=400):
    """Instructions reached from an entry by falling through and by branches, without entering calls"""
    seen, todo = {}, [start]
    while todo and len(seen) < limit:
        a = todo.pop()
        while a in t.insn and a not in seen and len(seen) < limit:
            i = seen[a] = t.insn[a]
            mn = i.mnemonic
            if mn.startswith('b') and not mn.startswith(('bs', 'btst', 'bclr', 'bchg')) or mn.startswith('db'):
                mm = re.search(r'\$([0-9a-f]+)$', i.op_str)
                if mm:
                    todo.append(int(mm.group(1), 16))
            if mn in T.STOPPERS or mn.startswith('bra'):
                break
            a += i.size
    return [seen[a] for a in sorted(seen)]


def main():
    rom = G.swap(open(sys.argv[1], 'rb').read())
    t = T.trace(rom, T.load_hints(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hints.txt')))
    G.setup(rom, t)
    kinds, _ = T.summary(rom, t)
    out = ['# Hidden features: candidates', '', 'Written by `tools/hidden.py`. Every line is a candidate (?) until it is read in the code and tried in MAME.', '']

    touched, reads, loaded, settings = {}, {}, set(), {}
    for v, size, kind, ins in ram_accesses(t):
        if v in SETTINGS and kind == 'read':
            settings.setdefault(v, []).append(ins)
        if not 0x100000 <= v < 0x10F300:
            continue
        for b in range(v, v + size):
            if kind == 'address':
                loaded.add(b)
            else:
                touched.setdefault(b, set()).add(kind)
        if kind == 'read' and ins.mnemonic.split('.')[0] in ('btst', 'tst', 'cmpi', 'move'):
            reads.setdefault(v, []).append(ins)
    out += ['## 1. Tested, never set', '',
            '`cleared`: the program clears it at least once, the strongest sign. `address taken`: a pointer to it exists, so it may be written through a register.', '',
            '| Address | Name | Cleared | Address taken | Tests |', '|---|---|---|---|---|']
    rows = []
    for v, tests in reads.items():
        width = max(SIZE.get(i.mnemonic.rsplit('.', 1)[-1], 1) for i in tests)
        if any('write' in touched.get(v + k, ()) for k in range(width)):       # a word read whose low byte is written is set
            continue
        cleared = 'clear' in touched[v]
        rows.append((v not in (0x100000, 0x100001), not cleared, v in loaded, v, tests))
    for _, unclear, taken, v, tests in sorted(rows, key=lambda r: r[:4]):
        text = ', '.join(f'`{i.address:06X}` {i.mnemonic} {i.op_str.split(",")[0] if i.op_str.startswith("#") else ""}'.strip() for i in tests[:12])
        out.append(f'| `${v:06X}` | {S.RAM.get(v, "")} | {"no" if unclear else "yes"} | {"yes" if taken else "no"} | {text}{" ..." if len(tests) > 12 else ""} |')
    out += ['', '## 2. Board and system settings read by the game', '', '| Address | What | Read at |', '|---|---|---|']
    for v, users in sorted(settings.items()):
        out.append(f'| `${v:06X}` | {SETTINGS[v]} | {", ".join(f"`{i.address:06X}`" for i in users[:16])}{" ..." if len(users) > 16 else ""} |')

    out += ['', '## 3. Tables that look like button codes', '',
            'Runs of 6 to 24 single buttons with an instruction that loads their address. `read near input`: that code also reads the pads.', '',
            '| Table | Loaded at | Read near input | Buttons |', '|---|---|---|---|']
    pad_ram = pad_copies(t)
    pads = {a for a, i in t.insn.items() if bytes_read(i) & pad_ram}
    order = sorted(t.insn)
    for v in sorted(t.refs):
        o = v - T.BASE
        if not T.in_rom(v) or o < 0x200 or kinds[o] != 'D':
            continue
        users = sorted(s for s, k in t.refs[v] if s in t.insn)
        for step in (1, 2):                     # bytes, or words
            run = []
            while len(run) < 40 and o + step * (len(run) + 1) <= T.SIZE:
                b = int.from_bytes(rom[o + step * len(run):o + step * (len(run) + 1)], 'big')
                if b not in BUTTONS:
                    break
                run.append(b)
            if users and 6 <= len(run) <= 24 and len(set(run)) >= 2 and (len(set(run)) < len(run) or run not in (sorted(run), sorted(run, reverse=True))):
                near = any(abs(p - u) < 0x100 for u in users for p in pads)
                out.append(f'| `${v:06X}` | {", ".join(f"`{u:06X}`" for u in users[:4])} | {"yes" if near else "no"} | {" ".join(BUTTONS[b] for b in run)} |')
                break

    out += ['', '## 4. Texts', '', '| Address | Text |', '|---|---|']
    for mm in re.finditer(rb'[ -~]{4,60}', rom):
        if kinds[mm.start()] == 'D' and WORDS.search(mm.group().upper()) and sum(65 <= c <= 90 or 97 <= c <= 122 or c == 32 for c in mm.group()) >= 0.6 * len(mm.group()):
            out.append(f'| `${T.BASE + mm.start():06X}` | {mm.group().decode().replace("|", " ").strip()} |')
    out += ['', '## 5. Code that nothing calls', '', '| Entry | Instructions | Buttons read | Texts |', '|---|---|---|---|']
    rows5 = []
    for a in sorted({a for a, _ in t.speculative if a in t.insn}):
        body = orphan_body(t, a)
        texts = []
        for i in body:
            tgt, _ = t.ea_target(i)
            for v in {tgt, *(int(x, 16) for x in re.findall(r'^#\$([0-9a-f]{3,6}), a[0-6]$', i.op_str))} - {None}:
                mm = re.match(rb'[ -~]{5,40}', rom[v - T.BASE:v - T.BASE + 40]) if T.in_rom(v) and kinds[v - T.BASE] == 'D' else None
                if mm and G.TEXT_RUN.match(mm.group()):
                    texts.append(mm.group().decode().replace('|', ' ').strip())
        pads5 = any(bytes_read(i) & pad_ram for i in body)
        rows5.append((-(bool(texts) * 2 + pads5), -len(body), a, pads5, texts))
    for _, n, a, pads5, texts in sorted(rows5)[:40]:
        out.append(f'| `{a:06X}` | {-n} | {"yes" if pads5 else "no"} | {", ".join(dict.fromkeys(texts))[:120]} |')
    out += [f'', f'{len(rows5)} entries in all, the 40 most promising above.', '', '## 6. Tests of the buttons', '',
            'Pads and copies: ' + ', '.join(f'`${v:06X}`' for v in sorted(pad_ram - PADS)) + ' and those of the system ROM' + '.', '', '| Address | Test |', '|---|---|']
    for a in sorted(t.insn):
        i = t.insn[a]
        if bytes_read(i) & pad_ram and not re.search(r', \$10[0-9a-f]{4}\.l$', absolute(i)) or i.mnemonic[:4] in ('btst', 'cmpi') and bytes_read(i) & pad_ram:
            out.append(f'| `{a:06X}` | `{i.mnemonic} {absolute(i)}` |')
    text = '\n'.join(out) + '\n'
    if len(sys.argv) > 2:
        open(sys.argv[2], 'w').write(text)
        print(f'{sys.argv[2]}: {len(rows)} RAM candidates, {len(settings)} settings read')
    else:
        print(text)


if __name__ == '__main__':
    main()
