// 로컬 알림. 사용자가 고른 시각(하루 1~3번)에 내 숫자가 든 문구를 보낸다.
// 앞으로 14일 치를 서로 다른 문구로 예약하고, 그 뒤로는 주 1번만 잡아 둔다.
// 앱을 열면 처음부터 다시 채운다.

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'l10n/app_localizations.dart';
import 'life_math.dart';

const int kDailyDays = 14;
const int kWeeklyCount = 8;
const int kMaxTimes = 3;

/// 새로 켜는 사람의 기본 시각(분). 08:00
const List<int> kDefaultTimes = [480];

/// 1.0.x 에서 알림을 켜 둔 사람의 시각. 08:00, 13:00, 18:00
const List<int> kLegacyTimes = [480, 780, 1080];

class PlannedNotification {
  const PlannedNotification(this.id, this.at, this.body);
  final int id;
  final DateTime at;
  final String body;
}

List<String> quotesOf(AppLocalizations l) => [
      l.quote1, l.quote2, l.quote3, l.quote4, l.quote5, //
      l.quote6, l.quote7, l.quote8, l.quote9, l.quote10,
      l.quote11, l.quote12, l.quote13, l.quote14, l.quote15,
    ];

String milestoneText(AppLocalizations l, Milestone m) {
  final n = NumberFormat.decimalPattern(l.localeName).format(m.value);
  return m.isWeeks ? l.milestoneWeeks(n) : l.milestoneDays(n);
}

/// 예약할 알림 목록을 만든다(순수 함수).
List<PlannedNotification> planNotifications(
    AppLocalizations l, DateTime birth, List<int> times, DateTime now) {
  final quotes = quotesOf(l);
  final nf = NumberFormat.decimalPattern(l.localeName);
  final pct = NumberFormat('0.0', l.localeName);
  final sorted = [...times]..sort();
  int n = 0; // 지금까지 만든 개수. 숫자 문구 둘, 명언 하나 순서로 돌린다.

  String bodyFor(DateTime at) {
    final s = LifeStats(birth, at);
    final i = n++;
    if (i % 3 == 2) return quotes[(daysBetween(DateTime(2026), now) + i ~/ 3) % quotes.length];
    switch ((i - i ~/ 3) % 5) {
      case 0:
        return l.notifYearPct(pct.format(s.yearPercent));
      case 1:
        return l.notifDaysLived(nf.format(s.daysLived));
      case 2:
        return l.notifYearLeft(nf.format(s.daysInYear - s.dayOfYear));
      case 3:
        // 100년을 넘긴 사람에게 "0일 남았다"를 보내지 않는다.
        return s.daysLeft > 0
            ? l.notifTo100(nf.format(s.daysLeft))
            : l.notifDaysLived(nf.format(s.daysLived));
      default:
        final left = daysBetween(at, DateTime(at.year, at.month + 1));
        return l.notifMonthLeft(nf.format(left));
    }
  }

  final out = <PlannedNotification>[];
  DateTime at(int day, int minute) =>
      DateTime(now.year, now.month, now.day + day, minute ~/ 60, minute % 60);

  // 기념일은 그 전날과 당일의 첫 알림을 대신한다.
  final special = <String, String>{};
  for (final m in upcomingMilestones(birth, now)) {
    final d = daysBetween(now, m.date);
    special['$d'] = l.notifMilestoneToday(milestoneText(l, m));
    if (d > 0) special.putIfAbsent('${d - 1}', () => l.notifMilestoneSoon(milestoneText(l, m)));
  }

  final last = kDailyDays + kWeeklyCount * 7;
  for (int day = 0; day <= last; day++) {
    final daily = day < kDailyDays;
    final weekly = !daily && (day - kDailyDays) % 7 == 6;
    for (int k = 0; k < sorted.length; k++) {
      final msg = k == 0 ? special['$day'] : null;
      if (!daily && !(k == 0 && (weekly || msg != null))) continue;
      final when = at(day, sorted[k]);
      if (!when.isAfter(now)) continue;
      out.add(PlannedNotification(100 + day * kMaxTimes + k, when, msg ?? bodyFor(when)));
    }
  }
  return out;
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static Future<void>? _ready;
  static Future<void> _queue = Future.value();

  /// 알림을 눌러 앱을 열었을 때 불린다.
  static VoidCallback? onOpened;

  static Future<void> initialize() => _ready ??= _initialize();

  static Future<void> _initialize() async {
    tz.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      // 시간대 이름을 못 읽어도 발송 시각은 기기 로컬 DateTime 으로 잡아서 맞는다.
      debugPrint('시간대 확인 실패: $e');
    }
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_timer'),
        // 권한은 사용자가 알림을 켤 때만 묻는다.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => onOpened?.call(),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) onOpened?.call();
  }

  /// 권한을 묻고 허용 여부를 돌려준다.
  static Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  /// 예약을 [plan] 과 같게 맞춘다. 같은 번호는 덮어쓰고, 남는 것만 지운다.
  /// 전부 지우고 다시 거는 방식은 도중에 앱이 꺼지면 알림이 사라져서 쓰지 않는다.
  static Future<void> sync(AppLocalizations l, List<PlannedNotification> plan) =>
      _queue = _queue.catchError((_) {}).then((_) => _sync(l, plan));

  static Future<void> _sync(AppLocalizations l, List<PlannedNotification> plan) async {
    await initialize();
    final keep = plan.map((p) => p.id).toSet();
    for (final p in plan) {
      await _plugin.zonedSchedule(
        p.id,
        l.appTitle,
        p.body,
        tz.TZDateTime.from(p.at, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder',
            'Daily Life Reminder',
            icon: 'ic_stat_timer',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        // 정확 알람 권한은 알람시계 앱용 제한 권한이라 쓰지 않는다.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
    for (final r in await _plugin.pendingNotificationRequests()) {
      if (!keep.contains(r.id)) await _plugin.cancel(r.id);
    }
  }

  static Future<void> cancelAll(AppLocalizations l) => sync(l, const []);
}
