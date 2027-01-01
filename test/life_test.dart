import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:death_clock_app/app_state.dart';
import 'package:death_clock_app/l10n/app_localizations.dart';
import 'package:death_clock_app/life_hero.dart';
import 'package:death_clock_app/life_math.dart';
import 'package:death_clock_app/life_theme.dart';
import 'package:death_clock_app/notification_service.dart';

const locales = ['ko', 'en', 'ja', 'de'];

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    // 시험용 네모 글꼴 대신 실제 글꼴로 너비를 잰다(일본어만 시험용 글꼴).
    for (final f in ['LTSans-Regular', 'LTPoster', 'LTBoard', 'LTSerif', 'LTDay', 'LTNumber', 'LTFlap']) {
      final bytes = await File('assets/fonts/$f.ttf').readAsBytes();
      await (FontLoader(f.split('-').first)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  group('계산', () {
    test('년·일·시·분·초를 더하면 전체 남은 초와 같다', () {
      for (final b in [DateTime(1995, 3, 15), DateTime(2026, 12, 31), DateTime(1930, 2, 28)]) {
        final s = LifeStats(b, DateTime(2027, 1, 1, 15, 4, 5));
        final days = s.years * 1461 ~/ 4 + s.days;
        expect(days * 86400 + s.hours * 3600 + s.minutes * 60 + s.seconds, s.leftSeconds);
        expect(s.days, inInclusiveRange(0, 365));
        expect(s.hours * 3600 + s.minutes * 60 + s.seconds, s.secondsLeftToday);
      }
    });
    test('남은 날과 산 날의 합은 항상 36525일이고 자정에 바뀐다', () {
      final a = LifeStats(DateTime(1995, 3, 15), DateTime(2027, 1, 1, 23, 59, 59));
      final b = LifeStats(DateTime(1995, 3, 15), DateTime(2027, 1, 2));
      expect(a.daysLived + a.daysLeft, kTotalDays);
      expect(a.daysLeft - b.daysLeft, 1);
    });
    test('100년을 넘으면 0 에서 멈춘다', () {
      final s = LifeStats(DateTime(1900), DateTime(2027));
      expect([s.leftSeconds, s.daysLeft, s.weeksLeft, s.progress], [0, 0, 0, 1.0]);
    });
  });

  group('기념일', () {
    test('당일을 포함하고 가까운 순서다', () {
      final birth = DateTime(2000, 1, 1);
      final day = DateTime(2000, 1, 1 + 10000);
      final m = upcomingMilestones(birth, day);
      expect([m.first.value, m.first.date], [10000, day]);
      for (int i = 1; i < m.length; i++) {
        expect(m[i].date.isBefore(m[i - 1].date), false);
      }
    });
    test('오늘 태어났어도 첫 기념일이 나온다', () {
      final n = DateTime(2027, 1, 1);
      expect(upcomingMilestones(n, n).first.value, 1000);
    });
  });

  group('알림 계획', () {
    final now = DateTime(2027, 1, 1, 7);
    for (final code in locales) {
      test('$code: 2주 동안 같은 문구가 없다(하루 1번, 3번)', () async {
        final l = await AppLocalizations.delegate.load(Locale(code));
        for (final times in [kDefaultTimes, kLegacyTimes]) {
          final p = planNotifications(l, DateTime(1995, 3, 15), times, now);
          final two = p.where((x) => daysBetween(now, x.at) < kDailyDays).toList();
          expect(two.length, times.length * kDailyDays);
          expect(two.map((x) => x.body).toSet().length, two.length);
          expect(p.map((x) => x.id).toSet().length, p.length, reason: '번호 중복');
          expect(p.length, lessThanOrEqualTo(60), reason: 'iOS 예약 한도 64');
          expect(p.every((x) => x.at.isAfter(now)), true);
        }
      });
    }
    test('고른 시각 그대로 예약하고 지난 시각은 건너뛴다', () async {
      final l = await AppLocalizations.delegate.load(const Locale('ko'));
      final p = planNotifications(l, DateTime(1995, 3, 15), [480, 1290], DateTime(2027, 1, 1, 8));
      expect(p.first.at, DateTime(2027, 1, 1, 21, 30));
      expect(p[1].at, DateTime(2027, 1, 2, 8));
    });
    test('기념일 전날과 당일에 알린다', () async {
      final l = await AppLocalizations.delegate.load(const Locale('ko'));
      final birth = DateTime(2027, 1, 5 - 10000);
      final p = planNotifications(l, birth, [480], now);
      expect(p.firstWhere((x) => x.at.day == 4).body, '내일의 기념일: 태어난 지 10,000일');
      expect(p.firstWhere((x) => x.at.day == 5).body, '오늘의 기념일: 태어난 지 10,000일');
    });
    test('100년을 넘긴 사람에게 0일 남았다고 하지 않는다', () async {
      final l = await AppLocalizations.delegate.load(const Locale('ko'));
      final p = planNotifications(l, DateTime(1920), kLegacyTimes, now);
      expect(p.any((x) => x.body.contains('100세까지')), false);
    });
  });

  // 예전에 08:00 UTC(한국 17시)에 울리던 결함이 다시 생기지 않게 한다.
  test('tz.local 이 UTC 여도 기기 시계 기준 시각이 유지된다', () {
    tzdata.initializeTimeZones();
    final at = DateTime(2027, 1, 2, 8);
    final z = tz.TZDateTime.from(at, tz.local);
    expect(DateTime.fromMillisecondsSinceEpoch(z.millisecondsSinceEpoch), at);
  });

  group('저장된 설정', () {
    Future<AppState> load(Map<String, Object> v) async {
      SharedPreferences.setMockInitialValues(v);
      return AppState(await SharedPreferences.getInstance());
    }

    test('1.0.9 사용자는 생일과 하루 3번 알림이 그대로다', () async {
      final s = await load({'birth_date': '1995-03-15T00:00:00.000', 'notifications_enabled': true, 'launch_count': 7});
      expect(s.birth, DateTime(1995, 3, 15));
      expect([s.notifOn, s.notifTimes, s.launchCount], [true, kLegacyTimes, 8]);
      expect(s.theme.id, LifeThemeId.dots);
    });
    test('새 사용자는 알림이 꺼져 있고 시각은 08:00 하나다', () async {
      final s = await load({});
      expect([s.birth, s.notifOn, s.notifTimes], [null, false, kDefaultTimes]);
    });
    test('모르는 테마 이름이면 기본 테마', () => expect(LifeTheme.byName('없음').id, LifeThemeId.dots));
  });

  // 모든 테마 × 언어 × 화면 크기에서 넘침(overflow) 오류가 없어야 한다.
  for (final t in LifeTheme.all) {
    testWidgets('화면 넘침 없음: ${t.id.name}', (tester) async {
      for (final code in locales) {
        for (final size in [const Size(320, 480), const Size(360, 600), const Size(412, 760), const Size(800, 900)]) {
          for (final birth in [DateTime(1995, 3, 15), DateTime(2026, 12, 30), DateTime(1920)]) {
            await tester.binding.setSurfaceSize(size);
            await tester.pumpWidget(MaterialApp(
              locale: Locale(code),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: t.material(),
              home: Scaffold(
                  body: MediaQuery(
                      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
                      child: LifeHero(theme: t, stats: LifeStats(birth, DateTime(2027, 1, 1, 15)), interactive: true))),
            ));
            await tester.pump(const Duration(milliseconds: 300));
            expect(tester.takeException(), null, reason: '$code $size $birth');
          }
        }
      }
      await tester.binding.setSurfaceSize(null);
    });
  }
}
