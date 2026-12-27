"""Records of Robo Army only, used by symbols/data_layout.csv (see tools/layout.py).

Each public method yields (cells, comment) for each source line. The variable lengths were read in the routine named in its text.
"""
OPERATIONS = {1: 'object', 2: 'object, two players only', 3: 'wait until the objects are beaten', 4: 'climbing area', 5: 'scroll byte $10406A', 6: 'byte $1040AC',
              7: 'automatic animation', 8: 'water', 9: 'sound', 10: 'palette animation', 11: 'area'}


class Records:
    def palette_set(self, start, end, row):
        """palette number then 15 colours, up to a negative word (Palette_LoadSet)"""
        a = start
        while a < end:
            if self.word(a) & 0x8000:
                yield 'w', 'end'
                a += 2
            else:
                yield 'w' * 16, ''
                a += 32

    def spawn_script(self, start, end, row):
        """operation byte then its arguments, up to a zero (Stage_Spawn)"""
        a = start
        while a < end:
            op = self.rom[a]
            n = 12 if op in (1, 2) else 2 if 4 <= op <= 11 else 1
            n = min(n, end - a)
            note = OPERATIONS.get(op, 'end' if op == 0 else 'filler')
            yield 'b' * n, note + (f', type ${self.rom[a + 2] + 0x20:02X}' if op in (1, 2) else '')
            a += n

    def text_block(self, start, end, row):
        """place in the fix layer and high byte of the tiles, last column, last line, then the tiles line by line as bytes,
        or as words when the low byte of the second word is not zero (Text_Draw)"""
        a = start
        while a < end:
            if a & 1 or (self.rom[a] & 0xF0) != 0x70:
                yield 'b', ''
                a += 1
                continue
            words, wide, high = self.rom[a + 3], self.rom[a + 4] + 1, self.rom[a + 5] + 1
            yield 'wwbb', f'{wide} columns, {high} lines'
            a += 6
            for _ in range(high):
                line = self.rom[a:a + wide]
                if words:
                    yield 'w' * wide, ''
                    a += 2 * wide
                else:
                    yield ('t' if self.printable(line) else 'b') * wide, ''
                    a += wide

    def message(self, start, end, row):
        """place, high byte, then the tiles up to $FF (Text_DrawMessage)"""
        a = start
        while a < end:
            if a & 1:
                yield 'b', ''
                a += 1
                continue
            yield 'ww', ''
            a += 4
            stop = self.rom.index(0xFF, a)
            yield ('t' if self.printable(self.rom[a:stop]) else 'b') * (stop - a), ''
            yield 'b', 'end'
            a = stop + 1

    def big_text(self, start, end, row):
        """place, palette, then one word for each big letter up to a negative word (Text_DrawBig)"""
        a = start
        while a < end:
            if not self.word(a):                                 # blank words after one text, not read
                yield 'w', ''
                a += 2
                continue
            yield 'ww', ''
            a += 4
            n = 0
            while not self.word(a + 2 * n) & 0x8000:
                n += 1
            yield 'w' * n if n else 'w', '' if n else 'end'
            a += 2 * n
            if n:
                yield 'w', 'end'
            a += 2

    def stage_name(self, start, end, row):
        """line, column, width, height, then the tiles (Stage_DrawName)"""
        yield 'wwww', 'column, line, width, height'
        wide = self.word(start + 4)
        for _ in range((end - start - 8) // (2 * wide)):
            yield 'w' * wide, ''

    def text(self, start, end, row):
        """letters, cut at the bytes that are not letters"""
        a = start
        while a < end:
            b = a
            while b < end and self.printable(self.rom[b:b + 1]):
                b += 1
            if b > a:
                yield 't' * (b - a), ''
            else:
                yield 'b', 'end' if self.rom[a] == 0xFF else ''
                b = a + 1
            a = b

    def editor_text(self, start, end, row):
        """line, column, then letters up to $FF (PalEdit)"""
        a = start
        while a < end:
            yield 'bb', 'line, column'
            stop = self.rom.index(0xFF, a + 2)
            yield 't' * (stop - a - 2), ''
            yield 'b', 'end'
            a = stop + 1

    @staticmethod
    def printable(line):
        return all(32 <= c < 127 and c not in (34, 92) for c in line)
