// 기기에 저장하는 설정. 저장 이름은 1.0.x 와 같아서 업데이트해도 그대로 이어진다.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_service.dart';
import 'l10n/app_localizations.dart';
import 'life_theme.dart';
import 'notification_service.dart';

class AppState extends ChangeNotifier {
  AppState(this.prefs) {
    birth = DateTime.tryParse(prefs.getString('birth_date') ?? '');
    theme = LifeTheme.byName(prefs.getString('theme_id'));
    notifOn = prefs.getBool('notifications_enabled') ?? false;
    final saved = prefs.getStringList('notif_times');
    notifTimes = saved != null
        ? [for (final x in saved) int.tryParse(x) ?? kDefaultTimes.first]
        : [...(notifOn ? kLegacyTimes : kDefaultTimes)];
    analyticsOn = prefs.getBool('analytics_enabled') ?? true;
    bannerDismissed = prefs.getBool('notif_banner_dismissed') ?? false;
    launchCount = (prefs.getInt('launch_count') ?? 0) + 1;
    prefs.setInt('launch_count', launchCount);
  }

  final SharedPreferences prefs;
  DateTime? birth;
  late LifeTheme theme;
  late bool notifOn;
  late List<int> notifTimes;
  late bool analyticsOn;
  late bool bannerDismissed;
  late int launchCount;

  Future<void> setBirth(DateTime d) async {
    AnalyticsService.log('birthday_set', {'is_change': birth == null ? 0 : 1});
    birth = d;
    notifyListeners();
    await prefs.setString('birth_date', d.toIso8601String());
    await HomeWidget.refresh();
  }

  Future<void> setTheme(LifeTheme t) async {
    if (t.id == theme.id) return;
    theme = t;
    notifyListeners();
    AnalyticsService.log('theme_changed', {'theme': t.id.name});
    await prefs.setString('theme_id', t.id.name);
    await HomeWidget.refresh();
  }

  /// 켜려는데 권한이 없으면 false. 이때 설정은 꺼진 채로 둔다.
  Future<bool> setNotif(AppLocalizations l, bool on, String source) async {
    if (on && !await NotificationService.requestPermission()) {
      AnalyticsService.log('notif_denied', {'source': source});
      return false;
    }
    notifOn = on;
    notifyListeners();
    await prefs.setBool('notifications_enabled', on);
    await prefs.setStringList('notif_times', [for (final t in notifTimes) '$t']);
    AnalyticsService.log('notif_toggled', {'enabled': on ? 1 : 0, 'source': source});
    await syncNotifications(l);
    return true;
  }

  Future<void> setTimes(AppLocalizations l, List<int> times) async {
    notifTimes = ({...times}.toList()..sort()).take(kMaxTimes).toList();
    notifyListeners();
    await prefs.setStringList('notif_times', [for (final t in notifTimes) '$t']);
    await syncNotifications(l);
  }

  Future<void> syncNotifications(AppLocalizations l) async {
    final b = birth;
    try {
      await (notifOn && b != null
          ? NotificationService.sync(l, planNotifications(l, b, notifTimes, DateTime.now()))
          : NotificationService.cancelAll(l));
    } catch (e) {
      debugPrint('알림 예약 실패: $e');
    }
  }

  Future<void> setAnalytics(bool on) async {
    analyticsOn = on;
    notifyListeners();
    await prefs.setBool('analytics_enabled', on);
    await AnalyticsService.setEnabled(on);
  }

  Future<void> dismissBanner() async {
    bannerDismissed = true;
    notifyListeners();
    await prefs.setBool('notif_banner_dismissed', true);
  }
}

/// 안드로이드 홈 화면 위젯과 이어 주는 통로. 다른 기기에서는 아무 일도 하지 않는다.
class HomeWidget {
  static const _ch = MethodChannel('lifetimer/widget');

  static Future<T?> _call<T>(String m) async {
    if (!Platform.isAndroid) return null;
    try {
      return await _ch.invokeMethod<T>(m);
    } catch (e) {
      debugPrint('위젯 호출 실패($m): $e');
      return null;
    }
  }

  static Future<void> refresh() => _call<void>('refresh');
  static Future<int> count() async => await _call<int>('count') ?? 0;

  /// 시스템의 위젯 추가 창을 띄운다. 지원하지 않는 홈 앱이면 false.
  static Future<bool> pin() async => await _call<bool>('pin') ?? false;

  /// 위젯을 눌러 들어왔으면 한 번만 true.
  static Future<bool> takeOpened() async => await _call<bool>('takeOpened') ?? false;
}
