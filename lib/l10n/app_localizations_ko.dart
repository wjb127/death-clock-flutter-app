// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '남은수명계산기';

  @override
  String get appSubtitle => '수명 계산기';

  @override
  String get settings => '설정';

  @override
  String get selectBirthday => '생일을 선택하세요';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get remainingLife => '남은 수명';

  @override
  String get lifeProgress => '인생 진행률';

  @override
  String get years => '년';

  @override
  String get days => '일';

  @override
  String get hours => '시간';

  @override
  String get minutes => '분';

  @override
  String get seconds => '초';

  @override
  String get dailyNotifications => '하루 3번 알림 (8시, 13시, 18시)';

  @override
  String get notificationEnabled => '매일 8시, 13시, 18시에 알림이 설정되었습니다! 🔔';

  @override
  String get notificationDisabled => '알림이 해제되었습니다.';

  @override
  String get shareLifeStats => '수명 공유하기';

  @override
  String get viewOtherQuote => '다른 명언 보기';

  @override
  String get birthday => '생일';

  @override
  String shareMessage(String birthday, String remainingTime, String progress,
      String quote, String link) {
    return '⏰ Life Timer 남은 시간\n\n📅 생일: $birthday\n⏳ 남은 시간: $remainingTime\n📊 인생 진행률: $progress%\n💭 \"$quote\"\n\n내 남은 시간도 확인해보기 👉 $link';
  }

  @override
  String get quote1 => '시간은 생명이다. 낭비하지 마라.';

  @override
  String get quote2 => '매 순간이 소중하다. 지금 이 순간을 살아라.';

  @override
  String get quote3 => '시간을 아끼는 자가 인생을 얻는다.';

  @override
  String get quote4 => '오늘 할 수 있는 일을 내일로 미루지 마라.';

  @override
  String get quote5 => '시간은 돌아오지 않는다. 현재에 집중하라.';

  @override
  String get quote6 => '오늘 하루는 내 남은 인생의 첫날이다.';

  @override
  String get quote7 => '미루는 습관은 시간을 훔치는 가장 조용한 도둑이다.';

  @override
  String get quote8 => '지금 시작하면 1년 뒤의 내가 고마워한다.';

  @override
  String get quote9 => '어제는 지나갔고 내일은 아직 오지 않았다. 가진 것은 오늘뿐이다.';

  @override
  String get quote10 => '작은 실행이 완벽한 계획보다 낫다.';

  @override
  String get quote11 => '바쁜 것이 아니라 중요한 것을 미루고 있을 뿐이다.';

  @override
  String get quote12 => '오늘 쓴 시간이 10년 뒤의 나를 만든다.';

  @override
  String get quote13 => '망설이는 사이에도 초침은 멈추지 않는다.';

  @override
  String get quote14 => '가장 좋은 때는 어제였고, 두 번째로 좋은 때는 지금이다.';

  @override
  String get quote15 => '당신이 낭비한 오늘은 누군가가 간절히 바라던 내일이다.';

  @override
  String get todayRemaining => '오늘 남은 시간';

  @override
  String get yearProgress => '올해 진행률';

  @override
  String get enableDailyPromptTitle => '매일 3번, 하루를 깨우는 알림을 받아볼까요?';

  @override
  String get enableDailyPromptAction => '알림 켜기';

  @override
  String get notificationMessage1 => '⏰ 남은 수명을 확인하고 정신차리세요!';

  @override
  String get notificationMessage2 => '💀 시간은 기다려주지 않습니다. 지금 확인하세요!';

  @override
  String get notificationMessage3 => '⚡ 매 순간이 소중합니다. 남은 시간을 체크하세요!';

  @override
  String get notificationMessage4 => '🔥 인생은 짧습니다. 오늘도 의미있게 보내세요!';

  @override
  String get notificationMessage5 => '💎 시간은 가장 귀한 자산입니다. 확인해보세요!';

  @override
  String get notificationMessage6 => '🚀 목표를 향해 달려가세요. 남은 시간을 확인하세요!';

  @override
  String get notificationMessage7 => '⭐ 오늘 하루도 소중히! 수명 체크하러 가기';

  @override
  String get notificationMessage8 => '🎯 시간 관리의 첫걸음, 남은 수명 확인하기';

  @override
  String get change => '변경';

  @override
  String get showRemainingLife => '남은 수명 보기';

  @override
  String get close => '닫기';
}
