#!/usr/bin/env python3
"""Routines that two disassembled games share, so that each is analysed once.

Usage: shared_code.py <other repository> [run length, default 12]        run from the root of this repository

Compares the instructions of both src/ folders with every address and label masked, and lists the pairs of routines with a common run:
hits, routine here, routine there. A pair is a lead: read both before carrying a name over, and tag it I with the source in the note.
King of the Monsters 2 and Sengoku 2 have no common run of 8 instructions, so an empty list is a normal result.
"""
import collections
import glob
import re
import sys


def load(repo):
    out, label = [], ''
    for f in sorted(glob.glob(repo + '/src/*.s')):
        for line in open(f, errors='replace'):
            m = re.match(r'^([A-Za-z_]\w*):', line)
            if m:
                label, line = m.group(1), line[m.end():]
            line = '' if line.lstrip().startswith('*') else line.split('|')[0].strip()
            if not line or line[0] in '*#/':
                continue
            op, _, args = line.partition('\t') if '\t' in line else line.partition(' ')
            if op.startswith(('dc.', '.', 'ds.')):
                if op != '.include':
                    out.append((None, label))
                continue
            args = re.sub(r'\b(?!(?:[ad][0-7]|sp|pc|sr|ccr|usp)\b)[A-Za-z_]\w*', 'X', args)
            out.append((op + ' ' + re.sub(r'(?:0x|\$)[0-9a-fA-F]{5,}', 'X', args), label))
    return out


def runs(code, n):
    grams = collections.defaultdict(list)
    for i in range(len(code) - n + 1):
        w = [c[0] for c in code[i:i + n]]
        if None not in w and len(set(w)) >= n * 0.6:      # not a run of nop or of the same move
            grams[tuple(w)].append(i)
    return grams


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    n = int(sys.argv[2]) if len(sys.argv) > 2 else 12
    here, there = load('.'), load(sys.argv[1])
    a, b = runs(here, n), runs(there, n)
    pairs = collections.Counter((here[a[w][0]][1], there[b[w][0]][1]) for w in a.keys() & b.keys())
    print(f'{len(here)} and {len(there)} lines, {sum(pairs.values())} common runs of {n} instructions, {len(pairs)} pairs')
    for (x, y), k in pairs.most_common(200):
        print(k, x, y)


if __name__ == '__main__':
    main()
