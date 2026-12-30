// Firebase Analytics 행동 추적 래퍼
// google-services.json 이 없는 환경이나 초기화 실패 시에도 앱 동작에 영향을 주지 않는다.

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static bool _ready = false;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (e) {
      _ready = false;
    }
  }

  static Future<void> log(String name, [Map<String, Object>? params]) async {
    if (!_ready) return;
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: params,
      );
    } catch (_) {
      // 추적 오류는 앱 UX를 방해하지 않도록 무시
    }
  }
}
