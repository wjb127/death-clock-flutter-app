// Life Timer(남은수명계산기)
// 생일을 넣으면 100년 고정 기준으로 남은 시간을 보여 준다.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_service.dart';
import 'app_state.dart';
import 'home_page.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
        ['Pretendard, Anton, Barlow, Black Han Sans, Do Hyeon, Gowun Batang, Hahmlet'],
        await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final state = AppState(await SharedPreferences.getInstance());
  if (!state.analyticsOn) await AnalyticsService.setEnabled(false);
  runApp(DeathClockApp(state: state));
}

class DeathClockApp extends StatelessWidget {
  const DeathClockApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Life Timer',
          debugShowCheckedModeBanner: false,
          theme: state.theme.material(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ko', 'KR'),
            Locale('en', 'US'),
            Locale('ja', 'JP'),
            Locale('de', 'DE'),
          ],
          // 큰 글자 설정을 따르되, 숫자가 화면을 밀어내지 않는 선까지만 키운다.
          builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3, child: child!),
          home: HomePage(state: state),
        ),
      );
}
