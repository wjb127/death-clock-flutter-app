// 홈 화면

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:intl/intl.dart' show NumberFormat;

import 'ads.dart';
import 'analytics_service.dart';
import 'app_state.dart';
import 'l10n/app_localizations.dart';
import 'life_hero.dart';
import 'life_math.dart';
import 'life_theme.dart';
import 'notification_service.dart';
import 'settings_page.dart';
import 'share_sheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.state});
  final AppState state;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final _now = ValueNotifier(DateTime.now());
  Timer? _timer;
  int _quote = daysBetween(DateTime(2026), DateTime.now());
  double? _pickedAge;
  int _widgets = 0;
  DateTime _synced = DateTime(2000);

  AppState get st => widget.state;
  AppLocalizations get l => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
    NotificationService.onOpened = () => AnalyticsService.log('notif_opened');
    WidgetsBinding.instance.addPostFrameCallback((_) => _onOpen(first: true));
  }

  void _startTimer() {
    _timer?.cancel();
    _now.value = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _now.value = DateTime.now());
  }

  Future<void> _onOpen({bool first = false}) async {
    if (!mounted) return;
    final loc = l;
    if (await HomeWidget.takeOpened()) AnalyticsService.log('widget_opened');
    final n = await HomeWidget.count();
    if (mounted && n != _widgets) setState(() => _widgets = n);
    await HomeWidget.refresh();
    // 날짜가 바뀌었을 때만 알림을 다시 채운다.
    if (daysBetween(_synced, DateTime.now()) != 0) {
      _synced = DateTime.now();
      if (st.notifOn) {
        await st.syncNotifications(loc);
      } else {
        await NotificationService.initialize().catchError((_) {});
      }
    }
    if (!first) return;
    AnalyticsService.log('app_open', {
      'launch_count': st.launchCount,
      'has_birthday': st.birth != null ? 1 : 0,
      'notif_enabled': st.notifOn ? 1 : 0,
      'theme': st.theme.id.name,
      'widgets': n,
    });
    if (st.launchCount >= 3 && st.birth != null) {
      Timer(const Duration(seconds: 4), () => _askReview('launch_3'));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      _startTimer();
      _onOpen();
    } else if (s == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _now.dispose();
    super.dispose();
  }

  Future<void> _askReview(String trigger) async {
    if (!mounted || st.prefs.getBool('review_requested') == true) return;
    try {
      if (!await InAppReview.instance.isAvailable()) return;
      await st.prefs.setBool('review_requested', true);
      AnalyticsService.log('review_requested', {'trigger': trigger, 'launch_count': st.launchCount});
      await InAppReview.instance.requestReview();
    } catch (_) {}
  }

  void _snack(String s) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(s)));

  Future<void> _pickBirthday() async {
    final d = await pickBirthday(context, st.theme, initial: st.birth);
    if (d == null || !mounted) return;
    await st.setBirth(d);
    if (mounted) await st.syncNotifications(l);
  }

  Future<void> _share() async {
    AnalyticsService.log('share_clicked');
    final done = await showShareSheet(context, st.theme, st.birth!, quotesOf(l)[_quote % 15]);
    if (!done) return;
    if (!await Ads.showAfterShare()) await _askReview('share');
  }

  Future<void> _addWidget() async {
    AnalyticsService.log('widget_add_tapped');
    if (!await HomeWidget.pin() && mounted) _snack(l.widgetManual);
  }

  void _openThemes() => Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => ThemePage(state: st)));

  void _openSettings() => Navigator.push(context,
      MaterialPageRoute<void>(builder: (_) => SettingsPage(state: st, onBirthday: _pickBirthday, onWidget: _addWidget)));

  @override
  Widget build(BuildContext context) {
    final t = st.theme, birth = st.birth;
    final (headBg, headFg) = birth == null
        ? (t.bg, t.fg)
        : heroHeaderColors(t, _pickedAge ?? LifeStats(birth, DateTime.now()).age);
    final lightIcons = headFg.computeLuminance() > .5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (lightIcons ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: t.bg,
        systemNavigationBarIconBrightness: t.dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        bottomNavigationBar: const BottomBanner(),
        body: Column(children: [
          ColoredBox(
            color: headBg,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
                child: Row(children: [
                  Expanded(
                      child: Text(l.appTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.head(18, color: headFg))),
                  IconButton(
                      tooltip: l.themeTitle,
                      onPressed: _openThemes,
                      icon: Icon(Icons.palette_outlined, color: headFg)),
                  IconButton(
                      tooltip: l.settings,
                      onPressed: _openSettings,
                      icon: Icon(Icons.tune, color: headFg)),
                ]),
              ),
            ),
          ),
          Expanded(child: birth == null ? _start(t) : _main(t, birth)),
        ]),
      ),
    );
  }

  Widget _start(LifeTheme t) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: ExcludeSemantics(child: EmptyLife(t))),
            const SizedBox(height: 28),
            WordText(l.selectBirthday, style: t.head(34, height: 1.25)),
            const SizedBox(height: 10),
            WordText(l.startSub, style: t.body(16, color: t.sub)),
            const SizedBox(height: 24),
            PrimaryButton(t, l.startButton, _pickBirthday),
          ]),
        ),
      );

  Widget _main(LifeTheme t, DateTime birth) => LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          // 아래 내용이 조금 보이게 남겨서 더 내려 볼 수 있음을 알린다.
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: (c.maxHeight - 52).clamp(480.0, 900.0),
              child: ValueListenableBuilder(
                valueListenable: _now,
                builder: (_, now, __) => LifeHero(
                  key: ValueKey(t.id),
                  theme: t,
                  stats: LifeStats(birth, now),
                  interactive: true,
                  onAge: (a) => setState(() => _pickedAge = a),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                ValueListenableBuilder(
                    valueListenable: _now, builder: (_, now, __) => _facts(t, LifeStats(birth, now))),
                if (!st.notifOn && !st.bannerDismissed) _notifCard(t),
                const SizedBox(height: 28),
                WordText(quotesOf(l)[_quote % 15], style: t.head(22, height: 1.5)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 48),
                        foregroundColor: t.sub),
                    onPressed: () {
                      setState(() => _quote++);
                      AnalyticsService.log('quote_tapped', {'index': _quote % 15});
                    },
                    child: Text(l.viewOtherQuote,
                        style: t.body(15, color: t.sub).copyWith(
                            decoration: TextDecoration.underline, decorationColor: t.sub)),
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(t, l.shareLifeStats, _share),
                const SizedBox(height: 12),
                if (Platform.isAndroid && _widgets == 0)
                  ActionRow(t, Icons.widgets_outlined, l.widgetAdd, l.widgetSub, _addWidget),
                ActionRow(t, Icons.people_outline, l.familyTitle, l.familySub, () => openFamily(context, t)),
                ActionRow(t, Icons.cake_outlined, l.changeBirthday, null, _pickBirthday),
              ]),
            ),
          ]),
        ),
      );

  Widget _facts(LifeTheme t, LifeStats s) {
    final pct = NumberFormat('0.0', l.localeName);
    final m = upcomingMilestones(s.birth, s.now, count: 1).first;
    final d = daysBetween(s.now, m.date);
    final nf = NumberFormat.decimalPattern(l.localeName);
    final when = d == 0 ? l.tabToday : (d == 1 ? l.tomorrow : l.inDays(nf.format(d)));
    return Column(children: [
      _fact(t, l.todayRemaining, clockText(s.secondsLeftToday)),
      _fact(t, l.yearProgress, '${pct.format(s.yearPercent)}%'),
      _fact(t, l.lifeProgress, '${pct.format(s.progress * 100)}%'),
      _fact(t, '${l.nextMilestone}\n${milestoneText(l, m)}', when),
    ]);
  }

  Widget _fact(LifeTheme t, String name, String value) => Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Expanded(child: Text(name, style: t.body(15, color: t.sub))),
          const SizedBox(width: 12),
          Text(value, style: t.body(18, weight: FontWeight.w800)),
        ]),
      );

  Widget _notifCard(LifeTheme t) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Row(children: [
          Expanded(child: WordText(l.enableDailyPromptTitle, style: t.body(15, weight: FontWeight.w600))),
          TextButton(
            style: TextButton.styleFrom(
                backgroundColor: t.accent, foregroundColor: t.onAccent, minimumSize: const Size(64, 44)),
            onPressed: () async {
              final ok = await st.setNotif(l, true, 'banner_cta');
              if (mounted) _snack(ok ? l.notifOn : l.notifDenied);
            },
            child: Text(l.enableDailyPromptAction,
                style: t.body(14, color: t.onAccent, weight: FontWeight.w600)),
          ),
          IconButton(
              tooltip: l.close, onPressed: st.dismissBanner, icon: Icon(Icons.close, size: 20, color: t.sub)),
        ]),
      );
}
