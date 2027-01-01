#!/usr/bin/env python3
"""앱에 쓰는 글자만 남긴 글꼴을 만든다. 사용: python3 tool/build_fonts.py <원본 글꼴 폴더>
문구(lib/l10n/*.arb)를 바꾸면 다시 실행한다. 일본어는 시스템 글꼴로 표시한다.
원본은 모두 SIL OFL 1.1. 예약 글꼴 이름을 피하려고 내부 이름을 LT 로 바꾼다."""
import json, pathlib, sys
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

src, out = pathlib.Path(sys.argv[1]), pathlib.Path('assets/fonts')
out.mkdir(parents=True, exist_ok=True)
text = ''.join(v for l in ('ko', 'en', 'de') for k, v in json.load(open(f'lib/l10n/app_{l}.arb')).items() if k[0] != '@')
text += pathlib.Path('android/app/src/main/res/values/strings.xml').read_text()
chars = {ord(c) for c in text if ord(c) >= 32} | set(range(32, 127)) | set(range(0xA0, 0x180)) | {0x2013, 0x2014, 0x2019, 0x201C, 0x201D, 0x2026}
digits = {ord(c) for c in '0123456789,.:% -'}


def add_umlauts(f):
    """독일어 글자가 없는 한글 글꼴에 마침표 모양으로 점을 얹어 만든다."""
    from fontTools.pens.ttGlyphPen import TTGlyphPen
    from fontTools.pens.transformPen import TransformPen
    gs, cmap, glyf, hmtx = f.getGlyphSet(), f.getBestCmap(), f['glyf'], f['hmtx']
    dot = glyf[cmap[ord('.')]]
    dw, dh = dot.xMax - dot.xMin, dot.yMax - dot.yMin
    k = .8
    for ch, base in zip('äöüÄÖÜ„', 'aouAOU,'):
        if ord(ch) in cmap:
            continue
        pen, b = TTGlyphPen(gs), glyf[cmap[ord(base)]]
        adv, lsb = hmtx[cmap[ord(base)]]
        gs[cmap[ord(base)]].draw(pen)
        if ch == '„':
            gs[cmap[ord(base)]].draw(TransformPen(pen, (1, 0, 0, 1, adv, 0)))
            adv *= 2
        else:
            mid, gap, y = (b.xMin + b.xMax) / 2, dw * .18, b.yMax + dh * .22
            for x in (mid - gap - dw * k, mid + gap):
                gs[cmap[ord('.')]].draw(TransformPen(pen, (k, 0, 0, k, round(x - dot.xMin * k), round(y - dot.yMin * k))))
        name = f'uni{ord(ch):04X}'
        g = pen.glyph()
        f.setGlyphOrder(f.getGlyphOrder() + [name])
        glyf[name] = g
        g.recalcBounds(glyf)
        hmtx[name] = (adv, g.xMin)
        if 'vmtx' in f:
            f['vmtx'][name] = f['vmtx'][cmap[ord(base)]]
        for t in f['cmap'].tables:
            if t.isUnicode():
                t.cmap[ord(ch)] = name


for name, family, cs in (
    ('pret-Regular', 'LTSans-Regular', chars), ('pret-SemiBold', 'LTSans-SemiBold', chars), ('pret-ExtraBold', 'LTSans-ExtraBold', chars),
    ('bhs', 'LTPoster', chars), ('dohyeon', 'LTBoard', chars), ('gowun', 'LTSerif', chars), ('hahmlet', 'LTDay', chars),
    ('anton', 'LTNumber', digits), ('barlow', 'LTFlap', digits)):
    f = TTFont(src / f'{name}.ttf')
    if 'fvar' in f:
        f = instantiateVariableFont(f, {'wght': 700})
    if name in ('bhs', 'dohyeon'):
        add_umlauts(f)
    o = subset.Options(); o.layout_features = ['kern', 'mark', 'ccmp', 'tnum', 'liga']; o.hinting = False; o.name_IDs = [0, 13, 14]
    s = subset.Subsetter(o); s.populate(unicodes=cs); s.subset(f)
    for i in (1, 4, 6):
        f['name'].setName(family, i, 3, 1, 0x409)
    f['name'].setName('Regular', 2, 3, 1, 0x409)
    f.save(out / f'{family}.ttf')
    print(family, (out / f'{family}.ttf').stat().st_size // 1024, 'KB')
