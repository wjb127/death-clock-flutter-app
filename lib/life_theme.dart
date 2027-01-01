// 화면 테마 6종. 색과 글꼴만 정의하고, 첫 화면의 모양은 life_hero.dart 가 그린다.

import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';

enum LifeThemeId { dots, red, day, board, rings, paper }

class LifeTheme {
  const LifeTheme({
    required this.id,
    required this.bg,
    required this.fg,
    required this.sub,
    required this.accent,
    required this.onAccent,
    required this.line,
    required this.dotPast,
    required this.dotFuture,
    required this.headFont,
    required this.dark,
  });

  final LifeThemeId id;
  final Color bg, fg, sub, accent, onAccent, line, dotPast, dotFuture;
  final String headFont;
  final bool dark;

  static const List<LifeTheme> all = [
    // 기본. 지금까지 쓰던 검정·빨강을 그대로 잇는다.
    LifeTheme(
      id: LifeThemeId.dots,
      bg: Color(0xFF0E0A0A), fg: Color(0xFFFFFFFF), sub: Color(0xFFB9AEAD),
      accent: Color(0xFFF0382B), onAccent: Color(0xFFFFFFFF), line: Color(0xFF3A2E2D),
      dotPast: Color(0xFFA32A22), dotFuture: Color(0xFF443A39),
      headFont: 'LTSans', dark: true,
    ),
    LifeTheme(
      id: LifeThemeId.red,
      bg: Color(0xFFE3271B), fg: Color(0xFF120504), sub: Color(0xFF360A06),
      accent: Color(0xFF120504), onAccent: Color(0xFFFFFFFF), line: Color(0xFFA81A10),
      dotPast: Color(0xFF120504), dotFuture: Color(0xFFB3170D),
      headFont: 'LTPoster', dark: false,
    ),
    LifeTheme(
      id: LifeThemeId.day,
      bg: Color(0xFF22372F), fg: Color(0xFFF1F4EE), sub: Color(0xFFB9C8BE),
      accent: Color(0xFFF3C26B), onAccent: Color(0xFF22261C), line: Color(0xFF45594F),
      dotPast: Color(0xFFF3C26B), dotFuture: Color(0xFF45594F),
      headFont: 'LTDay', dark: true,
    ),
    LifeTheme(
      id: LifeThemeId.board,
      bg: Color(0xFF2A2E2C), fg: Color(0xFFF2EEE2), sub: Color(0xFFC3C1B5),
      accent: Color(0xFFE3B341), onAccent: Color(0xFF1B1A12), line: Color(0xFF4B504C),
      dotPast: Color(0xFFE3B341), dotFuture: Color(0xFF4B504C),
      headFont: 'LTBoard', dark: true,
    ),
    LifeTheme(
      id: LifeThemeId.rings,
      bg: Color(0xFFD5DED0), fg: Color(0xFF20301F), sub: Color(0xFF465644),
      accent: Color(0xFF20301F), onAccent: Color(0xFFEEF3EA), line: Color(0xFFAFBCA9),
      dotPast: Color(0xFF845330), dotFuture: Color(0xFFAFBCA9),
      headFont: 'LTSerif', dark: false,
    ),
    LifeTheme(
      id: LifeThemeId.paper,
      bg: Color(0xFFFFFFFF), fg: Color(0xFF161616), sub: Color(0xFF555555),
      accent: Color(0xFFC62828), onAccent: Color(0xFFFFFFFF), line: Color(0xFFDADADA),
      dotPast: Color(0xFF161616), dotFuture: Color(0xFFDCDCDC),
      headFont: 'LTSans', dark: false,
    ),
  ];

  /// 저장된 값이 없거나 모르는 값이면 기본 테마를 쓴다.
  /// ß 처럼 제목 글꼴에 없는 글자에 쓴다. 일본어는 그다음 시스템 글꼴로 넘어간다.
  static List<String> fallback = const ['LTSans'];

  static LifeTheme byName(String? name) =>
      all.firstWhere((t) => t.id.name == name, orElse: () => all.first);

  String label(AppLocalizations l) => switch (id) {
        LifeThemeId.dots => l.themeDots,
        LifeThemeId.red => l.themeRed,
        LifeThemeId.day => l.themeDay,
        LifeThemeId.board => l.themeBoard,
        LifeThemeId.rings => l.themeRings,
        LifeThemeId.paper => l.themePaper,
      };

  TextStyle head(double size, {Color? color, double height = 1.15}) => TextStyle(
        fontFamily: headFont,
        fontFamilyFallback: fallback,
        fontSize: size,
        height: height,
        letterSpacing: headFont == 'LTSans' ? -size * .03 : -size * .01,
        fontWeight: headFont == 'LTSans' ? FontWeight.w800 : FontWeight.w400,
        color: color ?? fg,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle body(double size, {Color? color, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: 'LTSans',
        fontFamilyFallback: fallback,
        fontSize: size,
        height: 1.45,
        fontWeight: weight,
        color: color ?? fg,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  ThemeData material() => ThemeData(
        useMaterial3: true,
        fontFamily: 'LTSans',
        fontFamilyFallback: fallback,
        scaffoldBackgroundColor: bg,
        colorScheme: (dark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
          primary: accent, onPrimary: onAccent, secondary: accent, onSecondary: onAccent,
          primaryContainer: accent, onPrimaryContainer: onAccent,
          secondaryContainer: accent, onSecondaryContainer: onAccent,
          tertiaryContainer: accent, onTertiaryContainer: onAccent,
          surface: bg, onSurface: fg, onSurfaceVariant: sub, outline: line,
          surfaceContainerHigh: bg, surfaceContainerHighest: line,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: fg,
          contentTextStyle: TextStyle(fontFamily: 'LTSans', fontSize: 15, color: bg),
          behavior: SnackBarBehavior.floating,
        ),
      );
}
