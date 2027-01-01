// 테마별 첫 화면. 같은 위젯을 홈, 테마 미리보기, 공유 이미지에서 함께 쓴다.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import 'l10n/app_localizations.dart';
import 'life_math.dart';
import 'life_theme.dart';

String _two(int n) => n.toString().padLeft(2, '0');

/// 년·일·시간·분·초
String countdownText(AppLocalizations l, LifeStats s) => s.isOver
    ? l.over100
    : '${s.years}${l.years} ${s.days}${l.days} ${s.hours}${l.hours} ${s.minutes}${l.minutes} ${s.seconds}${l.seconds}';

String clockText(int seconds) =>
    '${_two(seconds ~/ 3600)}:${_two(seconds % 3600 ~/ 60)}:${_two(seconds % 60)}';

/// 한 줄에 맞게 줄어드는 글자
class FitLine extends StatelessWidget {
  const FitLine(this.text, this.style, {super.key, this.align = Alignment.centerLeft});
  final String text;
  final TextStyle style;
  final Alignment align;
  @override
  Widget build(BuildContext context) => FittedBox(
      fit: BoxFit.scaleDown, alignment: align, child: Text(text, style: style, maxLines: 1));
}

/// 한글이 단어 중간에서 줄바꿈되지 않게 하는 글자
class WordText extends StatelessWidget {
  const WordText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;
  static final _gap = RegExp(r'(?<=[가-힣])(?=[가-힣.,?!])');
  @override
  Widget build(BuildContext context) =>
      Text(text.replaceAll(_gap, '\u2060'), style: style, semanticsLabel: text);
}

/// 시작 화면의 그림. 아직 첫 주에 있는 인생 한 장
class EmptyLife extends StatelessWidget {
  const EmptyLife(this.t, {super.key});
  final LifeTheme t;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _DotsPainter(t, 52, 100, 5200, 0, true));
}

class LifeHero extends StatelessWidget {
  const LifeHero(
      {super.key, required this.theme, required this.stats, this.interactive = false, this.onAge});
  final LifeTheme theme;
  final LifeStats stats;

  /// 하루 테마에서 막대로 고른 나이. 손을 떼면 null 이 온다.
  final ValueChanged<double?>? onAge;

  /// 탭, 막대, 단위 바꾸기를 켠다. 미리보기와 공유 이미지에서는 끈다.
  final bool interactive;

  @override
  Widget build(BuildContext context) => switch (theme.id) {
        LifeThemeId.dots || LifeThemeId.paper => _DotsHero(theme, stats, interactive),
        LifeThemeId.red => _RedHero(theme, stats, interactive),
        LifeThemeId.day => _DayHero(theme, stats, interactive, onAge),
        LifeThemeId.board => _BoardHero(theme, stats),
        LifeThemeId.rings => _RingsHero(theme, stats),
      };
}

/// 첫 화면 위 머리글의 (배경, 글자) 색
(Color, Color) heroHeaderColors(LifeTheme t, double age) => t.id == LifeThemeId.day
    ? (_DayPainter.topFor(age), _DayPainter.inkFor(age))
    : (t.bg, t.fg);

// ───────── 점 (기본, 흰 종이) ─────────

class _DotsHero extends StatefulWidget {
  const _DotsHero(this.t, this.s, this.interactive);
  final LifeTheme t;
  final LifeStats s;
  final bool interactive;
  @override
  State<_DotsHero> createState() => _DotsHeroState();
}

class _DotsHeroState extends State<_DotsHero> {
  int mode = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!, t = widget.t, s = widget.s;
    final nf = NumberFormat.decimalPattern(l.localeName);
    final today = s.secondsLeftToday;
    final (big, sub, from, to, cols, rows, total, done) = switch (mode) {
      0 => (
          s.isOver ? l.over100 : l.weeksLeftBig(nf.format(s.weeksLeft)),
          l.weeksLivedSub(nf.format(s.weeksLived)),
          l.age0, l.age100, 52, 100, 5200, (s.progress * 5200).floor()
        ),
      1 => (
          l.yearDaysBig('${s.daysInYear - s.dayOfYear}'), l.dotIsDay, l.jan1, l.dec31,
          15, (s.daysInYear / 15).ceil(), s.daysInYear, s.dayOfYear
        ),
      _ => (
          l.todayBig('${today ~/ 3600}', '${today % 3600 ~/ 60}'), l.dotIsTenMin, '0:00', '24:00',
          9, 16, 144, (s.now.hour * 60 + s.now.minute) ~/ 10
        ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FitLine(big, t.head(38)),
        const SizedBox(height: 2),
        FitLine(sub, t.body(15, color: t.sub)),
        const SizedBox(height: 14),
        Expanded(
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _DotsPainter(t, cols, rows, total, done, mode == 0),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(from, style: t.body(13, color: t.sub)),
          Text(to, style: t.body(13, color: t.sub)),
        ]),
        const SizedBox(height: 8),
        FitLine(countdownText(l, s), t.body(17, weight: FontWeight.w600)),
        const SizedBox(height: 10),
        if (widget.interactive)
          Row(children: [
            for (final (i, name) in [l.tabLife, l.tabYear, l.tabToday].indexed)
              Expanded(
                child: Semantics(
                  selected: mode == i,
                  button: true,
                  child: InkWell(
                    onTap: () => setState(() => mode = i),
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          border: Border(
                              top: BorderSide(
                                  color: mode == i ? t.accent : t.line, width: mode == i ? 3 : 1))),
                      child: Text(name,
                          style: t.body(16,
                              weight: FontWeight.w600, color: mode == i ? t.fg : t.sub)),
                    ),
                  ),
                ),
              ),
          ]),
      ]),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.t, this.cols, this.rows, this.total, this.done, this.small);
  final LifeTheme t;
  final int cols, rows, total, done;
  final bool small;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / cols, h = size.height / rows;
    final r = math.min(w, h) * (small ? .40 : .36);
    Offset at(int i) => Offset((i % cols + .5) * w, (i ~/ cols + .5) * h);
    final past = Paint()..color = t.dotPast, future = Paint()..color = t.dotFuture;
    for (int i = 0; i < total; i++) {
      if (i != done) canvas.drawCircle(at(i), r, i < done ? past : future);
    }
    if (done < total) {
      // 지금 위치. 둘레를 비워서 점 사이에서도 눈에 띄게 한다.
      final c = at(done), R = small ? math.max(r * 2.6, 5.0) : r * 1.25;
      canvas.drawCircle(c, R + (small ? 2.5 : 2), Paint()..color = t.bg);
      canvas.drawCircle(c, R, Paint()..color = t.accent);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter o) => o.done != done || o.total != total || o.t != t;
}

// ───────── 빨강 한 장 ─────────

class _RedHero extends StatefulWidget {
  const _RedHero(this.t, this.s, this.interactive);
  final LifeTheme t;
  final LifeStats s;
  final bool interactive;
  @override
  State<_RedHero> createState() => _RedHeroState();
}

class _RedHeroState extends State<_RedHero> {
  int unit = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!, t = widget.t, s = widget.s;
    final v = switch (unit) { 0 => s.daysLeft, 1 => s.leftSeconds ~/ 3600, _ => s.leftSeconds ~/ 60 };
    final name = switch (unit) { 0 => l.unitDaysLeft, 1 => l.unitHoursLeft, _ => l.unitMinutesLeft };
    // 천 단위로 끊어 두 줄 또는 세 줄로 쌓는다.
    final lines = NumberFormat('#,###', 'en').format(v).split(',');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: Semantics(
          button: widget.interactive,
          label: '$v $name',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.interactive ? () => setState(() => unit = (unit + 1) % 3) : null,
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                child: Column(children: [
                  for (final x in lines) Expanded(child: _Stretch(x, color: t.fg)),
                ]),
              ),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: FitLine(name, t.head(34))),
          const SizedBox(width: 12),
          Text('${NumberFormat('0.0', l.localeName).format(s.progress * 100)}%', style: t.head(34)),
        ]),
      ),
      SizedBox(
        height: 24,
        child: ColoredBox(
          color: t.dotFuture,
          child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: s.progress,
              child: ColoredBox(color: t.fg)),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: FitLine(countdownText(l, s), t.body(17, weight: FontWeight.w600)),
      ),
    ]);
  }
}

/// 숫자를 칸에 꽉 채운다. 글자 모양이 무너지지 않게 가로는 0.7~1.3배까지만 늘린다.
class _Stretch extends StatelessWidget {
  const _Stretch(this.text, {required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.infinite, painter: _StretchPainter(text, color));
}

class _StretchPainter extends CustomPainter {
  _StretchPainter(this.text, this.color);
  final String text;
  final Color color;
  // Anton 숫자의 실제 높이(글자 크기 대비)
  static const cap = .870;

  @override
  void paint(Canvas canvas, Size size) {
    double fs = size.height * .93 / cap;
    TextPainter make(double f) => TextPainter(
        text: TextSpan(
            text: text,
            style: TextStyle(fontFamily: 'LTNumber', fontSize: f, height: 1, color: color)),
        textDirection: TextDirection.ltr)
      ..layout();
    var tp = make(fs);
    var sx = size.width / tp.width;
    if (sx < .7) {
      fs *= sx / .7;
      tp = make(fs);
      sx = size.width / tp.width;
    }
    sx = math.min(sx, 1.3);
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final top = (size.height - fs * cap) / 2;
    canvas.save();
    canvas.translate(0, top + fs * cap - base);
    canvas.scale(sx, 1);
    tp.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StretchPainter o) => o.text != text || o.color != color;
}

// ───────── 인생을 하루로 ─────────

class _DayHero extends StatefulWidget {
  const _DayHero(this.t, this.s, this.interactive, this.onAge);
  final LifeTheme t;
  final LifeStats s;
  final bool interactive;
  final ValueChanged<double?>? onAge;
  @override
  State<_DayHero> createState() => _DayHeroState();
}

class _DayHeroState extends State<_DayHero> {
  double? picked; // 막대로 고른 나이. 손을 떼면 지금 나이로 돌아온다.

  void _pick(double? v) {
    setState(() => picked = v);
    widget.onAge?.call(v);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!, t = widget.t, s = widget.s;
    final age = picked ?? s.age;
    final minutes = math.min(1439, (age / 100 * 1440).round());
    final h = minutes ~/ 60;
    final a = '${age.floor()}';
    final part = h < 5
        ? l.dayDawn(a)
        : h < 12
            ? l.dayMorning(a)
            : h < 18
                ? l.dayAfternoon(a)
                : l.dayEvening(a);
    final onSky = _DayPainter.inkFor(age);
    return Column(children: [
      Expanded(
        child: Stack(fit: StackFit.expand, children: [
          CustomPaint(painter: _DayPainter(age, t.bg)),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.dayAsk, style: t.head(20, color: onSky, height: 1.45)),
                Text(part, style: t.head(20, color: onSky, height: 1.45)),
                Text('$h:${_two(minutes % 60)}', style: t.head(76, color: onSky, height: 1.2)),
              ]),
            ),
          ),
        ]),
      ),
      ColoredBox(
        color: t.bg,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.timeLeftLabel, style: t.body(14, color: t.sub)),
            FitLine(countdownText(l, s), t.body(24, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 4,
                activeTrackColor: t.accent,
                inactiveTrackColor: t.line,
                thumbColor: t.accent,
                overlayShape: SliderComponentShape.noOverlay,
                disabledActiveTrackColor: t.accent,
                disabledInactiveTrackColor: t.line,
                disabledThumbColor: t.accent,
              ),
              child: SizedBox(
                height: 44,
                child: Slider(
                  value: age.clamp(0, 100),
                  max: 100,
                  semanticFormatterCallback: (v) => '${v.floor()}',
                  onChanged: widget.interactive ? _pick : null,
                  onChangeEnd: widget.interactive ? (_) => _pick(null) : null,
                ),
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(l.bornLabel, style: t.body(13, color: t.sub)),
              Text(l.age100, style: t.body(13, color: t.sub)),
            ]),
          ]),
        ),
      ),
    ]);
  }
}

class _DayPainter extends CustomPainter {
  _DayPainter(this.age, this.ground);
  final double age;
  final Color ground;

  static const _sky = <(double, int, int)>[
    (0, 0xFF0F1B30, 0xFF2A3A55), (5, 0xFF2B3D5C, 0xFFC98A68), (7, 0xFF7FB0CB, 0xFFF7CF9B),
    (10, 0xFF7DBBDC, 0xFFE3F0EE), (15, 0xFF78B7D8, 0xFFE6EFE6), (18, 0xFF6C8FAE, 0xFFF4B070),
    (20, 0xFF2D3F60, 0xFFC1745C), (24, 0xFF0F1B30, 0xFF2A3A55),
  ];

  /// 머리글 배경에 이어 붙일 하늘 맨 위 색
  static Color topFor(double age) {
    final t = age / 100 * 24;
    int j = 0;
    while (j < _sky.length - 2 && _sky[j + 1].$1 <= t) {
      j++;
    }
    final a = _sky[j], b = _sky[j + 1];
    return Color.lerp(Color(a.$2), Color(b.$2), ((t - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0))!;
  }

  static Color inkFor(double age) {
    final t = age / 100 * 24;
    return t < 6.3 || t > 17.6 ? Colors.white : const Color(0xFF14232E);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = age / 100 * 24;
    int j = 0;
    while (j < _sky.length - 2 && _sky[j + 1].$1 <= t) {
      j++;
    }
    final a = _sky[j], b = _sky[j + 1];
    final f = ((t - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0);
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [
            Color.lerp(Color(a.$2), Color(b.$2), f)!,
            Color.lerp(Color(a.$3), Color(b.$3), f)!,
          ]).createShader(rect));
    // 해가 지나는 길. 위쪽 글자(약 150)와 겹치지 않게 높이를 잡는다.
    final w = size.width, h = size.height;
    final cx = w / 2, cy = h * 1.0, rx = w * .41, ry = math.max(40.0, h - 185);
    final path = Path()..addArc(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2), math.pi, math.pi);
    final dash = Paint()
      ..color = const Color(0x99FFFFFF)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 2), dash);
      }
    }
    final day = t >= 5 && t <= 19.5;
    final k = day ? (t - 5) / 14.5 : ((t + 4.5) % 24) / 9.5;
    canvas.drawCircle(Offset(cx - rx * math.cos(math.pi * k), cy - ry * math.sin(math.pi * k)),
        day ? 25 : 17, Paint()..color = day ? const Color(0xFFFFF3CF) : const Color(0xFFE7EBF2));
    canvas.drawPath(
        Path()
          ..moveTo(0, h - 46)
          ..quadraticBezierTo(w * .3, h - 82, w * .58, h - 36)
          ..quadraticBezierTo(w * .8, h - 58, w, h - 42)
          ..lineTo(w, h)
          ..lineTo(0, h),
        Paint()..color = const Color(0xFF3D5A4B));
    canvas.drawPath(
        Path()
          ..moveTo(0, h - 10)
          ..quadraticBezierTo(w * .5, h - 40, w, h - 14)
          ..lineTo(w, h + 1)
          ..lineTo(0, h + 1),
        Paint()..color = ground);
  }

  @override
  bool shouldRepaint(_DayPainter o) => (o.age - age).abs() > .001;
}

// ───────── 출발 전광판 ─────────

class _BoardHero extends StatelessWidget {
  const _BoardHero(this.t, this.s);
  final LifeTheme t;
  final LifeStats s;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final b = s.birth, today = s.secondsLeftToday;
    Widget unit(String u) => Padding(
        padding: const EdgeInsets.only(left: 2, right: 8, bottom: 5),
        child: Text(u.trim(), style: t.body(16, color: t.accent, weight: FontWeight.w600)));
    Widget row(List<(String, String)> parts, double size) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            for (final (v, u) in parts) ...[
              for (final c in v.split('')) FlapDigit(c, size),
              unit(u),
            ]
          ]),
        );
    Widget board(Widget left, Widget? right, List<Widget> rows) => Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 16),
          decoration: BoxDecoration(
              color: const Color(0xFF171A19), borderRadius: BorderRadius.circular(6)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: left),
              if (right != null) Flexible(flex: 2, child: Align(alignment: Alignment.centerRight, child: right)),
            ]),
            for (final r in rows) Padding(padding: const EdgeInsets.only(top: 10), child: r),
          ]),
        );
    final cap = t.body(14, color: t.sub);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: SizedBox(
          width: 340,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            board(
              FitLine(l.until100, cap),
              FitLine(l.departed('${b.year}.${_two(b.month)}.${_two(b.day)}'), cap,
                  align: Alignment.centerRight),
              [
                row([(_two(s.years), l.years)], 112),
                row([(s.days.toString().padLeft(3, '0'), l.days)], 112),
                row([(_two(s.hours), l.hours), (_two(s.minutes), l.minutes), (_two(s.seconds), l.seconds)], 52),
              ],
            ),
            const SizedBox(height: 12),
            board(Text(l.untilMidnight, style: cap), null, [
              row([(_two(today ~/ 3600), l.hours), (_two(today % 3600 ~/ 60), l.minutes), (_two(today % 60), l.seconds)], 52),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              for (final (i, (name, v)) in [(l.yearProgress, s.yearPercent), (l.lifeProgress, s.progress * 100)].indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: board(FitLine(name, cap), null, [row([(_two(v.floor()), '%')], 52)])),
              ]
            ]),
          ]),
        ),
      ),
    );
  }
}

/// 값이 바뀌면 위아래로 접혔다 펴지는 숫자판
class FlapDigit extends StatelessWidget {
  const FlapDigit(this.char, this.size, {super.key});
  final String char;
  final double size;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: SizedBox(
        width: size * .7,
        height: size,
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: still ? 0 : 260),
          switchInCurve: const Interval(.5, 1),
          switchOutCurve: const Interval(.5, 1),
          transitionBuilder: (c, a) => AnimatedBuilder(
              animation: a,
              child: c,
              builder: (_, c) => Transform.scale(scaleY: a.value, child: c)),
          child: DecoratedBox(
            key: ValueKey(char),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF383C39), Color(0xFF383C39), Color(0xFF0C0E0D), Color(0xFF0C0E0D), Color(0xFF303431), Color(0xFF303431)],
                stops: [0, .49, .49, .51, .51, 1],
              ),
            ),
            child: Center(
              child: Text(char,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontFamily: 'LTFlap', fontSize: size * .86, height: 1, color: const Color(0xFFF2EEE2))),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────── 나이테 ─────────

class _RingsHero extends StatelessWidget {
  const _RingsHero(this.t, this.s);
  final LifeTheme t;
  final LifeStats s;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: ClipRect(
          child: RepaintBoundary(
            child: CustomPaint(size: Size.infinite, painter: _RingsPainter(t, (s.age * 50).floor() / 50)),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(s.isOver ? l.over100 : l.ringsBig('${(100 - s.age).floor()}'), style: t.head(31, height: 1.3)),
          ),
          const SizedBox(height: 6),
          FitLine(countdownText(l, s), t.body(17, weight: FontWeight.w600)),
        ]),
      ),
    ]);
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.t, this.age);
  final LifeTheme t;
  final double age;

  @override
  void paint(Canvas canvas, Size size) {
    // 바깥 고리는 화면 좌우로 잘리게 크게 그린다.
    final mx = math.min(size.width * .70, size.height * .49);
    final o = Offset(size.width / 2, size.height / 2);
    Path ring(double i) {
      final r = mx * i / 100, p = Path();
      for (int k = 0; k <= 120; k++) {
        final a = k / 120 * math.pi * 2;
        final rr = r * (1 + .018 * math.sin(3 * a + 1) + .012 * math.sin(5 * a + r * .02) + .006 * math.sin(11 * a + r * .06));
        final x = o.dx + rr * math.cos(a), y = o.dy + rr * math.sin(a);
        k == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      return p..close();
    }

    final line = Paint()..style = PaintingStyle.stroke;
    for (double i = 100; i > age; i -= 2) {
      canvas.drawPath(ring(i), line..color = const Color(0x5C20301F)..strokeWidth = 1);
    }
    final now = math.max(age, .6);
    canvas.drawPath(ring(now), Paint()..color = const Color(0xFF8A5A34));
    for (int i = age.floor(); i > 0; i--) {
      final p = ring(i.toDouble());
      canvas.drawPath(p, Paint()..color = Color(i.isOdd ? 0xFF9C6A3F : 0xFF845330));
      canvas.drawPath(p, line..color = const Color(0xFF4C2D17)..strokeWidth = .7 + (i * 7 % 5) / 4);
    }
    canvas.drawPath(ring(now), line..color = const Color(0xFF33200F)..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.age != age || old.t != t;
}
