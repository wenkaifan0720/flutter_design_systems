# Builds the typefaces pixel_art_ui bundles, from the upstream releases:
#
#   python3 tool/fonts/build_fonts.py \
#       --fusion10 fusion-pixel-10px-proportional-latin.ttf \
#       --fusion12 fusion-pixel-12px-proportional-latin.ttf \
#       --unifont unifont-17.0.03.otf \
#       --out assets/fonts
#
# Fusion Pixel Font (https://github.com/TakWolf/fusion-pixel-font, release
# 2026.11.10, proportional TTF) and GNU Unifont 17.0.03 (OTF), both under the
# SIL Open Font License 1.1. Needs fontTools (pip install fonttools).
#
# What it does to them:
# * Fusion Pixel 10 and 12: subset to Latin, Greek, Cyrillic, Vietnamese and
#   the symbols an interface uses; renamed. Their outlines already sit on a
#   100-unit grid, one font pixel each.
# * Unifont: subset to the combining marks, Hebrew, Arabic and Thai, its
#   outlines converted to TrueType, and its em changed so one Unifont pixel is
#   one font pixel of a 10 px or a 12 px face. A 'mark' feature with zero
#   offsets is added, so a shaper keeps each mark where Unifont drew it instead
#   of centring it on its base (centring puts it half a pixel off the grid).
# * Every face: the underline one font pixel thick, one pixel under the
#   baseline, so a text field's composing underline lands on the grid; the
#   strike one font pixel thick, its position half a pixel up from a pixel
#   edge (renderers centre the stroke on it).
# * Every face: each glyph's pixels redrawn as one contour per group of
#   pixels that touch, corners included. FreeType's auto-hinter (the web
#   renderer hints text lightly) lifts the topmost contour of an accented
#   letter until it clears the contour under it; a tilde or an acute drawn
#   as separate pixel runs that meet at a corner had its top run lifted a
#   device pixel. As one contour, the accent already clears its letter.
# * The 10 px face: its slashed zero redrawn plain (see plain_zero).
# * Fusion Pixel 10 and 12: a minus sign (U+2212) added, the plus sign's bar
#   (see minus_sign), and a thin and a narrow no-break space (U+2009,
#   U+202F), half a space in whole pixels (see narrow_spaces).
#
# --cjk LOCALE --fusion10 <locale ttf> --fusion12 <locale ttf> builds a
# companion's faces instead: the locale's national character set (JIS X 0208,
# GB 2312, Big5, KS X 1001 with all of Hangul) from Fusion Pixel's variant for
# that locale.
import argparse
import os

from fontTools import subset
from fontTools.otlLib.builder import buildAnchor, buildMarkBasePos
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont, newTable

INTERFACE = (
    list(range(0x20, 0x7F)) + list(range(0xA0, 0x300)) + list(range(0x370, 0x530))
    + list(range(0x1E00, 0x2000)) + list(range(0x2000, 0x20D0))
    + list(range(0x2100, 0x2460)) + list(range(0x2460, 0x2800))
    + list(range(0x2B00, 0x2C00)) + list(range(0xFB00, 0xFB07)) + [0xFFFD]
)
MARKS_AND_RTL = (
    list(range(0x300, 0x370)) + list(range(0x590, 0x600)) + list(range(0x600, 0x700))
    + list(range(0x750, 0x780)) + list(range(0x8A0, 0x900)) + list(range(0xE00, 0xE80))
    + list(range(0xFB1D, 0xFB50)) + list(range(0xFB50, 0xFE00)) + list(range(0xFE70, 0xFF00))
    + [0x20, 0xA0, 0x25CC, 0x200C, 0x200D, 0x200E, 0x200F, 0x2066, 0x2067, 0x2068, 0x2069]
)


def charset(encoding, lead, trail):
    found = set()
    for a in lead:
        for b in trail:
            try:
                text = bytes([a, b]).decode(encoding)
            except UnicodeDecodeError:
                continue
            if len(text) == 1:
                found.add(ord(text))
    return found


def cjk_set(locale):
    high = range(0xA1, 0xFF)
    if locale == 'ja':
        return charset('euc_jp', high, high)
    if locale == 'zh_hans':
        return charset('gb2312', high, high)
    if locale == 'zh_hant':
        return charset('big5', range(0xA1, 0xFA), list(range(0x40, 0x7F)) + list(high))
    if locale == 'ko':
        return charset('euc_kr', high, high) | set(range(0xAC00, 0xD7A4))
    raise SystemExit('unknown locale ' + locale)


def cut(font, unicodes):
    options = subset.Options()
    options.layout_features = ['*']
    options.name_IDs = ['*']
    options.notdef_outline = True
    options.glyph_names = False
    cmap = font.getBestCmap()
    sub = subset.Subsetter(options)
    sub.populate(unicodes=[u for u in unicodes if u in cmap])
    sub.subset(font)


def rename(font, family):
    for record in font['name'].names:
        if record.nameID in (1, 16):
            record.string = family
        elif record.nameID == 4:
            record.string = family
        elif record.nameID == 6:
            record.string = family.replace(' ', '')
        elif record.nameID == 3:
            record.string = family.replace(' ', '') + '-pixel_art_ui'


def underline(font, pixel):
    # The underline one font pixel thick, one pixel under the baseline; the
    # strike one pixel thick through the middle of the x-height.
    font['post'].underlinePosition = -pixel
    font['post'].underlineThickness = pixel
    os2 = font['OS/2']
    x_height = round(getattr(os2, 'sxHeight', 0) / pixel) or 5
    os2.yStrikeoutSize = pixel
    os2.yStrikeoutPosition = (x_height // 2 + 1) * pixel + pixel // 2


def _pixels(contours):
    # The pixels inside whole-pixel polygons, by the nonzero rule.
    xs = [x for c in contours for x, _ in c]
    ys = [y for c in contours for _, y in c]
    filled = set()
    for py in range(min(ys), max(ys)):
        cy = py + 0.5
        for px in range(min(xs), max(xs)):
            cx = px + 0.5
            wind = 0
            for c in contours:
                for (x0, y0), (x1, y1) in zip(c, c[1:] + c[:1]):
                    side = (x1 - x0) * (cy - y0) - (cx - x0) * (y1 - y0)
                    if y0 <= cy < y1 and side > 0:
                        wind += 1
                    elif y1 <= cy < y0 and side < 0:
                        wind -= 1
            if wind:
                filled.add((px, py))
    return filled


def _trace(filled):
    # Outlines of the pixels, filled side on the left; where two pixels meet
    # only at a corner the outline turns right, keeping them one contour.
    out = {}

    def edge(a, b):
        out.setdefault(a, []).append(b)

    for x, y in filled:
        if (x, y - 1) not in filled:
            edge((x, y), (x + 1, y))
        if (x + 1, y) not in filled:
            edge((x + 1, y), (x + 1, y + 1))
        if (x, y + 1) not in filled:
            edge((x + 1, y + 1), (x, y + 1))
        if (x - 1, y) not in filled:
            edge((x, y + 1), (x, y))
    loops = []
    while out:
        # The lowest of the leftmost corners: never one where pixels meet at
        # a corner, so the loop closes the first time it comes back.
        start = min(out)
        here, came, loop = start, None, []
        while True:
            loop.append(here)
            nexts = out[here]
            to = nexts[0]
            if came is not None and len(nexts) > 1:
                dx, dy = here[0] - came[0], here[1] - came[1]
                right = (here[0] + dy, here[1] - dx)
                if right in nexts:
                    to = right
            nexts.remove(to)
            if not nexts:
                del out[here]
            came, here = here, to
            if here == start:
                break
        # Drop the corners that are not corners.
        n = len(loop)
        kept = [
            p for i, p in enumerate(loop)
            if (p[0] - loop[i - 1][0]) * (loop[(i + 1) % n][1] - p[1])
            != (p[1] - loop[i - 1][1]) * (loop[(i + 1) % n][0] - p[0])
        ]
        loops.append(kept)
    return loops


def join_diagonals(font, unit):
    glyf = font['glyf']
    metrics = font['hmtx'].metrics
    joined = 0
    for name in font.getGlyphOrder():
        glyph = glyf[name]
        if glyph.isComposite() or glyph.numberOfContours <= 1:
            continue
        coords, ends, flags = glyph.getCoordinates(glyf)
        if any(x % unit or y % unit for x, y in coords) or any(not f & 1 for f in flags):
            continue
        contours, start = [], 0
        for end in ends:
            contours.append([(x // unit, y // unit) for x, y in coords[start:end + 1]])
            start = end + 1
        filled = _pixels(contours)
        loops = _trace(filled)
        if len(loops) >= len(contours):
            continue
        pen = TTGlyphPen(None)
        for loop in loops:
            # TrueType winds outer contours clockwise.
            loop = loop[::-1]
            pen.moveTo((loop[0][0] * unit, loop[0][1] * unit))
            for x, y in loop[1:]:
                pen.lineTo((x * unit, y * unit))
            pen.closePath()
        redrawn = pen.glyph()
        redrawn.recalcBounds(glyf)
        again, start = [], 0
        rc, rends, _ = redrawn.getCoordinates(glyf)
        for end in rends:
            again.append([(x // unit, y // unit) for x, y in rc[start:end + 1]])
            start = end + 1
        assert _pixels(again) == filled, name
        glyf[name] = redrawn
        metrics[name] = (metrics[name][0], redrawn.xMin)
        joined += 1
    return joined



def to_truetype(font):
    order = font.getGlyphOrder()
    glyphs = font.getGlyphSet()
    font['loca'] = newTable('loca')
    font['glyf'] = glyf = newTable('glyf')
    glyf.glyphOrder = order
    glyf.glyphs = {}
    for name in order:
        pen = TTGlyphPen(glyphs)
        glyphs[name].draw(Cu2QuPen(pen, 1.0, reverse_direction=True))
        glyf.glyphs[name] = pen.glyph()
    del font['CFF ']
    glyf.compile(font)
    metrics = font['hmtx'].metrics
    for name in order:
        advance, _ = metrics[name]
        metrics[name] = (advance, getattr(glyf.glyphs[name], 'xMin', 0) or 0)
    maxp = newTable('maxp')
    maxp.tableVersion = 0x00010000
    for key in ('maxZones', 'maxTwilightPoints', 'maxStorage', 'maxFunctionDefs',
                'maxInstructionDefs', 'maxStackElements', 'maxSizeOfInstructions',
                'maxComponentElements'):
        setattr(maxp, key, 1 if key == 'maxZones' else 0)
    font['maxp'] = maxp
    maxp.compile(font)
    font['post'].formatType = 3.0
    font.sfntVersion = '\x00\x01\x00\x00'


def keep_marks_in_place(font):
    # A 'mark' lookup whose every anchor is (0, 0): each mark stays exactly
    # where Unifont drew it over the base before it.
    # Unifont has no GDEF: marks are the glyphs of the nonspacing and
    # enclosing marks (Mn, Me); every other glyph is a base.
    import unicodedata
    from fontTools.ttLib.tables import otTables as ot
    cmap = font.getBestCmap()
    marks = sorted({g for u, g in cmap.items() if unicodedata.category(chr(u)) in ('Mn', 'Me')})
    bases = sorted(g for g in font.getGlyphOrder() if g not in marks and g != '.notdef')
    if not marks:
        return 0
    gdef = newTable('GDEF')
    gdef.table = ot.GDEF()
    gdef.table.Version = 0x00010000
    class_def = ot.GlyphClassDef()
    class_def.classDefs = {**{g: 1 for g in bases}, **{g: 3 for g in marks}}
    gdef.table.GlyphClassDef = class_def
    gdef.table.AttachList = None
    gdef.table.LigCaretList = None
    gdef.table.MarkAttachClassDef = None
    font['GDEF'] = gdef
    zero = buildAnchor(0, 0)
    subtables = buildMarkBasePos({m: (0, zero) for m in marks}, {b: {0: zero} for b in bases}, font.getReverseGlyphMap())
    from fontTools.otlLib.builder import buildLookup
    lookup = buildLookup(subtables, flags=0)
    gpos = font['GPOS'].table
    if gpos.LookupList is None:
        gpos.LookupList = ot.LookupList()
        gpos.LookupList.Lookup = []
    gpos.LookupList.Lookup.append(lookup)
    gpos.LookupList.LookupCount = len(gpos.LookupList.Lookup)
    index = gpos.LookupList.LookupCount - 1
    feature = ot.Feature()
    feature.FeatureParams = None
    feature.LookupListIndex = [index]
    feature.LookupCount = 1
    record = ot.FeatureRecord()
    record.FeatureTag = 'mark'
    record.Feature = feature
    if gpos.FeatureList is None:
        gpos.FeatureList = ot.FeatureList()
        gpos.FeatureList.FeatureRecord = []
    gpos.FeatureList.FeatureRecord.append(record)
    gpos.FeatureList.FeatureCount = len(gpos.FeatureList.FeatureRecord)
    feature_index = gpos.FeatureList.FeatureCount - 1
    for script in gpos.ScriptList.ScriptRecord:
        systems = [script.Script.DefaultLangSys] + [r.LangSys for r in script.Script.LangSysRecord]
        for system in systems:
            if system is None:
                continue
            system.FeatureIndex = list(system.FeatureIndex) + [feature_index]
            system.FeatureCount = len(system.FeatureIndex)
    return len(marks)


def plain_zero(font, unit):
    # The 10 px face's zero is four pixels wide, and its slash fills its
    # middle: at size it reads as an 8. Drawn as a plain oval it is told from
    # the 8 by its open middle and from the O by its width (four pixels to
    # five).
    glyf = font['glyf']
    name = font.getBestCmap().get(ord('0'))
    if name is None:
        return
    coords, ends, _ = glyf[name].getCoordinates(glyf)
    contours, start = [], 0
    for end in ends:
        contours.append([(x // unit, y // unit) for x, y in coords[start:end + 1]])
        start = end + 1
    filled = _pixels(contours)
    x0, x1 = min(x for x, _ in filled), max(x for x, _ in filled)
    y0, y1 = min(y for _, y in filled), max(y for _, y in filled)
    oval = {(x, y) for x in (x0, x1) for y in range(y0 + 1, y1)}
    oval |= {(x, y) for y in (y0, y1) for x in range(x0 + 1, x1)}
    pen = TTGlyphPen(None)
    for loop in _trace(oval):
        loop = loop[::-1]
        pen.moveTo((loop[0][0] * unit, loop[0][1] * unit))
        for x, y in loop[1:]:
            pen.lineTo((x * unit, y * unit))
        pen.closePath()
    redrawn = pen.glyph()
    redrawn.recalcBounds(glyf)
    glyf[name] = redrawn
    metrics = font['hmtx'].metrics
    metrics[name] = (metrics[name][0], redrawn.xMin)


def minus_sign(font, unit):
    # Fusion Pixel has no minus sign (U+2212), which a number's sign is
    # written with (ui_core writes a fall with it). Drawn as the plus sign's
    # bar on the plus sign's advance, it lines up with the plus and sits on
    # its axis.
    cmap = font.getBestCmap()
    plus = cmap.get(ord('+'))
    if plus is None or 0x2212 in cmap:
        return
    glyf = font['glyf']
    coords, ends, _ = glyf[plus].getCoordinates(glyf)
    contours, start = [], 0
    for end in ends:
        contours.append([(x // unit, y // unit) for x, y in coords[start:end + 1]])
        start = end + 1
    rows = {}
    for x, y in _pixels(contours):
        rows.setdefault(y, set()).add(x)
    widest = max(len(r) for r in rows.values())
    bar = {(x, y) for y, r in rows.items() if len(r) == widest for x in r}
    pen = TTGlyphPen(None)
    for loop in _trace(bar):
        loop = loop[::-1]
        pen.moveTo((loop[0][0] * unit, loop[0][1] * unit))
        for x, y in loop[1:]:
            pen.lineTo((x * unit, y * unit))
        pen.closePath()
    minus = pen.glyph()
    minus.recalcBounds(glyf)
    name = 'uni2212'
    font.setGlyphOrder(font.getGlyphOrder() + [name])
    glyf[name] = minus
    metrics = font['hmtx'].metrics
    metrics[name] = (metrics[plus][0], minus.xMin)
    if 'vmtx' in font:
        font['vmtx'].metrics[name] = font['vmtx'].metrics[plus]
    for table in font['cmap'].tables:
        if table.isUnicode():
            table.cmap[0x2212] = name


def narrow_spaces(font, unit):
    # intl writes a narrow no-break space (U+202F) before a time's AM or PM,
    # and a thin space (U+2009) is common between figures and units. Fusion
    # Pixel has neither, so a fallback face set them at its own width, off
    # the grid. Here each is half the space, in whole pixels (at least one).
    cmap = font.getBestCmap()
    space = cmap.get(0x20)
    if space is None:
        return
    metrics = font['hmtx'].metrics
    pixels = max(1, round(metrics[space][0] / unit / 2))
    for code, name in ((0x2009, 'uni2009'), (0x202F, 'uni202F')):
        if code in cmap:
            continue
        font.setGlyphOrder(font.getGlyphOrder() + [name])
        font['glyf'][name] = TTGlyphPen(None).glyph()
        metrics[name] = (pixels * unit, 0)
        if 'vmtx' in font:
            font['vmtx'].metrics[name] = font['vmtx'].metrics[space]
        for table in font['cmap'].tables:
            if table.isUnicode():
                table.cmap[code] = name


def fusion(source, out, family, unicodes):
    font = TTFont(source)
    cut(font, unicodes)
    rename(font, family)
    grid = 10 if '10px' in source else 12
    underline(font, font['head'].unitsPerEm // grid)
    print('joined', join_diagonals(font, font['head'].unitsPerEm // grid), 'glyphs in', os.path.basename(out))
    if grid == 10:
        plain_zero(font, font['head'].unitsPerEm // grid)
    if 0x41 in unicodes:
        minus_sign(font, font['head'].unitsPerEm // grid)
        narrow_spaces(font, font['head'].unitsPerEm // grid)
    font.save(out)
    return out


def unifont(source, out, family, grid):
    font = TTFont(source)
    cut(font, MARKS_AND_RTL)
    to_truetype(font)
    marks = keep_marks_in_place(font)
    # Unifont is 4 units a pixel; a 'grid' px face is 4 * grid units an em.
    font['head'].unitsPerEm = 4 * grid
    rename(font, family)
    underline(font, 4)
    print('joined', join_diagonals(font, 4), 'glyphs in', os.path.basename(out))
    font.save(out)
    return out, marks


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--fusion10', required=True)
    parser.add_argument('--fusion12', required=True)
    parser.add_argument('--unifont')
    parser.add_argument('--cjk')
    parser.add_argument('--out', required=True)
    args = parser.parse_args()
    os.makedirs(args.out, exist_ok=True)
    built = []
    if args.cjk:
        chars = sorted(cjk_set(args.cjk)) + list(range(0x3000, 0x3100)) + list(range(0xFF00, 0xFFF0))
        name = args.cjk.replace('_', ' ').title().replace(' ', '')
        built.append(fusion(args.fusion10, os.path.join(args.out, f'PixelArt{name}10.ttf'), f'Pixel Art {name} 10', chars))
        built.append(fusion(args.fusion12, os.path.join(args.out, f'PixelArt{name}12.ttf'), f'Pixel Art {name} 12', chars))
    else:
        built.append(fusion(args.fusion10, os.path.join(args.out, 'PixelArt10.ttf'), 'Pixel Art 10', INTERFACE))
        built.append(fusion(args.fusion12, os.path.join(args.out, 'PixelArt12.ttf'), 'Pixel Art 12', INTERFACE))
        for grid in (10, 12):
            path, marks = unifont(args.unifont, os.path.join(args.out, f'PixelArtUnifont{grid}.ttf'), f'Pixel Art Unifont {grid}', grid)
            built.append(path)
            print('kept in place:', marks, 'marks in', os.path.basename(path))
    for path in built:
        print(os.path.basename(path), os.path.getsize(path))


if __name__ == '__main__':
    main()
