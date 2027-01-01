import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('ja'),
    Locale('ko')
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Life Timer'**
  String get appTitle;

  /// Settings menu title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Instruction to select birthday
  ///
  /// In en, this message translates to:
  /// **'Select your birthday'**
  String get selectBirthday;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Label for remaining life time
  ///
  /// In en, this message translates to:
  /// **'Remaining Life'**
  String get remainingLife;

  /// Label for life progress percentage
  ///
  /// In en, this message translates to:
  /// **'Life Progress'**
  String get lifeProgress;

  /// Time unit: years
  ///
  /// In en, this message translates to:
  /// **' years'**
  String get years;

  /// Time unit: days
  ///
  /// In en, this message translates to:
  /// **' days'**
  String get days;

  /// Time unit: hours
  ///
  /// In en, this message translates to:
  /// **' hours'**
  String get hours;

  /// Time unit: minutes
  ///
  /// In en, this message translates to:
  /// **' min'**
  String get minutes;

  /// Time unit: seconds
  ///
  /// In en, this message translates to:
  /// **' sec'**
  String get seconds;

  /// Message when notifications are disabled
  ///
  /// In en, this message translates to:
  /// **'Notifications disabled.'**
  String get notificationDisabled;

  /// Button to share life statistics
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLifeStats;

  /// Button to view another motivational quote
  ///
  /// In en, this message translates to:
  /// **'View Other Quote'**
  String get viewOtherQuote;

  /// Message template for sharing
  ///
  /// In en, this message translates to:
  /// **'⏰ My Life Timer\n\n📅 Birthday: {birthday}\n⏳ Time left: {remainingTime}\n📊 Life progress: {progress}%\n💭 \"{quote}\"\n\nCheck your own time left 👉 {link}'**
  String shareMessage(String birthday, String remainingTime, String progress,
      String quote, String link);

  /// Motivational quote 1
  ///
  /// In en, this message translates to:
  /// **'Time is life. Don\'t waste it.'**
  String get quote1;

  /// Motivational quote 2
  ///
  /// In en, this message translates to:
  /// **'Every moment is precious. Live this moment.'**
  String get quote2;

  /// Motivational quote 3
  ///
  /// In en, this message translates to:
  /// **'Those who save time gain life.'**
  String get quote3;

  /// Motivational quote 4
  ///
  /// In en, this message translates to:
  /// **'Don\'t put off until tomorrow what you can do today.'**
  String get quote4;

  /// Motivational quote 5
  ///
  /// In en, this message translates to:
  /// **'Time doesn\'t come back. Focus on the present.'**
  String get quote5;

  /// No description provided for @quote6.
  ///
  /// In en, this message translates to:
  /// **'Today is the first day of the rest of your life.'**
  String get quote6;

  /// No description provided for @quote7.
  ///
  /// In en, this message translates to:
  /// **'Procrastination is the quietest thief of time.'**
  String get quote7;

  /// No description provided for @quote8.
  ///
  /// In en, this message translates to:
  /// **'Start now, and your future self will thank you.'**
  String get quote8;

  /// No description provided for @quote9.
  ///
  /// In en, this message translates to:
  /// **'Yesterday is gone and tomorrow is not here yet. Today is all we have.'**
  String get quote9;

  /// No description provided for @quote10.
  ///
  /// In en, this message translates to:
  /// **'Small action beats a perfect plan.'**
  String get quote10;

  /// No description provided for @quote11.
  ///
  /// In en, this message translates to:
  /// **'Being busy is not the same as doing what matters.'**
  String get quote11;

  /// No description provided for @quote12.
  ///
  /// In en, this message translates to:
  /// **'How you spend today shapes who you become in ten years.'**
  String get quote12;

  /// No description provided for @quote13.
  ///
  /// In en, this message translates to:
  /// **'The clock never stops while you hesitate.'**
  String get quote13;

  /// No description provided for @quote14.
  ///
  /// In en, this message translates to:
  /// **'The best time was yesterday. The second best time is now.'**
  String get quote14;

  /// No description provided for @quote15.
  ///
  /// In en, this message translates to:
  /// **'The day you wasted today is the tomorrow someone prayed for.'**
  String get quote15;

  /// No description provided for @todayRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left Today'**
  String get todayRemaining;

  /// No description provided for @yearProgress.
  ///
  /// In en, this message translates to:
  /// **'Year Progress'**
  String get yearProgress;

  /// No description provided for @enableDailyPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Get one reminder about your time each day?'**
  String get enableDailyPromptTitle;

  /// No description provided for @enableDailyPromptAction.
  ///
  /// In en, this message translates to:
  /// **'Turn On'**
  String get enableDailyPromptAction;

  /// Close button for dialogs
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @weeksLeftBig.
  ///
  /// In en, this message translates to:
  /// **'{n} weeks left'**
  String weeksLeftBig(String n);

  /// No description provided for @weeksLivedSub.
  ///
  /// In en, this message translates to:
  /// **'{n} weeks lived so far'**
  String weeksLivedSub(String n);

  /// No description provided for @yearDaysBig.
  ///
  /// In en, this message translates to:
  /// **'{n} days left'**
  String yearDaysBig(String n);

  /// No description provided for @dotIsDay.
  ///
  /// In en, this message translates to:
  /// **'One dot is one day'**
  String get dotIsDay;

  /// No description provided for @todayBig.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m left'**
  String todayBig(String h, String m);

  /// No description provided for @dotIsTenMin.
  ///
  /// In en, this message translates to:
  /// **'One dot is 10 minutes'**
  String get dotIsTenMin;

  /// No description provided for @tabLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get tabLife;

  /// No description provided for @tabYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get tabYear;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @age0.
  ///
  /// In en, this message translates to:
  /// **'Age 0'**
  String get age0;

  /// No description provided for @age100.
  ///
  /// In en, this message translates to:
  /// **'Age 100'**
  String get age100;

  /// No description provided for @jan1.
  ///
  /// In en, this message translates to:
  /// **'Jan 1'**
  String get jan1;

  /// No description provided for @dec31.
  ///
  /// In en, this message translates to:
  /// **'Dec 31'**
  String get dec31;

  /// No description provided for @unitDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'days left'**
  String get unitDaysLeft;

  /// No description provided for @unitHoursLeft.
  ///
  /// In en, this message translates to:
  /// **'hours left'**
  String get unitHoursLeft;

  /// No description provided for @unitMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'minutes left'**
  String get unitMinutesLeft;

  /// No description provided for @tapToChangeUnit.
  ///
  /// In en, this message translates to:
  /// **'Tap the number to change units'**
  String get tapToChangeUnit;

  /// No description provided for @dayAsk.
  ///
  /// In en, this message translates to:
  /// **'If life were one day'**
  String get dayAsk;

  /// No description provided for @dayDawn.
  ///
  /// In en, this message translates to:
  /// **'age {age} is before dawn'**
  String dayDawn(String age);

  /// No description provided for @dayMorning.
  ///
  /// In en, this message translates to:
  /// **'age {age} is the morning'**
  String dayMorning(String age);

  /// No description provided for @dayAfternoon.
  ///
  /// In en, this message translates to:
  /// **'age {age} is the afternoon'**
  String dayAfternoon(String age);

  /// No description provided for @dayEvening.
  ///
  /// In en, this message translates to:
  /// **'age {age} is the evening'**
  String dayEvening(String age);

  /// No description provided for @bornLabel.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get bornLabel;

  /// No description provided for @timeLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeftLabel;

  /// No description provided for @until100.
  ///
  /// In en, this message translates to:
  /// **'Until age 100'**
  String get until100;

  /// No description provided for @departed.
  ///
  /// In en, this message translates to:
  /// **'Departed {date}'**
  String departed(String date);

  /// No description provided for @untilMidnight.
  ///
  /// In en, this message translates to:
  /// **'Until midnight'**
  String get untilMidnight;

  /// No description provided for @ringsBig.
  ///
  /// In en, this message translates to:
  /// **'{n} more rings\ncan still grow'**
  String ringsBig(String n);

  /// No description provided for @over100.
  ///
  /// In en, this message translates to:
  /// **'Beyond 100 years'**
  String get over100;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a theme'**
  String get themeTitle;

  /// No description provided for @themeDots.
  ///
  /// In en, this message translates to:
  /// **'Black and red'**
  String get themeDots;

  /// No description provided for @themeRed.
  ///
  /// In en, this message translates to:
  /// **'All red'**
  String get themeRed;

  /// No description provided for @themeDay.
  ///
  /// In en, this message translates to:
  /// **'Life as a day'**
  String get themeDay;

  /// No description provided for @themeBoard.
  ///
  /// In en, this message translates to:
  /// **'Departure board'**
  String get themeBoard;

  /// No description provided for @themeRings.
  ///
  /// In en, this message translates to:
  /// **'Tree rings'**
  String get themeRings;

  /// No description provided for @themePaper.
  ///
  /// In en, this message translates to:
  /// **'White paper'**
  String get themePaper;

  /// No description provided for @startSub.
  ///
  /// In en, this message translates to:
  /// **'See the time left until age 100. Your birthday stays on this phone.'**
  String get startSub;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Enter birthday'**
  String get startButton;

  /// No description provided for @changeBirthday.
  ///
  /// In en, this message translates to:
  /// **'Change birthday'**
  String get changeBirthday;

  /// No description provided for @futureDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date that is not in the future'**
  String get futureDate;

  /// No description provided for @nextMilestone.
  ///
  /// In en, this message translates to:
  /// **'Next milestone'**
  String get nextMilestone;

  /// No description provided for @milestoneDays.
  ///
  /// In en, this message translates to:
  /// **'Day {n} of your life'**
  String milestoneDays(String n);

  /// No description provided for @milestoneWeeks.
  ///
  /// In en, this message translates to:
  /// **'Week {n} of your life'**
  String milestoneWeeks(String n);

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'in {n} days'**
  String inDays(String n);

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get tomorrow;

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Try a family birthday'**
  String get familyTitle;

  /// No description provided for @familySub.
  ///
  /// In en, this message translates to:
  /// **'This birthday is not saved'**
  String get familySub;

  /// No description provided for @otherBirthday.
  ///
  /// In en, this message translates to:
  /// **'Try another'**
  String get otherBirthday;

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareAsImage;

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as text'**
  String get shareAsText;

  /// No description provided for @shareCaption.
  ///
  /// In en, this message translates to:
  /// **'I counted the time I have left.\n{link}'**
  String shareCaption(String link);

  /// No description provided for @notifSetting.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get notifSetting;

  /// No description provided for @notifTimes.
  ///
  /// In en, this message translates to:
  /// **'Reminder times'**
  String get notifTimes;

  /// No description provided for @notifAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get notifAddTime;

  /// No description provided for @notifRemoveTime.
  ///
  /// In en, this message translates to:
  /// **'Remove this time'**
  String get notifRemoveTime;

  /// No description provided for @notifOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder is on'**
  String get notifOn;

  /// No description provided for @notifDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for this app in your phone settings'**
  String get notifDenied;

  /// No description provided for @notifYearPct.
  ///
  /// In en, this message translates to:
  /// **'{n}% of this year has passed'**
  String notifYearPct(String n);

  /// No description provided for @notifDaysLived.
  ///
  /// In en, this message translates to:
  /// **'Today is day {n} of your life'**
  String notifDaysLived(String n);

  /// No description provided for @notifYearLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} days left this year'**
  String notifYearLeft(String n);

  /// No description provided for @notifTo100.
  ///
  /// In en, this message translates to:
  /// **'{n} days until age 100'**
  String notifTo100(String n);

  /// No description provided for @notifMonthLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} days left this month'**
  String notifMonthLeft(String n);

  /// No description provided for @notifMilestoneToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {what}'**
  String notifMilestoneToday(String what);

  /// No description provided for @notifMilestoneSoon.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {what}'**
  String notifMilestoneSoon(String what);

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add home screen widget'**
  String get widgetAdd;

  /// No description provided for @widgetSub.
  ///
  /// In en, this message translates to:
  /// **'The days left update every day'**
  String get widgetSub;

  /// No description provided for @widgetManual.
  ///
  /// In en, this message translates to:
  /// **'Long-press your home screen and pick this app under Widgets'**
  String get widgetManual;

  /// No description provided for @analyticsSetting.
  ///
  /// In en, this message translates to:
  /// **'Send usage data'**
  String get analyticsSetting;

  /// No description provided for @analyticsSub.
  ///
  /// In en, this message translates to:
  /// **'Used only to improve the app. Your birthday is never sent.'**
  String get analyticsSub;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacy;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get licenses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
