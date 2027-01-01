// 공유 이미지 만들기와 가족 생일 넣어보기

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:share_plus/share_plus.dart';

import 'analytics_service.dart';
import 'l10n/app_localizations.dart';
import 'life_hero.dart';
import 'life_math.dart';
import 'life_theme.dart';
import 'settings_page.dart';

String get _storeLink => Platform.isIOS
    ? 'https://apps.apple.com/app/id6817656161'
    : 'https://play.google.com/store/apps/details?id=com.deathclock.lifetimerapp';

/// 공유 창까지 열었으면 true.
Future<bool> showShareSheet(BuildContext context, LifeTheme t, DateTime birth, String quote) async {
  final l = AppLocalizations.of(context)!;
  final key = GlobalKey();
  final stats = LifeStats(birth, DateTime.now());

  Future<void> image(BuildContext c) async {
    final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await box.toImage(pixelRatio: 1080 / box.size.width);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    AnalyticsService.log('share_sent', {'type': 'image', 'theme': t.id.name});
    await Share.shareXFiles(
      [XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png', name: 'life-timer.png')],
      text: l.shareCaption(_storeLink),
      fileNameOverrides: ['life-timer.png'],
    );
    if (c.mounted) Navigator.pop(c, true);
  }

  Future<void> text(BuildContext c) async {
    String two(int n) => n.toString().padLeft(2, '0');
    AnalyticsService.log('share_sent', {'type': 'text'});
    await Share.share(l.shareMessage(
        '${birth.year}.${two(birth.month)}.${two(birth.day)}',
        countdownText(l, stats),
        NumberFormat('0.0', l.localeName).format(stats.progress * 100),
        quote,
        _storeLink));
    if (c.mounted) Navigator.pop(c, true);
  }

  return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: t.bg,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * .58),
                child: Container(
                  decoration: BoxDecoration(border: Border.all(color: t.line)),
                  child: FittedBox(child: RepaintBoundary(key: key, child: ShareCard(t, stats))),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(t, l.shareAsImage, () => image(c)),
              TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  onPressed: () => text(c),
                  child: Text(l.shareAsText, style: t.body(16, weight: FontWeight.w600))),
            ]),
          ),
        ),
      ) ??
      false;
}

/// 공유 이미지. 생일은 넣지 않는다.
class ShareCard extends StatelessWidget {
  const ShareCard(this.t, this.stats, {super.key});
  final LifeTheme t;
  final LifeStats stats;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = heroHeaderColors(t, stats.age);
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: 360,
        height: 580,
        color: t.bg,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
              color: bg,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text('Life Timer', style: t.head(16, color: fg))),
          Expanded(child: LifeHero(theme: t, stats: stats)),
          const SizedBox(height: 10),
        ]),
      ),
    );
  }
}

Future<void> openFamily(BuildContext context, LifeTheme t) async {
  final l = AppLocalizations.of(context)!;
  AnalyticsService.log('family_opened');
  final d = await pickBirthday(context, t, initial: DateTime(1965), title: l.familyTitle, note: l.familySub);
  if (d == null || !context.mounted) return;
  await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _FamilyPage(t, d)));
}

/// 저장하지 않고 보여 주기만 한다.
class _FamilyPage extends StatefulWidget {
  const _FamilyPage(this.t, this.birth);
  final LifeTheme t;
  final DateTime birth;
  @override
  State<_FamilyPage> createState() => _FamilyPageState();
}

class _FamilyPageState extends State<_FamilyPage> {
  late DateTime birth = widget.birth;
  late final Timer _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!, t = widget.t;
    return Scaffold(
      appBar: lifeAppBar(t, '${birth.year}.${birth.month}.${birth.day}'),
      body: SafeArea(
        child: Column(children: [
          Expanded(
              child: LifeHero(key: ValueKey(birth), theme: t, stats: LifeStats(birth, DateTime.now()), interactive: true)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: PrimaryButton(t, l.otherBirthday, () async {
              final d = await pickBirthday(context, t, initial: birth, title: l.familyTitle, note: l.familySub);
              if (d != null && mounted) setState(() => birth = d);
            }),
          ),
        ]),
      ),
    );
  }
}
