// 사용 기록(Firebase Analytics) 래퍼.
// 설정 파일이 없거나 초기화에 실패해도 앱 동작에는 영향을 주지 않는다.
// 생일이나 생일에서 계산한 값은 보내지 않는다.

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';

class AnalyticsService {
  static Future<bool>? _ready;

  static Future<bool> initialize() => _ready ??= _init();

  static Future<bool> _init() async {
    try {
      await Firebase.initializeApp();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setEnabled(bool enabled) async {
    if (!await initialize()) return;
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
    } catch (_) {}
  }

  static Future<void> log(String name, [Map<String, Object>? params]) async {
    if (!await initialize()) return;
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: params);
    } catch (_) {}
  }
}
