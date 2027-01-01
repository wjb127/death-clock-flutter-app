// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Lebenszeit-Rechner';

  @override
  String get settings => 'Einstellungen';

  @override
  String get selectBirthday => 'Wählen Sie Ihr Geburtsdatum';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get remainingLife => 'Verbleibende Lebenszeit';

  @override
  String get lifeProgress => 'Lebensfortschritt';

  @override
  String get years => ' Jahre';

  @override
  String get days => ' Tage';

  @override
  String get hours => ' Std.';

  @override
  String get minutes => ' Min.';

  @override
  String get seconds => ' Sek.';

  @override
  String get notificationDisabled => 'Benachrichtigungen deaktiviert.';

  @override
  String get shareLifeStats => 'Teilen';

  @override
  String get viewOtherQuote => 'Anderes Zitat anzeigen';

  @override
  String shareMessage(String birthday, String remainingTime, String progress,
      String quote, String link) {
    return '⏰ Mein Life Timer\n\n📅 Geburtstag: $birthday\n⏳ Verbleibende Zeit: $remainingTime\n📊 Lebensfortschritt: $progress%\n💭 „$quote“\n\nPrüfe deine eigene Zeit 👉 $link';
  }

  @override
  String get quote1 => 'Zeit ist Leben. Verschwende sie nicht.';

  @override
  String get quote2 => 'Jeder Moment ist kostbar. Lebe diesen Moment.';

  @override
  String get quote3 => 'Wer Zeit spart, gewinnt Leben.';

  @override
  String get quote4 => 'Verschiebe nicht auf morgen, was du heute tun kannst.';

  @override
  String get quote5 =>
      'Zeit kommt nicht zurück. Konzentriere dich auf die Gegenwart.';

  @override
  String get quote6 => 'Heute ist der erste Tag vom Rest deines Lebens.';

  @override
  String get quote7 => 'Aufschieben ist der leiseste Dieb der Zeit.';

  @override
  String get quote8 =>
      'Fang jetzt an, und dein zukünftiges Ich wird es dir danken.';

  @override
  String get quote9 =>
      'Gestern ist vorbei und morgen noch nicht da. Nur das Heute zählt.';

  @override
  String get quote10 => 'Kleine Schritte schlagen den perfekten Plan.';

  @override
  String get quote11 => 'Beschäftigt zu sein heißt nicht, das Wichtige zu tun.';

  @override
  String get quote12 => 'Wie du heute deine Zeit nutzt, formt dein Morgen.';

  @override
  String get quote13 => 'Während du zögerst, bleibt die Uhr nicht stehen.';

  @override
  String get quote14 => 'Die beste Zeit war gestern. Die zweitbeste ist jetzt.';

  @override
  String get quote15 =>
      'Der heute verschwendete Tag ist das Morgen, auf das jemand hoffte.';

  @override
  String get todayRemaining => 'Heute übrig';

  @override
  String get yearProgress => 'Jahresfortschritt';

  @override
  String get enableDailyPromptTitle => 'Einmal am Tag an deine Zeit erinnern?';

  @override
  String get enableDailyPromptAction => 'Aktivieren';

  @override
  String get close => 'Schließen';

  @override
  String weeksLeftBig(String n) {
    return 'Noch $n Wochen';
  }

  @override
  String weeksLivedSub(String n) {
    return '$n Wochen gelebt';
  }

  @override
  String yearDaysBig(String n) {
    return 'Noch $n Tage';
  }

  @override
  String get dotIsDay => 'Ein Punkt ist ein Tag';

  @override
  String todayBig(String h, String m) {
    return 'Noch $h Std. $m Min.';
  }

  @override
  String get dotIsTenMin => 'Ein Punkt sind 10 Minuten';

  @override
  String get tabLife => 'Leben';

  @override
  String get tabYear => 'Jahr';

  @override
  String get tabToday => 'Heute';

  @override
  String get age0 => '0 Jahre';

  @override
  String get age100 => '100 Jahre';

  @override
  String get jan1 => '1. Januar';

  @override
  String get dec31 => '31. Dezember';

  @override
  String get unitDaysLeft => 'Tage übrig';

  @override
  String get unitHoursLeft => 'Stunden übrig';

  @override
  String get unitMinutesLeft => 'Minuten übrig';

  @override
  String get tapToChangeUnit => 'Zahl antippen, um die Einheit zu wechseln';

  @override
  String get dayAsk => 'Wäre das Leben ein Tag';

  @override
  String dayDawn(String age) {
    return 'ist es mit $age noch früh';
  }

  @override
  String dayMorning(String age) {
    return 'ist es mit $age Vormittag';
  }

  @override
  String dayAfternoon(String age) {
    return 'ist es mit $age Nachmittag';
  }

  @override
  String dayEvening(String age) {
    return 'ist es mit $age Abend';
  }

  @override
  String get bornLabel => 'Geburt';

  @override
  String get timeLeftLabel => 'Verbleibende Zeit';

  @override
  String get until100 => 'Bis 100 Jahre';

  @override
  String departed(String date) {
    return 'Abfahrt $date';
  }

  @override
  String get untilMidnight => 'Bis Mitternacht';

  @override
  String ringsBig(String n) {
    return 'Noch $n Ringe\nkönnen wachsen';
  }

  @override
  String get over100 => 'Über 100 Jahre';

  @override
  String get themeTitle => 'Design wählen';

  @override
  String get themeDots => 'Schwarz und Rot';

  @override
  String get themeRed => 'Ganz in Rot';

  @override
  String get themeDay => 'Leben als Tag';

  @override
  String get themeBoard => 'Abfahrtstafel';

  @override
  String get themeRings => 'Jahresringe';

  @override
  String get themePaper => 'Weißes Papier';

  @override
  String get startSub =>
      'Sieh die Zeit bis 100 Jahre. Dein Geburtsdatum bleibt auf diesem Gerät.';

  @override
  String get startButton => 'Geburtsdatum eingeben';

  @override
  String get changeBirthday => 'Geburtsdatum ändern';

  @override
  String get futureDate => 'Das Datum darf nicht in der Zukunft liegen';

  @override
  String get nextMilestone => 'Nächster Meilenstein';

  @override
  String milestoneDays(String n) {
    return '$n Tage auf der Welt';
  }

  @override
  String milestoneWeeks(String n) {
    return '$n Wochen auf der Welt';
  }

  @override
  String inDays(String n) {
    return 'in $n Tagen';
  }

  @override
  String get tomorrow => 'morgen';

  @override
  String get familyTitle => 'Geburtstag der Familie';

  @override
  String get familySub => 'Dieses Datum wird nicht gespeichert';

  @override
  String get otherBirthday => 'Anderes Datum';

  @override
  String get shareAsImage => 'Als Bild teilen';

  @override
  String get shareAsText => 'Als Text teilen';

  @override
  String shareCaption(String link) {
    return 'Ich habe meine verbleibende Zeit gezählt.\n$link';
  }

  @override
  String get notifSetting => 'Tägliche Erinnerung';

  @override
  String get notifTimes => 'Uhrzeiten';

  @override
  String get notifAddTime => 'Uhrzeit hinzufügen';

  @override
  String get notifRemoveTime => 'Uhrzeit entfernen';

  @override
  String get notifOn => 'Erinnerung ist an';

  @override
  String get notifDenied => 'Erlaube Mitteilungen in den Geräteeinstellungen';

  @override
  String notifYearPct(String n) {
    return '$n % dieses Jahres sind vorbei';
  }

  @override
  String notifDaysLived(String n) {
    return 'Heute ist Tag $n deines Lebens';
  }

  @override
  String notifYearLeft(String n) {
    return 'Noch $n Tage in diesem Jahr';
  }

  @override
  String notifTo100(String n) {
    return 'Noch $n Tage bis 100 Jahre';
  }

  @override
  String notifMonthLeft(String n) {
    return 'Noch $n Tage in diesem Monat';
  }

  @override
  String notifMilestoneToday(String what) {
    return 'Heute: $what';
  }

  @override
  String notifMilestoneSoon(String what) {
    return 'Morgen: $what';
  }

  @override
  String get widgetAdd => 'Widget hinzufügen';

  @override
  String get widgetSub => 'Die Tage aktualisieren sich täglich';

  @override
  String get widgetManual =>
      'Startbildschirm lange drücken und diese App unter Widgets wählen';

  @override
  String get analyticsSetting => 'Nutzungsdaten senden';

  @override
  String get analyticsSub =>
      'Nur zur Verbesserung der App. Dein Geburtsdatum wird nie gesendet.';

  @override
  String get adPrivacy => 'Datenschutz bei Werbung';

  @override
  String get licenses => 'Open-Source-Lizenzen';
}
