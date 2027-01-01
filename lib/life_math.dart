// 남은 시간 계산. 100년(365.25일 × 100) 고정 기준이며 실제 수명을 예측하지 않는다.

const int kYears = 100;
const int kSecondsPerYear = 31557600; // 365.25일
const int kTotalSeconds = kYears * kSecondsPerYear;
const int kTotalDays = 36525;

/// 시각을 뺀 날짜 차이. 서머타임의 영향을 받지 않게 UTC 로 센다.
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;

class LifeStats {
  LifeStats(this.birth, this.now)
      : livedSeconds = now.difference(birth).inSeconds.clamp(0, 1 << 52);

  final DateTime birth;
  final DateTime now;
  final int livedSeconds;

  int get leftSeconds =>
      livedSeconds >= kTotalSeconds ? 0 : kTotalSeconds - livedSeconds;
  bool get isOver => leftSeconds == 0;

  /// 0~1
  double get progress => (livedSeconds / kTotalSeconds).clamp(0.0, 1.0);

  /// 0~100 (나이를 365.25일 단위로 나눈 값)
  double get age => progress * kYears;

  // 4년 = 1,461일. 온전한 날 수로 나눠야 시·분·초가 자정까지 남은 시간과 어긋나지 않는다.
  int get _wholeDays => leftSeconds ~/ 86400;
  int get years => _wholeDays * 4 ~/ 1461;
  int get days => _wholeDays - years * 1461 ~/ 4;
  int get hours => leftSeconds % 86400 ~/ 3600;
  int get minutes => leftSeconds % 3600 ~/ 60;
  int get seconds => leftSeconds % 60;

  // 날짜 단위 값은 자정에 바뀐다. 홈 화면 위젯(LifeWidgetProvider.kt)과 같은 식이다.
  int get daysLived => daysBetween(birth, now).clamp(0, 1 << 31);
  int get daysLeft => (kTotalDays - daysLived).clamp(0, kTotalDays);
  int get weeksLived => daysLived ~/ 7;
  int get weeksLeft => (daysLeft / 7).ceil();

  int get daysInYear =>
      daysBetween(DateTime(now.year), DateTime(now.year + 1));
  int get dayOfYear => daysBetween(DateTime(now.year), now);
  double get yearPercent {
    final start = DateTime(now.year);
    final span = DateTime(now.year + 1).difference(start).inSeconds;
    return now.difference(start).inSeconds / span * 100;
  }

  /// 오늘 자정까지 남은 초
  int get secondsLeftToday =>
      86400 - (now.hour * 3600 + now.minute * 60 + now.second);
}

class Milestone {
  const Milestone(this.date, this.value, {required this.isWeeks});
  final DateTime date;
  final int value;
  final bool isWeeks;
}

/// 오늘을 포함해 다가오는 기념일(1,000일 단위, 500주 단위)을 가까운 순으로 돌려준다.
List<Milestone> upcomingMilestones(DateTime birth, DateTime now,
    {int count = 3}) {
  final lived = daysBetween(birth, now).clamp(0, 1 << 31);
  DateTime at(int days) => DateTime(birth.year, birth.month, birth.day + days);
  final list = <Milestone>[];
  for (int i = 0; i < count; i++) {
    final d = ((lived + 999) ~/ 1000).clamp(1, 1 << 20) * 1000 + i * 1000;
    final w = ((lived + 3499) ~/ 3500).clamp(1, 1 << 20) * 500 + i * 500;
    list.add(Milestone(at(d), d, isWeeks: false));
    // 7,000일(1,000주)처럼 같은 날이면 날짜 쪽만 남긴다.
    if (w * 7 % 1000 != 0) list.add(Milestone(at(w * 7), w, isWeeks: true));
  }
  list.sort((a, b) => a.date.compareTo(b.date));
  return list.take(count).toList();
}
