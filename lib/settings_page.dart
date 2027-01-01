// 설정, 테마 고르기, 생일 고르기, 공용 버튼

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'ads.dart';
import 'analytics_service.dart';
import 'app_state.dart';
import 'l10n/app_localizations.dart';
import 'life_hero.dart';
import 'life_math.dart';
import 'life_theme.dart';
import 'notification_service.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.t, this.label, this.onTap, {super.key});
  final LifeTheme t;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: t.accent,
          foregroundColor: t.onAccent,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onTap,
        child: Text(label, style: t.body(16, color: t.onAccent, weight: FontWeight.w800)),
      );
}

class ActionRow extends StatelessWidget {
  const ActionRow(this.t, this.icon, this.title, this.sub, this.onTap, {super.key, this.trailing});
  final LifeTheme t;
  final IconData icon;
  final String title;
  final String? sub;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            Icon(icon, color: t.fg, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                WordText(title, style: t.body(16, weight: FontWeight.w600)),
                if (sub != null) WordText(sub!, style: t.body(13, color: t.sub)),
              ]),
            ),
            trailing ?? Icon(Icons.chevron_right, color: t.sub, size: 20),
          ]),
        ),
      );
}

PreferredSizeWidget lifeAppBar(LifeTheme t, String title) => AppBar(
      backgroundColor: t.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: t.fg,
      title: Text(title, style: t.head(20)),
    );

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state, required this.onBirthday, required this.onWidget});
  final AppState state;
  final Future<void> Function() onBirthday;
  final Future<void> Function() onWidget;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final l = AppLocalizations.of(context)!, t = state.theme, b = state.birth;
          void snack(String s) => ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(SnackBar(content: Text(s)));
          Widget sw(bool v, ValueChanged<bool>? f) => Switch(
              value: v, onChanged: f, activeThumbColor: t.onAccent, activeTrackColor: t.accent,
              inactiveThumbColor: t.sub, inactiveTrackColor: t.bg);
          Future<void> toggleNotif(bool v) async {
            final ok = await state.setNotif(l, v, 'settings');
            if (!context.mounted) return;
            snack(!ok ? l.notifDenied : (v ? l.notifOn : l.notificationDisabled));
          }

          return Scaffold(
            appBar: lifeAppBar(t, l.settings),
            body: SafeArea(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
                ActionRow(t, Icons.palette_outlined, l.themeTitle, t.label(l),
                    () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ThemePage(state: state)))),
                ActionRow(t, Icons.cake_outlined, l.changeBirthday,
                    b == null ? null : '${b.year}.${b.month.toString().padLeft(2, '0')}.${b.day.toString().padLeft(2, '0')}',
                    onBirthday),
                if (Platform.isAndroid)
                  ActionRow(t, Icons.widgets_outlined, l.widgetAdd, l.widgetSub, () async {
                    if (!await HomeWidget.pin() && context.mounted) snack(l.widgetManual);
                  }),
                ActionRow(t, Icons.notifications_outlined, l.notifSetting, null,
                    b == null ? null : () => toggleNotif(!state.notifOn),
                    trailing: sw(state.notifOn, b == null ? null : toggleNotif)),
                if (state.notifOn) _times(context, l, t),
                ActionRow(t, Icons.insights_outlined, l.analyticsSetting, l.analyticsSub,
                    () => state.setAnalytics(!state.analyticsOn),
                    trailing: sw(state.analyticsOn, state.setAnalytics)),
                ValueListenableBuilder(
                    valueListenable: Ads.privacyOptions,
                    builder: (_, need, __) => need
                        ? ActionRow(t, Icons.privacy_tip_outlined, l.adPrivacy, null, Ads.showPrivacyOptions)
                        : const SizedBox.shrink()),
                ActionRow(t, Icons.description_outlined, l.licenses, null,
                    () => showLicensePage(context: context, applicationName: l.appTitle)),
              ]),
            ),
          );
        },
      );

  Widget _times(BuildContext context, AppLocalizations l, LifeTheme t) {
    String name(int m) => MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: m ~/ 60, minute: m % 60),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context));
    Future<void> edit(int? old) async {
      final p = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: (old ?? 1200) ~/ 60, minute: (old ?? 1200) % 60));
      if (p == null) return;
      await state.setTimes(l, [
        for (final x in state.notifTimes)
          if (x != old) x,
        p.hour * 60 + p.minute
      ]);
      AnalyticsService.log('notif_times_changed', {'count': state.notifTimes.length});
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 4, 0, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final m in state.notifTimes)
          Row(children: [
            Expanded(
              child: InkWell(
                onTap: () => edit(m),
                child: Container(
                    height: 48,
                    alignment: Alignment.centerLeft,
                    child: Text(name(m), style: t.body(18, weight: FontWeight.w600))),
              ),
            ),
            if (state.notifTimes.length > 1)
              IconButton(
                  tooltip: l.notifRemoveTime,
                  onPressed: () => state.setTimes(l, [...state.notifTimes]..remove(m)),
                  icon: Icon(Icons.close, size: 20, color: t.sub)),
          ]),
        if (state.notifTimes.length < kMaxTimes)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                  padding: EdgeInsets.zero, minimumSize: const Size(48, 48), foregroundColor: t.fg),
              onPressed: () => edit(null),
              icon: const Icon(Icons.add, size: 20),
              label: Text(l.notifAddTime, style: t.body(15)),
            ),
          ),
      ]),
    );
  }
}

class ThemePage extends StatelessWidget {
  const ThemePage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final l = AppLocalizations.of(context)!, now = state.theme;
          final stats = LifeStats(state.birth ?? DateTime(1995, 3, 15), DateTime.now());
          return Scaffold(
            appBar: lifeAppBar(now, l.themeTitle),
            body: SafeArea(
              child: GridView.count(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 3 : 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: .56,
                children: [
                  for (final t in LifeTheme.all)
                    Semantics(
                      button: true,
                      selected: t.id == now.id,
                      label: t.label(l),
                      child: GestureDetector(
                        onTap: () => state.setTheme(t),
                        child: ExcludeSemantics(
                          child: Column(children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: t.id == now.id ? now.accent : now.line,
                                      width: t.id == now.id ? 3 : 1),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: ThemePreview(t, stats),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              if (t.id == now.id) ...[
                                Icon(Icons.check, size: 18, color: now.fg),
                                const SizedBox(width: 4),
                              ],
                              Flexible(
                                child: Text(t.label(l),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: now.body(15,
                                        weight: t.id == now.id ? FontWeight.w800 : FontWeight.w400)),
                              ),
                            ]),
                          ]),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
}

/// 실제 첫 화면을 줄여서 그대로 보여 준다.
class ThemePreview extends StatelessWidget {
  const ThemePreview(this.t, this.stats, {super.key});
  final LifeTheme t;
  final LifeStats stats;
  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        child: MediaQuery.withNoTextScaling(
          child: Container(
            width: 360,
            height: 600,
            color: heroHeaderColors(t, stats.age).$1,
            padding: const EdgeInsets.only(top: 18),
            child: LifeHero(theme: t, stats: stats),
          ),
        ),
      );
}

/// 생일 고르기. 미래 날짜는 고를 수 없다.
Future<DateTime?> pickBirthday(BuildContext context, LifeTheme t, {DateTime? initial, String? title, String? note}) {
  final now = DateTime.now(), max = DateTime(now.year, now.month, now.day);
  var d = initial ?? DateTime(1995);
  if (d.isAfter(max)) d = max;
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (context) {
      final l = AppLocalizations.of(context)!;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title ?? l.selectBirthday, style: t.head(22)),
            if (note != null) WordText(note, style: t.body(14, color: t.sub)),
            SizedBox(
              height: MediaQuery.sizeOf(context).height < 600 ? 150 : 200,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: t.dark ? Brightness.dark : Brightness.light,
                  textTheme: CupertinoTextThemeData(dateTimePickerTextStyle: t.body(20)),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: d,
                  minimumDate: DateTime(1900),
                  maximumDate: max,
                  onDateTimeChanged: (v) => d = DateTime(v.year, v.month, v.day),
                ),
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(t, l.confirm, () {
              if (!d.isAfter(max)) Navigator.pop(context, d);
            }),
            TextButton(
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => Navigator.pop(context),
                child: Text(l.cancel, style: t.body(15, color: t.sub))),
          ]),
        ),
      );
    },
  );
}
