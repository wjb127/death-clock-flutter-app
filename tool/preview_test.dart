// ignore_for_file: invalid_use_of_visible_for_testing_member
// 기기 없이 실제 앱 화면을 그림으로 뽑는다.
// 실행: OUT=/저장/폴더 flutter test tool/preview_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:death_clock_app/app_state.dart';
import 'package:death_clock_app/life_theme.dart';
import 'package:death_clock_app/main.dart';

Future<void> font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(File(f).readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await l.load();
}

void main() {
  final out = Platform.environment['OUT'] ?? 'build/preview';
  TestWidgetsFlutterBinding.ensureInitialized();
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('flutter_timezone'), (_) async => 'Asia/Seoul');
  for (final c in ['google_mobile_ads', 'google_mobile_ads/ump']) {
    m.setMockMessageHandler('plugins.flutter.io/$c',
        (_) async => const StandardMethodCodec().encodeSuccessEnvelope(null));
  }
  setUpAll(() async {
    Directory(out).createSync(recursive: true);
    const a = 'assets/fonts';
    await font('LTSans', ['$a/LTSans-Regular.ttf', '$a/LTSans-SemiBold.ttf', '$a/LTSans-ExtraBold.ttf']);
    for (final f in ['LTPoster', 'LTBoard', 'LTSerif', 'LTDay', 'LTNumber', 'LTFlap']) {
      await font(f, ['$a/$f.ttf']);
    }
    final jp = Platform.environment['JPFONT'];
    if (jp != null) {
      await font('JP', [jp]);
      LifeTheme.fallback = ['LTSans', 'JP'];
    }
    await font('MaterialIcons', [Platform.environment['ICONS']!]);
  });

  Future<void> shot(WidgetTester t, String name) async {
    final box = t.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    await t.runAsync(() async {
      final img = await box.toImage(pixelRatio: 2);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> open(WidgetTester t, String lang, Map<String, Object> saved) async {
    t.view.physicalSize = Platform.environment['SMALL'] == null ? const Size(1080, 2280) : const Size(960, 1600);
    t.view.devicePixelRatio = 3;
    t.platformDispatcher.localesTestValue = [Locale(lang)];
    SharedPreferences.setMockInitialValues(saved);
    final st = AppState(await SharedPreferences.getInstance());
    await t.pumpWidget(RepaintBoundary(child: DeathClockApp(state: st)));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
  }

  for (final lang in (Platform.environment['LANGS'] ?? 'ko').split(',')) {
    for (final th in LifeTheme.all) {
      testWidgets('$lang ${th.id.name}', (t) async {
        await open(t, lang, {'birth_date': '1995-03-15T00:00:00.000', 'theme_id': th.id.name});
        expect(t.takeException(), null);
        await shot(t, '${lang}_${th.id.name}');
        await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -900));
        await t.pump(const Duration(milliseconds: 500));
        await shot(t, '${lang}_${th.id.name}_2');
        await t.pumpWidget(const SizedBox());
      });
    }
    testWidgets('$lang share', (t) async {
      await open(t, lang, {'birth_date': '1995-03-15T00:00:00.000', 'theme_id': 'red'});
      await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -900));
      await t.pump(const Duration(milliseconds: 500));
      await t.tap(find.byType(FilledButton));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 600));
      await shot(t, '${lang}_share');
      await t.pumpWidget(const SizedBox());
    });
    testWidgets('$lang start', (t) async {
      await open(t, lang, {});
      await shot(t, '${lang}_start');
      await t.tap(find.byType(FilledButton));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 600));
      await shot(t, '${lang}_pick');
      await t.pumpWidget(const SizedBox());
    });
    testWidgets('$lang pages', (t) async {
      await open(t, lang, {'birth_date': '1995-03-15T00:00:00.000', 'notifications_enabled': true});
      await t.tap(find.byIcon(Icons.palette_outlined));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 600));
      await shot(t, '${lang}_themes');
      await t.tap(find.byType(BackButton));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.byIcon(Icons.tune));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 600));
      await shot(t, '${lang}_settings');
      await t.pumpWidget(const SizedBox());
    });
  }
}
