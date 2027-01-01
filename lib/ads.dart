// 광고. 배너 하나와, 공유를 마친 뒤의 전면광고(60분에 1번)만 쓴다.
// 앱을 여는 순간의 전면광고는 애드몹 금지 사례라 넣지 않는다.
// https://support.google.com/admob/answer/6201362

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ad_helper.dart';
import 'analytics_service.dart';

class Ads {
  static const _cooldown = Duration(minutes: 60);
  static InterstitialAd? _inter;
  static Future<bool>? _init;

  /// 유럽처럼 동의가 필요한 곳에서 설정에 "광고 개인정보 선택"을 보여 준다.
  static final privacyOptions = ValueNotifier(false);

  /// 광고를 불러와도 되면 true
  static Future<bool> init() => _init ??= _prepare();

  static Future<bool> _prepare() async {
    final ump = ConsentInformation.instance;
    final done = Completer<bool>();
    ump.requestConsentInfoUpdate(ConsentRequestParameters(), () => done.complete(true), (e) {
      AnalyticsService.log('ad_consent_failed', {'code': e.errorCode});
      done.complete(false);
    });
    // 확인에 실패하면(오프라인 등) 예전처럼 광고를 불러오되, 저장된 거부는 지킨다.
    if (await done.future.timeout(const Duration(seconds: 8), onTimeout: () => false)) {
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      privacyOptions.value =
          await ump.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
      if (!await ump.canRequestAds()) return false;
    } else if (await ump.getConsentStatus() == ConsentStatus.required) {
      return false;
    }
    await MobileAds.instance.initialize();
    _load();
    return true;
  }

  static Future<void> showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((_) {});

  static void _load() => InterstitialAd.load(
        adUnitId: AdHelper.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) => _inter = ad,
          onAdFailedToLoad: (e) =>
              AnalyticsService.log('ad_interstitial_failed', {'code': e.code}),
        ),
      );

  static Future<bool> showAfterShare() async {
    final ad = _inter;
    if (ad == null) return false;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - (prefs.getInt('last_interstitial_ms') ?? 0) < _cooldown.inMilliseconds) return false;
    await prefs.setInt('last_interstitial_ms', now);
    _inter = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) =>
          AnalyticsService.log('ad_interstitial_shown', {'trigger': 'share'}),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _load();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _load();
      },
    );
    await ad.show();
    return true;
  }
}

class BottomBanner extends StatefulWidget {
  const BottomBanner({super.key});
  @override
  State<BottomBanner> createState() => _BottomBannerState();
}

class _BottomBannerState extends State<BottomBanner> {
  BannerAd? _ad;
  bool _ready = false;
  Timer? _retry;
  int _fails = 0;

  @override
  void initState() {
    super.initState();
    Ads.init().then((ok) {
      if (ok) _load();
    }).catchError((Object e) {
      debugPrint('광고 준비 실패: $e');
    });
  }

  void _load() {
    if (!mounted) return;
    _ad = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          AnalyticsService.log('ad_banner_loaded');
          if (mounted) setState(() => _ready = true);
        },
        onAdFailedToLoad: (ad, e) {
          AnalyticsService.log('ad_banner_failed', {'code': e.code});
          ad.dispose();
          _ad = null;
          // 실패가 이어지면 30초, 1분, 2분… 최대 10분까지 간격을 늘린다.
          _retry = Timer(Duration(seconds: min(600, 30 << min(_fails++, 5))), _load);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  // 삼성 등 3버튼 기기에서 배너가 버튼 아래로 깔리지 않게 안전 영역 안에 둔다.
  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: _ready
            ? SizedBox(
                height: _ad!.size.height.toDouble(),
                child: Center(
                    child: SizedBox(width: _ad!.size.width.toDouble(), child: AdWidget(ad: _ad!))))
            : const SizedBox.shrink(),
      );
}
