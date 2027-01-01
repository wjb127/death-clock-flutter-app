// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Life Timer';

  @override
  String get settings => 'Settings';

  @override
  String get selectBirthday => 'Select your birthday';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get remainingLife => 'Remaining Life';

  @override
  String get lifeProgress => 'Life Progress';

  @override
  String get years => ' years';

  @override
  String get days => ' days';

  @override
  String get hours => ' hours';

  @override
  String get minutes => ' min';

  @override
  String get seconds => ' sec';

  @override
  String get notificationDisabled => 'Notifications disabled.';

  @override
  String get shareLifeStats => 'Share';

  @override
  String get viewOtherQuote => 'View Other Quote';

  @override
  String shareMessage(String birthday, String remainingTime, String progress,
      String quote, String link) {
    return '⏰ My Life Timer\n\n📅 Birthday: $birthday\n⏳ Time left: $remainingTime\n📊 Life progress: $progress%\n💭 \"$quote\"\n\nCheck your own time left 👉 $link';
  }

  @override
  String get quote1 => 'Time is life. Don\'t waste it.';

  @override
  String get quote2 => 'Every moment is precious. Live this moment.';

  @override
  String get quote3 => 'Those who save time gain life.';

  @override
  String get quote4 => 'Don\'t put off until tomorrow what you can do today.';

  @override
  String get quote5 => 'Time doesn\'t come back. Focus on the present.';

  @override
  String get quote6 => 'Today is the first day of the rest of your life.';

  @override
  String get quote7 => 'Procrastination is the quietest thief of time.';

  @override
  String get quote8 => 'Start now, and your future self will thank you.';

  @override
  String get quote9 =>
      'Yesterday is gone and tomorrow is not here yet. Today is all we have.';

  @override
  String get quote10 => 'Small action beats a perfect plan.';

  @override
  String get quote11 => 'Being busy is not the same as doing what matters.';

  @override
  String get quote12 =>
      'How you spend today shapes who you become in ten years.';

  @override
  String get quote13 => 'The clock never stops while you hesitate.';

  @override
  String get quote14 =>
      'The best time was yesterday. The second best time is now.';

  @override
  String get quote15 =>
      'The day you wasted today is the tomorrow someone prayed for.';

  @override
  String get todayRemaining => 'Left Today';

  @override
  String get yearProgress => 'Year Progress';

  @override
  String get enableDailyPromptTitle =>
      'Get one reminder about your time each day?';

  @override
  String get enableDailyPromptAction => 'Turn On';

  @override
  String get close => 'Close';

  @override
  String weeksLeftBig(String n) {
    return '$n weeks left';
  }

  @override
  String weeksLivedSub(String n) {
    return '$n weeks lived so far';
  }

  @override
  String yearDaysBig(String n) {
    return '$n days left';
  }

  @override
  String get dotIsDay => 'One dot is one day';

  @override
  String todayBig(String h, String m) {
    return '${h}h ${m}m left';
  }

  @override
  String get dotIsTenMin => 'One dot is 10 minutes';

  @override
  String get tabLife => 'Life';

  @override
  String get tabYear => 'This year';

  @override
  String get tabToday => 'Today';

  @override
  String get age0 => 'Age 0';

  @override
  String get age100 => 'Age 100';

  @override
  String get jan1 => 'Jan 1';

  @override
  String get dec31 => 'Dec 31';

  @override
  String get unitDaysLeft => 'days left';

  @override
  String get unitHoursLeft => 'hours left';

  @override
  String get unitMinutesLeft => 'minutes left';

  @override
  String get tapToChangeUnit => 'Tap the number to change units';

  @override
  String get dayAsk => 'If life were one day';

  @override
  String dayDawn(String age) {
    return 'age $age is before dawn';
  }

  @override
  String dayMorning(String age) {
    return 'age $age is the morning';
  }

  @override
  String dayAfternoon(String age) {
    return 'age $age is the afternoon';
  }

  @override
  String dayEvening(String age) {
    return 'age $age is the evening';
  }

  @override
  String get bornLabel => 'Born';

  @override
  String get timeLeftLabel => 'Time left';

  @override
  String get until100 => 'Until age 100';

  @override
  String departed(String date) {
    return 'Departed $date';
  }

  @override
  String get untilMidnight => 'Until midnight';

  @override
  String ringsBig(String n) {
    return '$n more rings\ncan still grow';
  }

  @override
  String get over100 => 'Beyond 100 years';

  @override
  String get themeTitle => 'Choose a theme';

  @override
  String get themeDots => 'Black and red';

  @override
  String get themeRed => 'All red';

  @override
  String get themeDay => 'Life as a day';

  @override
  String get themeBoard => 'Departure board';

  @override
  String get themeRings => 'Tree rings';

  @override
  String get themePaper => 'White paper';

  @override
  String get startSub =>
      'See the time left until age 100. Your birthday stays on this phone.';

  @override
  String get startButton => 'Enter birthday';

  @override
  String get changeBirthday => 'Change birthday';

  @override
  String get futureDate => 'Pick a date that is not in the future';

  @override
  String get nextMilestone => 'Next milestone';

  @override
  String milestoneDays(String n) {
    return 'Day $n of your life';
  }

  @override
  String milestoneWeeks(String n) {
    return 'Week $n of your life';
  }

  @override
  String inDays(String n) {
    return 'in $n days';
  }

  @override
  String get tomorrow => 'tomorrow';

  @override
  String get familyTitle => 'Try a family birthday';

  @override
  String get familySub => 'This birthday is not saved';

  @override
  String get otherBirthday => 'Try another';

  @override
  String get shareAsImage => 'Share as image';

  @override
  String get shareAsText => 'Share as text';

  @override
  String shareCaption(String link) {
    return 'I counted the time I have left.\n$link';
  }

  @override
  String get notifSetting => 'Daily reminder';

  @override
  String get notifTimes => 'Reminder times';

  @override
  String get notifAddTime => 'Add a time';

  @override
  String get notifRemoveTime => 'Remove this time';

  @override
  String get notifOn => 'Reminder is on';

  @override
  String get notifDenied =>
      'Allow notifications for this app in your phone settings';

  @override
  String notifYearPct(String n) {
    return '$n% of this year has passed';
  }

  @override
  String notifDaysLived(String n) {
    return 'Today is day $n of your life';
  }

  @override
  String notifYearLeft(String n) {
    return '$n days left this year';
  }

  @override
  String notifTo100(String n) {
    return '$n days until age 100';
  }

  @override
  String notifMonthLeft(String n) {
    return '$n days left this month';
  }

  @override
  String notifMilestoneToday(String what) {
    return 'Today: $what';
  }

  @override
  String notifMilestoneSoon(String what) {
    return 'Tomorrow: $what';
  }

  @override
  String get widgetAdd => 'Add home screen widget';

  @override
  String get widgetSub => 'The days left update every day';

  @override
  String get widgetManual =>
      'Long-press your home screen and pick this app under Widgets';

  @override
  String get analyticsSetting => 'Send usage data';

  @override
  String get analyticsSub =>
      'Used only to improve the app. Your birthday is never sent.';

  @override
  String get adPrivacy => 'Ad privacy choices';

  @override
  String get licenses => 'Open source licenses';
}
