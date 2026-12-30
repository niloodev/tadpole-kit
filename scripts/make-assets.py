#!/usr/bin/env python3
"""Builds the kit's images from assets/symbol.txt. No dependencies.
  python3 scripts/make-assets.py
Writes assets/symbol.svg, assets/banner.svg, assets/social-preview.png and .claude-plugin/icon.png.
Every image is the 16 x 16 grid and a 5 x 7 pixel alphabet scaled by whole numbers, in two colours."""
import os, struct, sys, zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TILE, INK, TEXT, DIM = '#14171d', '#4ee98a', '#e8ecf1', '#8791a1'

GLYPHS = {
    'A': ['.###.', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
    'D': ['####.', '#...#', '#...#', '#...#', '#...#', '#...#', '####.'],
    'E': ['#####', '#....', '#....', '####.', '#....', '#....', '#####'],
    'G': ['.####', '#....', '#....', '#.###', '#...#', '#...#', '.####'],
    'H': ['#...#', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
    'I': ['#####', '..#..', '..#..', '..#..', '..#..', '..#..', '#####'],
    'K': ['#...#', '#..#.', '#.#..', '##...', '#.#..', '#..#.', '#...#'],
    'L': ['#....', '#....', '#....', '#....', '#....', '#....', '#####'],
    'N': ['#...#', '##..#', '#.#.#', '#.#.#', '#..##', '#...#', '#...#'],
    'O': ['.###.', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
    'P': ['####.', '#...#', '#...#', '####.', '#....', '#....', '#....'],
    'R': ['####.', '#...#', '#...#', '####.', '#.#..', '#..#.', '#...#'],
    'S': ['.####', '#....', '#....', '.###.', '....#', '....#', '####.'],
    'T': ['#####', '..#..', '..#..', '..#..', '..#..', '..#..', '..#..'],
    'W': ['#...#', '#...#', '#...#', '#.#.#', '#.#.#', '##.##', '#...#'],
    '-': ['.....', '.....', '.....', '#####', '.....', '.....', '.....'],
    ',': ['.....', '.....', '.....', '.....', '.....', '..#..', '.#...'],
    ' ': ['.....'] * 7,
}


def symbol():
    rows = [l.rstrip('\n') for l in open(os.path.join(ROOT, 'assets', 'symbol.txt')) if not l.startswith('#') and l.strip()]
    if len(rows) != 16 or any(len(r) != 16 or set(r) - set('.G') for r in rows):
        sys.exit('assets/symbol.txt: need 16 rows of 16 characters, "." or "G"')
    return [[c == 'G' for c in r] for r in rows]


def text_cells(text):
    """Pixel cells of a line of text: a list of 7 rows of booleans, one empty column between letters."""
    out = [[] for _ in range(7)]
    for i, ch in enumerate(text.upper()):
        g = GLYPHS[ch]
        for y in range(7):
            out[y] += [c == '#' for c in g[y]] + ([False] if i < len(text) - 1 else [])
    return out


def runs(cells):
    """Horizontal runs of ink as (x, y, width)."""
    for y, row in enumerate(cells):
        x = 0
        while x < len(row):
            if row[x]:
                x0 = x
                while x < len(row) and row[x]:
                    x += 1
                yield x0, y, x - x0
            else:
                x += 1


class Canvas:
    def __init__(self, w, h, bg):
        self.w, self.h, self.bg, self.rects = w, h, bg, []

    def draw(self, cells, x, y, scale, colour):
        for cx, cy, cw in runs(cells):
            self.rects.append((x + cx * scale, y + cy * scale, cw * scale, scale, colour))

    def svg(self, title):
        body = ''.join(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}"/>' for x, y, w, h, c in self.rects)
        return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" width="{self.w}" height="{self.h}" '
                f'shape-rendering="crispEdges" role="img" aria-label="{title}"><title>{title}</title>'
                f'<rect width="{self.w}" height="{self.h}" fill="{self.bg}"/>{body}</svg>\n')

    def png(self):
        rgb = lambda c: bytes(int(c[i:i + 2], 16) for i in (1, 3, 5))
        rows = [bytearray(rgb(self.bg) * self.w) for _ in range(self.h)]
        for x, y, w, h, c in self.rects:
            for yy in range(y, y + h):
                rows[yy][x * 3:(x + w) * 3] = rgb(c) * w
        raw = b''.join(b'\x00' + bytes(r) for r in rows)
        chunk = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
        return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', self.w, self.h, 8, 2, 0, 0, 0))
                + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b''))


def write(path, data):
    path = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(data if isinstance(data, bytes) else data.encode())
    print('wrote', os.path.relpath(path, ROOT))


def main():
    sym = symbol()
    name, line = text_cells('tadpole-kit'), text_cells('how I work with AI agents, written down')

    c = Canvas(16, 16, TILE); c.draw(sym, 0, 0, 1, INK)
    write('assets/symbol.svg', c.svg('tadpole-kit'))

    c = Canvas(512, 512, TILE); c.draw(sym, 0, 0, 32, INK)
    write('.claude-plugin/icon.png', c.png())

    # README banner: symbol at 8x, name at 6x, line at 2x
    c = Canvas(960, 240, TILE)
    c.draw(sym, 80, 56, 8, INK)
    c.draw(name, 256, 76, 6, TEXT)
    c.draw(line, 256, 142, 2, DIM)
    write('assets/banner.svg', c.svg('tadpole-kit: how I work with AI agents, written down'))

    # Social preview, the size GitHub asks for
    c = Canvas(1280, 640, TILE)
    c.draw(sym, 96, 192, 16, INK)
    c.draw(name, 416, 232, 10, TEXT)
    c.draw(line, 416, 340, 3, DIM)
    write('assets/social-preview.png', c.png())


if __name__ == '__main__':
    main()
