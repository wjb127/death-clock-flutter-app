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
  String get notificationDisabled => '알림이 해제되었습니다.';

  @override
  String get shareLifeStats => '공유하기';

  @override
  String get viewOtherQuote => '다른 명언 보기';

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
  String get enableDailyPromptTitle => '하루 한 번, 내 시간을 알려 드릴까요?';

  @override
  String get enableDailyPromptAction => '알림 켜기';

  @override
  String get close => '닫기';

  @override
  String weeksLeftBig(String n) {
    return '$n주 남았어요';
  }

  @override
  String weeksLivedSub(String n) {
    return '지금까지 $n주를 살았어요';
  }

  @override
  String yearDaysBig(String n) {
    return '$n일 남았어요';
  }

  @override
  String get dotIsDay => '점 하나가 하루예요';

  @override
  String todayBig(String h, String m) {
    return '$h시간 $m분 남았어요';
  }

  @override
  String get dotIsTenMin => '점 하나가 10분이에요';

  @override
  String get tabLife => '인생';

  @override
  String get tabYear => '올해';

  @override
  String get tabToday => '오늘';

  @override
  String get age0 => '0세';

  @override
  String get age100 => '100세';

  @override
  String get jan1 => '1월 1일';

  @override
  String get dec31 => '12월 31일';

  @override
  String get unitDaysLeft => '일 남았다';

  @override
  String get unitHoursLeft => '시간 남았다';

  @override
  String get unitMinutesLeft => '분 남았다';

  @override
  String get tapToChangeUnit => '숫자를 누르면 단위가 바뀌어요';

  @override
  String get dayAsk => '인생을 하루로 치면';

  @override
  String dayDawn(String age) {
    return '$age세는 새벽이에요';
  }

  @override
  String dayMorning(String age) {
    return '$age세는 오전이에요';
  }

  @override
  String dayAfternoon(String age) {
    return '$age세는 오후예요';
  }

  @override
  String dayEvening(String age) {
    return '$age세는 저녁이에요';
  }

  @override
  String get bornLabel => '태어난 날';

  @override
  String get timeLeftLabel => '남은 시간';

  @override
  String get until100 => '100세까지';

  @override
  String departed(String date) {
    return '$date 출발';
  }

  @override
  String get untilMidnight => '오늘 자정까지';

  @override
  String ringsBig(String n) {
    return '$n개의 고리가\n더 자랄 수 있어요';
  }

  @override
  String get over100 => '100년을 넘어섰어요';

  @override
  String get themeTitle => '테마 고르기';

  @override
  String get themeDots => '검정과 빨강';

  @override
  String get themeRed => '빨강 한 장';

  @override
  String get themeDay => '인생을 하루로';

  @override
  String get themeBoard => '출발 전광판';

  @override
  String get themeRings => '나이테';

  @override
  String get themePaper => '흰 종이';

  @override
  String get startSub => '100세를 기준으로 남은 시간을 보여 드려요. 생일은 이 폰에만 저장돼요.';

  @override
  String get startButton => '생일 입력하기';

  @override
  String get changeBirthday => '생일 바꾸기';

  @override
  String get futureDate => '오늘보다 뒤의 날짜는 고를 수 없어요';

  @override
  String get nextMilestone => '다음 기념일';

  @override
  String milestoneDays(String n) {
    return '태어난 지 $n일';
  }

  @override
  String milestoneWeeks(String n) {
    return '태어난 지 $n주';
  }

  @override
  String inDays(String n) {
    return '$n일 뒤';
  }

  @override
  String get tomorrow => '내일';

  @override
  String get familyTitle => '가족 생일 넣어보기';

  @override
  String get familySub => '입력한 생일은 저장하지 않아요';

  @override
  String get otherBirthday => '다른 생일 넣기';

  @override
  String get shareAsImage => '이미지로 보내기';

  @override
  String get shareAsText => '글로 보내기';

  @override
  String shareCaption(String link) {
    return '나에게 남은 시간을 세어 봤어요.\n$link';
  }

  @override
  String get notifSetting => '매일 알림';

  @override
  String get notifTimes => '알림 시각';

  @override
  String get notifAddTime => '시각 추가';

  @override
  String get notifRemoveTime => '이 시각 지우기';

  @override
  String get notifOn => '알림을 켰어요';

  @override
  String get notifDenied => '폰 설정에서 이 앱의 알림을 허용해 주세요';

  @override
  String notifYearPct(String n) {
    return '올해가 $n% 지났어요';
  }

  @override
  String notifDaysLived(String n) {
    return '오늘은 태어난 지 $n일이에요';
  }

  @override
  String notifYearLeft(String n) {
    return '올해가 $n일 남았어요';
  }

  @override
  String notifTo100(String n) {
    return '100세까지 $n일 남았어요';
  }

  @override
  String notifMonthLeft(String n) {
    return '이번 달이 $n일 남았어요';
  }

  @override
  String notifMilestoneToday(String what) {
    return '오늘의 기념일: $what';
  }

  @override
  String notifMilestoneSoon(String what) {
    return '내일의 기념일: $what';
  }

  @override
  String get widgetAdd => '홈 화면에 위젯 추가';

  @override
  String get widgetSub => '남은 날이 매일 저절로 바뀌어요';

  @override
  String get widgetManual => '홈 화면을 길게 누른 뒤 위젯에서 이 앱을 골라 주세요';

  @override
  String get analyticsSetting => '사용 기록 보내기';

  @override
  String get analyticsSub => '앱을 고치는 데만 써요. 생일은 보내지 않아요.';

  @override
  String get adPrivacy => '광고 개인정보 선택';

  @override
  String get licenses => '오픈소스 라이선스';
}
