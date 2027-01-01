// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '寿命計算機';

  @override
  String get settings => '設定';

  @override
  String get selectBirthday => '誕生日を選択してください';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get remainingLife => '残り寿命';

  @override
  String get lifeProgress => '人生進行率';

  @override
  String get years => '年';

  @override
  String get days => '日';

  @override
  String get hours => '時間';

  @override
  String get minutes => '分';

  @override
  String get seconds => '秒';

  @override
  String get notificationDisabled => '通知が無効になりました。';

  @override
  String get shareLifeStats => 'シェア';

  @override
  String get viewOtherQuote => '他の名言を見る';

  @override
  String shareMessage(String birthday, String remainingTime, String progress,
      String quote, String link) {
    return '⏰ Life Timer 残りの時間\n\n📅 誕生日: $birthday\n⏳ 残りの時間: $remainingTime\n📊 人生の進行率: $progress%\n💭 「$quote」\n\nあなたの残り時間もチェック 👉 $link';
  }

  @override
  String get quote1 => '時間は命である。無駄にするな。';

  @override
  String get quote2 => 'すべての瞬間が貴重だ。今この瞬間を生きろ。';

  @override
  String get quote3 => '時間を節約する者が人生を得る。';

  @override
  String get quote4 => '今日できることを明日に延ばすな。';

  @override
  String get quote5 => '時間は戻らない。現在に集中せよ。';

  @override
  String get quote6 => '今日は残りの人生の最初の一日だ。';

  @override
  String get quote7 => '先延ばしは時間を奪う最も静かな泥棒だ。';

  @override
  String get quote8 => '今始めれば、1年後の自分が感謝する。';

  @override
  String get quote9 => '昨日は過ぎ去り、明日はまだ来ない。持っているのは今日だけだ。';

  @override
  String get quote10 => '小さな実行は完璧な計画に勝る。';

  @override
  String get quote11 => '忙しいのではなく、大切なことを後回しにしているだけだ。';

  @override
  String get quote12 => '今日使う時間が10年後の自分を作る。';

  @override
  String get quote13 => '迷っている間も秒針は止まらない。';

  @override
  String get quote14 => '一番良い時は昨日、二番目に良い時は今だ。';

  @override
  String get quote15 => '無駄にした今日は、誰かが切実に願った明日だ。';

  @override
  String get todayRemaining => '今日の残り時間';

  @override
  String get yearProgress => '今年の進行率';

  @override
  String get enableDailyPromptTitle => '1日1回、あなたの時間をお知らせしましょうか？';

  @override
  String get enableDailyPromptAction => '通知オン';

  @override
  String get close => '閉じる';

  @override
  String weeksLeftBig(String n) {
    return 'あと$n週';
  }

  @override
  String weeksLivedSub(String n) {
    return 'これまで$n週を生きました';
  }

  @override
  String yearDaysBig(String n) {
    return 'あと$n日';
  }

  @override
  String get dotIsDay => '点ひとつが1日です';

  @override
  String todayBig(String h, String m) {
    return 'あと$h時間$m分';
  }

  @override
  String get dotIsTenMin => '点ひとつが10分です';

  @override
  String get tabLife => '人生';

  @override
  String get tabYear => '今年';

  @override
  String get tabToday => '今日';

  @override
  String get age0 => '0歳';

  @override
  String get age100 => '100歳';

  @override
  String get jan1 => '1月1日';

  @override
  String get dec31 => '12月31日';

  @override
  String get unitDaysLeft => '日 残っている';

  @override
  String get unitHoursLeft => '時間 残っている';

  @override
  String get unitMinutesLeft => '分 残っている';

  @override
  String get tapToChangeUnit => '数字を押すと単位が変わります';

  @override
  String get dayAsk => '人生を1日にたとえると';

  @override
  String dayDawn(String age) {
    return '$age歳は明け方です';
  }

  @override
  String dayMorning(String age) {
    return '$age歳は午前です';
  }

  @override
  String dayAfternoon(String age) {
    return '$age歳は午後です';
  }

  @override
  String dayEvening(String age) {
    return '$age歳は夜です';
  }

  @override
  String get bornLabel => '生まれた日';

  @override
  String get timeLeftLabel => '残り時間';

  @override
  String get until100 => '100歳まで';

  @override
  String departed(String date) {
    return '$date 出発';
  }

  @override
  String get untilMidnight => '今日の24時まで';

  @override
  String ringsBig(String n) {
    return 'あと$n本の年輪が\n育ちます';
  }

  @override
  String get over100 => '100年を超えました';

  @override
  String get themeTitle => 'テーマを選ぶ';

  @override
  String get themeDots => '黒と赤';

  @override
  String get themeRed => '赤一色';

  @override
  String get themeDay => '人生を1日に';

  @override
  String get themeBoard => '発車標';

  @override
  String get themeRings => '年輪';

  @override
  String get themePaper => '白い紙';

  @override
  String get startSub => '100歳を基準に残り時間を表示します。誕生日はこの端末だけに保存されます。';

  @override
  String get startButton => '誕生日を入力';

  @override
  String get changeBirthday => '誕生日を変更';

  @override
  String get futureDate => '未来の日付は選べません';

  @override
  String get nextMilestone => '次の記念日';

  @override
  String milestoneDays(String n) {
    return '生まれて$n日';
  }

  @override
  String milestoneWeeks(String n) {
    return '生まれて$n週';
  }

  @override
  String inDays(String n) {
    return '$n日後';
  }

  @override
  String get tomorrow => '明日';

  @override
  String get familyTitle => '家族の誕生日で見る';

  @override
  String get familySub => '入力した誕生日は保存しません';

  @override
  String get otherBirthday => '別の誕生日';

  @override
  String get shareAsImage => '画像で送る';

  @override
  String get shareAsText => 'テキストで送る';

  @override
  String shareCaption(String link) {
    return '残りの時間を数えてみました。\n$link';
  }

  @override
  String get notifSetting => '毎日の通知';

  @override
  String get notifTimes => '通知の時刻';

  @override
  String get notifAddTime => '時刻を追加';

  @override
  String get notifRemoveTime => 'この時刻を削除';

  @override
  String get notifOn => '通知をオンにしました';

  @override
  String get notifDenied => '端末の設定でこのアプリの通知を許可してください';

  @override
  String notifYearPct(String n) {
    return '今年の$n%が過ぎました';
  }

  @override
  String notifDaysLived(String n) {
    return '今日で生まれて$n日です';
  }

  @override
  String notifYearLeft(String n) {
    return '今年はあと$n日です';
  }

  @override
  String notifTo100(String n) {
    return '100歳まであと$n日です';
  }

  @override
  String notifMonthLeft(String n) {
    return '今月はあと$n日です';
  }

  @override
  String notifMilestoneToday(String what) {
    return '今日は$whatです';
  }

  @override
  String notifMilestoneSoon(String what) {
    return '明日は$whatです';
  }

  @override
  String get widgetAdd => 'ホーム画面にウィジェットを追加';

  @override
  String get widgetSub => '残りの日数が毎日変わります';

  @override
  String get widgetManual => 'ホーム画面を長押しし、ウィジェットからこのアプリを選んでください';

  @override
  String get analyticsSetting => '利用状況を送信';

  @override
  String get analyticsSub => 'アプリの改善だけに使います。誕生日は送りません。';

  @override
  String get adPrivacy => '広告のプライバシー設定';

  @override
  String get licenses => 'オープンソースライセンス';
}
