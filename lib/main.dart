// Death Clock 앱 - 남은 수명 계산기
// 생일을 입력하면 100세 기준으로 남은 수명을 초 단위로 계산하여 표시
// 매일 알림, 공유 기능, 동기부여 명언 제공

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_review/in_app_review.dart';
import 'dart:math';
import 'dart:async';
import 'notification_service.dart';
import 'analytics_service.dart';
import 'ad_helper.dart';
import 'l10n/app_localizations.dart';

final Completer<void> _adsInitCompleter = Completer<void>();

// 앱 진입점 - 알림 서비스 및 애드몹 초기화 후 앱 실행
void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // 기본 앱 실행 (초기화 실패해도 앱은 실행)
    runApp(const DeathClockApp());
    
    // 백그라운드에서 서비스 초기화 (앱 실행 후)
    _initializeServices();
  } catch (e) {
    print('앱 초기화 중 오류 발생: $e');
    // 최소한의 앱이라도 실행
    runApp(const DeathClockApp());
  }
}

// 서비스들을 백그라운드에서 초기화
void _initializeServices() async {
  try {
    // Firebase Analytics 초기화
    await AnalyticsService.initialize();

    // 푸시 알림 서비스 초기화 (안전하게)
    try {
      await NotificationService.initialize();
      print('알림 서비스 초기화 완료');
    } catch (e) {
      print('알림 서비스 초기화 실패: $e');
    }
    
    // 애드몹 SDK 초기화 (안전하게)
    try {
      await MobileAds.instance.initialize();
      print('AdMob 초기화 완료');
    } catch (e) {
      print('AdMob 초기화 실패: $e');
    } finally {
      if (!_adsInitCompleter.isCompleted) {
        _adsInitCompleter.complete();
      }
    }
  } catch (e) {
    print('서비스 초기화 중 전체 오류: $e');
    if (!_adsInitCompleter.isCompleted) {
      _adsInitCompleter.complete();
    }
  }
}

// 메인 앱 클래스 - Material Design 테마 및 다국어 설정
class DeathClockApp extends StatelessWidget {
  const DeathClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Timer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red, // 빨간색 테마
        fontFamily: 'Roboto',
      ),
      // 다국어 지원을 위한 로케일 설정
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ko', 'KR'), // 한국어
        Locale('en', 'US'), // 영어
        Locale('ja', 'JP'), // 일본어
        Locale('de', 'DE'), // 독일어
      ],
      home: const DeathClockHomePage(),
    );
  }
}

// 홈페이지 위젯 - 메인 화면 구성
class DeathClockHomePage extends StatefulWidget {
  const DeathClockHomePage({super.key});

  @override
  State<DeathClockHomePage> createState() => _DeathClockHomePageState();
}

// 홈페이지 상태 관리 클래스
class _DeathClockHomePageState extends State<DeathClockHomePage> {
  // === 상태 변수들 ===
  DateTime? selectedBirthDate; // 선택된 생일
  int remainingSeconds = 0; // 남은 수명 (초 단위)
  double lifePercentage = 0.0; // 인생 진행률 (%)
  int currentQuoteIndex = 0; // 현재 표시 중인 명언 인덱스
  Timer? _timer; // 실시간 카운트다운을 위한 타이머
  bool notificationsEnabled = false; // 알림 설정 상태
  bool showLifeStats = false; // 남은 수명 통계 표시 여부
  
  // 애드몹 전면광고 관련 변수
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdReady = false;
  static const int _interstitialCooldownSec = 3600; // 60분 빈도 제한
  bool _pendingReturnInterstitial = false;
  bool _shownInterstitialThisSession = false;
  int _launchCount = 0;
  bool _notifBannerDismissed = false;
  
  // 애드몹 배너광고 관련 변수
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;
  
  // 날짜 선택을 위한 변수들 (룰렛 피커용)
  late int selectedYear; // 선택된 년도
  late int selectedMonth; // 선택된 월
  late int selectedDay; // 선택된 일

  // 다국어 지원 명언 목록을 반환하는 함수 (15편)
  List<String> getMotivationalQuotes(AppLocalizations l10n) {
    return [
      l10n.quote1,
      l10n.quote2,
      l10n.quote3,
      l10n.quote4,
      l10n.quote5,
      l10n.quote6,
      l10n.quote7,
      l10n.quote8,
      l10n.quote9,
      l10n.quote10,
      l10n.quote11,
      l10n.quote12,
      l10n.quote13,
      l10n.quote14,
      l10n.quote15,
    ];
  }

  @override
  void initState() {
    super.initState();
    try {
      // 현재 날짜로 초기값 설정 + 날짜별 기본 명언 인덱스
      final now = DateTime.now();
      selectedYear = now.year;
      selectedMonth = now.month;
      selectedDay = now.day;
      currentQuoteIndex = (now.year * 366 + now.month * 31 + now.day) % 15;
      
      // 기본 설정·실행 횟수·저장된 생일 로드
      _initUserSession();
      
      // AdMob 초기화 완료 즉시 배너·전면 프리로드 (기존 3초 지연 제거)
      _adsInitCompleter.future.then((_) {
        if (!mounted) return;
        _loadBannerAd();
        _loadInterstitialAd();
      });
    } catch (e) {
      print('초기화 중 오류 발생: $e');
    }
  }

  Future<void> _initUserSession() async {
    await _loadNotificationSettings();
    await _loadSavedBirthDate();
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = (prefs.getInt('launch_count') ?? 0) + 1;
      await prefs.setInt('launch_count', count);
      final dismissed = prefs.getBool('notif_banner_dismissed') ?? false;
      final lastInterMs = prefs.getInt('last_interstitial_ms') ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final cooldownPassed = (nowMs - lastInterMs) >= _interstitialCooldownSec * 1000;

      if (mounted) {
        setState(() {
          _launchCount = count;
          _notifBannerDismissed = dismissed;
        });
      }

      // 재방문(2회 이상 실행) + 생일 저장됨 + 60분 쿨다운 통과 시 전면광고 표시 예약
      if (count >= 2 && selectedBirthDate != null && cooldownPassed) {
        _pendingReturnInterstitial = true;
        if (_isInterstitialAdReady) {
          _tryShowInterstitial(trigger: 'returning_open');
        }
      } else if (count >= 3) {
        // 전면광고가 안 뜨는 재방문 3회차 이상에서 인앱 리뷰 요청
        _maybeRequestReview(trigger: 'launch_3');
      }

      await AnalyticsService.log('app_open', {
        'launch_count': count,
        'has_birthday': selectedBirthDate != null ? 1 : 0,
        'notif_enabled': notificationsEnabled ? 1 : 0,
      });
    } catch (e) {
      print('세션 초기화 실패: $e');
    }
  }

  Future<void> _maybeRequestReview({required String trigger}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('review_requested') == true) return;
      final inAppReview = InAppReview.instance;
      if (await inAppReview.isAvailable()) {
        await prefs.setBool('review_requested', true);
        await AnalyticsService.log('review_requested', {
          'trigger': trigger,
          'launch_count': _launchCount,
        });
        await inAppReview.requestReview();
      }
    } catch (e) {
      print('인앱 리뷰 요청 실패: $e');
    }
  }

  Future<bool> _tryShowInterstitial({required String trigger}) async {
    if (!_isInterstitialAdReady || _interstitialAd == null) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastMs = prefs.getInt('last_interstitial_ms') ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if ((nowMs - lastMs) < _interstitialCooldownSec * 1000) return false;
      await prefs.setInt('last_interstitial_ms', nowMs);
      _pendingReturnInterstitial = false;
      _shownInterstitialThisSession = true;
      _showInterstitialAd(trigger: trigger);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _loadNotificationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() {
          notificationsEnabled = prefs.getBool('notifications_enabled') ?? false;
        });
        // 알림이 켜져 있으면 앱을 열 때마다 다시 예약한다.
        // matchDateTimeComponents.time 은 예약 당시의 문구를 매일 그대로 반복해서,
        // 다시 예약하지 않으면 같은 메시지가 영원히 뜬다.
        // 로케일은 위젯 트리가 준비된 뒤에만 읽을 수 있어 프레임 이후로 미룬다.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          NotificationService.refreshIfEnabled(
            AppLocalizations.of(context)!,
            notificationsEnabled,
          );
        });
      }
    } catch (e) {
      print('알림 설정 로드 실패: $e');
      // 기본값으로 설정
      if (mounted) {
        setState(() {
          notificationsEnabled = false;
        });
      }
    }
  }

  // === 저장된 생일 로드 ===
  Future<void> _loadSavedBirthDate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedBirthDateString = prefs.getString('birth_date');
      
      if (savedBirthDateString != null && mounted) {
        final savedBirthDate = DateTime.parse(savedBirthDateString);
        setState(() {
          selectedBirthDate = savedBirthDate;
          selectedYear = savedBirthDate.year;
          selectedMonth = savedBirthDate.month;
          selectedDay = savedBirthDate.day;
          showLifeStats = true; // 저장된 생일이 있으면 바로 통계 표시
          _calculateRemainingLife();
        });
        _startTimer(); // 재실행 시에도 카운트다운이 멈춰 있지 않도록 시작
        print('저장된 생일 로드됨: $savedBirthDate');
      }
    } catch (e) {
      print('생일 로드 실패: $e');
    }
  }

  // === 생일 저장 ===
  Future<void> _saveBirthDate(DateTime birthDate) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('birth_date', birthDate.toIso8601String());
      print('생일 저장됨: $birthDate');
    } catch (e) {
      print('생일 저장 실패: $e');
    }
  }

  // === 생일 선택 다이얼로그 표시 ===
  void _showBirthDatePicker() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final l10n = AppLocalizations.of(context)!;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: Text(
                l10n.selectBirthday,
                style: const TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                height: 200,
                child: Row(
                  children: [
                    // 년도 선택
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          setDialogState(() {
                            selectedYear = 1900 + index;
                          });
                        },
                        children: List.generate(125, (index) {
                          final year = 1900 + index;
                          return Center(
                            child: Text(
                              '$year',
                              style: const TextStyle(color: Colors.white, fontSize: 18),
                            ),
                          );
                        }),
                        scrollController: FixedExtentScrollController(
                          initialItem: selectedYear - 1900,
                        ),
                      ),
                    ),
                    // 월 선택
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          setDialogState(() {
                            selectedMonth = index + 1;
                            // 선택된 월에 따라 일 조정
                            final maxDays = _getDaysInMonth(selectedYear, selectedMonth);
                            if (selectedDay > maxDays) {
                              selectedDay = maxDays;
                            }
                          });
                        },
                        children: List.generate(12, (index) {
                          final month = index + 1;
                          return Center(
                            child: Text(
                              '$month',
                              style: const TextStyle(color: Colors.white, fontSize: 18),
                            ),
                          );
                        }),
                        scrollController: FixedExtentScrollController(
                          initialItem: selectedMonth - 1,
                        ),
                      ),
                    ),
                    // 일 선택
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          setDialogState(() {
                            selectedDay = index + 1;
                          });
                        },
                        children: List.generate(_getDaysInMonth(selectedYear, selectedMonth), (index) {
                          final day = index + 1;
                          return Center(
                            child: Text(
                              '$day',
                              style: const TextStyle(color: Colors.white, fontSize: 18),
                            ),
                          );
                        }),
                        scrollController: FixedExtentScrollController(
                          initialItem: selectedDay - 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    l10n.cancel,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final isChange = selectedBirthDate != null;
                    final newBirthDate = DateTime(selectedYear, selectedMonth, selectedDay);
                    
                    // 생일 저장
                    await _saveBirthDate(newBirthDate);
                    await AnalyticsService.log('birthday_set', {
                      'is_change': isChange ? 1 : 0,
                    });
                    
                    setState(() {
                      selectedBirthDate = newBirthDate;
                      showLifeStats = false; // 새로운 생일 선택 시 통계 숨김
                      _calculateRemainingLife();
                    });
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[700],
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.confirm),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // === 설정 다이얼로그 표시 ===
  void _showSettingsDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // 다이얼로그 내부 상태 관리를 위한 StatefulBuilder
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.grey[900], // 다크 테마
              title: Text(
                l10n.settings,
                style: const TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 알림 설정
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 문구가 긴 언어(영어 등)에서 스위치를 밀어내 넘치지 않도록 남는 폭만 쓴다
                      Expanded(
                        child: Text(
                          l10n.dailyNotifications,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      Switch(
                        value: notificationsEnabled,
                        onChanged: (value) async {
                          // 먼저 다이얼로그 상태 업데이트 (즉시 UI 반영)
                          setDialogState(() {
                            notificationsEnabled = value;
                          });
                          
                          // 그 다음 실제 알림 설정 처리
                          final prefs = await SharedPreferences.getInstance();
                          
                          if (value) {
                            // 알림 켜기
                            await NotificationService.requestPermissions();
                            await NotificationService.scheduleDaily(l10n);
                            await prefs.setBool('notifications_enabled', true);
                            
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.notificationEnabled),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } else {
                            // 알림 끄기
                            await NotificationService.cancelAllNotifications();
                            await prefs.setBool('notifications_enabled', false);
                            
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.notificationDisabled),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            }
                          }
                          
                          // 메인 화면 상태도 업데이트
                          setState(() {
                            this.notificationsEnabled = value;
                          });
                          await AnalyticsService.log('notif_toggled', {
                            'enabled': value ? 1 : 0,
                            'source': 'settings',
                          });
                        },
                        activeColor: Colors.red,
                      ),
                    ],
                  ),
                  
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.close, style: const TextStyle(color: Colors.red)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // === 남은 수명 계산 ===
  void _calculateRemainingLife() {
    try {
      if (selectedBirthDate == null) return;
      
      // 초 단위로 계산해야 카운트다운의 시·분·초가 실제로 움직인다.
      // (일 단위로 자르면 매번 같은 값이 나와 초가 0 에서 멈춘다)
      const lifeExpectancyYears = 100; // 100세 기준
      const secondsPerYear = 365.25 * 24 * 60 * 60;
      const totalSeconds = lifeExpectancyYears * secondsPerYear;
      final livedSeconds = DateTime.now().difference(selectedBirthDate!).inSeconds;

      if (livedSeconds >= totalSeconds) {
        setState(() {
          remainingSeconds = 0;
          lifePercentage = 100.0;
        });
        return;
      }

      setState(() {
        remainingSeconds = (totalSeconds - livedSeconds).round();
        lifePercentage = livedSeconds / totalSeconds * 100;
      });
    } catch (e) {
      print('수명 계산 중 오류 발생: $e');
    }
  }

  // === 실시간 카운트다운 타이머 시작 ===
  void _startTimer() {
    try {
      _timer?.cancel(); // 기존 타이머 정리
      
      if (!showLifeStats || selectedBirthDate == null) return;
      
      // 1초씩 빼지 않고 매번 현재 시각으로 다시 계산한다.
      // 앱이 백그라운드에 있던 동안 타이머가 멈춰도 복귀 즉시 정확한 값이 된다.
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        try {
          if (!mounted) {
            timer.cancel();
            return;
          }
          _calculateRemainingLife();
          if (remainingSeconds <= 0) timer.cancel();
        } catch (e) {
          print('타이머 업데이트 중 오류: $e');
          timer.cancel();
        }
      });
    } catch (e) {
      print('타이머 시작 중 오류 발생: $e');
    }
  }

  // === 전면광고 로드 ===
  void _loadInterstitialAd() {
    try {
      if (!mounted) return;
      
      print('🔄 전면광고 로드 시작...');
      print('🎯 전면광고 ID: ${AdHelper.interstitialAdUnitId}');
      
      InterstitialAd.load(
        adUnitId: AdHelper.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            print('✅ 전면광고 로드 완료!');
            if (mounted) {
              _interstitialAd = ad;
              _isInterstitialAdReady = true;
              _interstitialAd!.setImmersiveMode(true);
              if (_pendingReturnInterstitial) {
                _tryShowInterstitial(trigger: 'returning_open');
              }
            }
          },
          onAdFailedToLoad: (err) {
            print('❌ 전면광고 로드 실패: ${err.message}');
            print('🔍 오류 코드: ${err.code}');
            print('🔍 오류 도메인: ${err.domain}');
            AnalyticsService.log('ad_interstitial_failed', {'code': err.code});
            if (mounted) {
              _isInterstitialAdReady = false;
              // 30초 후 재시도
              Timer(const Duration(seconds: 30), () {
                if (mounted) {
                  print('🔄 전면광고 재시도...');
                  _loadInterstitialAd();
                }
              });
            }
          },
        ),
      );
    } catch (e) {
      print('💥 전면광고 로드 중 예외 발생: $e');
    }
  }

  // === 전면광고 표시 ===
  void _showInterstitialAd({String trigger = 'unknown'}) {
    print('🎬 전면광고 표시 시도...');
    print('📊 광고 준비 상태: $_isInterstitialAdReady');
    print('📊 광고 객체 존재: ${_interstitialAd != null}');
    
    if (_isInterstitialAdReady && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          print('✅ 전면광고 닫힘');
          ad.dispose();
          _loadInterstitialAd(); // 다음 광고 미리 로드
        },
        onAdFailedToShowFullScreenContent: (ad, err) {
          print('❌ 전면광고 표시 실패: ${err.message}');
          AnalyticsService.log('ad_interstitial_failed', {'code': err.code});
          ad.dispose();
          _loadInterstitialAd();
        },
        onAdShowedFullScreenContent: (ad) {
          print('✅ 전면광고 표시 성공!');
          AnalyticsService.log('ad_interstitial_shown', {'trigger': trigger});
        },
      );
      
      _interstitialAd!.show();
      _isInterstitialAdReady = false;
    } else {
      print('⚠️ 전면광고를 표시할 수 없음 (준비되지 않음)');
    }
  }

  // === 시간 포맷팅 (년, 일, 시간, 분, 초로 변환) ===
  String _formatTime(int seconds, AppLocalizations l10n) {
    if (seconds <= 0) return "0${l10n.seconds}";
    
    final years = seconds ~/ (365.25 * 24 * 60 * 60); // 년 계산
    final days = (seconds % (365.25 * 24 * 60 * 60)) ~/ (24 * 60 * 60); // 일 계산
    final hours = (seconds % (24 * 60 * 60)) ~/ (60 * 60); // 시간 계산
    final minutes = (seconds % (60 * 60)) ~/ 60; // 분 계산
    final remainingSecs = seconds % 60; // 초 계산

    return "${years}${l10n.years} ${days}${l10n.days} ${hours}${l10n.hours} ${minutes}${l10n.minutes} ${remainingSecs}${l10n.seconds}";
  }

  // === 해당 월의 최대 일수 계산 (윤년 고려) ===
  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  // === SNS 공유 기능 ===
  void _shareLifeStats() {
    if (selectedBirthDate == null) return;
    
    final l10n = AppLocalizations.of(context)!;
    final motivationalQuotes = getMotivationalQuotes(l10n);
    
    // 공유할 텍스트 직접 구성
    final birthday = '${selectedBirthDate!.year}.${selectedBirthDate!.month.toString().padLeft(2, '0')}.${selectedBirthDate!.day.toString().padLeft(2, '0')}';
    final remainingTime = _formatTime(remainingSeconds, l10n);
    final progress = lifePercentage.toStringAsFixed(1);
    final quote = motivationalQuotes[currentQuoteIndex];
    
    // 받은 사람이 바로 설치할 수 있도록 플랫폼별 스토어 링크를 붙인다.
    final link = Theme.of(context).platform == TargetPlatform.iOS
        ? 'https://apps.apple.com/app/id6817656161'
        : 'https://play.google.com/store/apps/details?id=com.deathclock.lifetimerapp';
    final shareText = l10n.shareMessage(birthday, remainingTime, progress, quote, link);
    
    // 바로 공유 실행
    Share.share(shareText);
  }

  // === 배너광고 로드 ===
  void _loadBannerAd() {
    try {
      if (!mounted) return;
      
      print('🔄 배너광고 로드 시작...');
      print('🎯 배너광고 ID: ${AdHelper.bannerAdUnitId}');
      
      _bannerAd = BannerAd(
        adUnitId: AdHelper.bannerAdUnitId,
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            print('✅ 배너광고 로드 완료!');
            AnalyticsService.log('ad_banner_loaded');
            if (mounted) {
              setState(() {
                _isBannerAdReady = true;
              });
            }
          },
          onAdFailedToLoad: (ad, err) {
            print('❌ 배너광고 로드 실패: ${err.message}');
            print('🔍 오류 코드: ${err.code}');
            print('🔍 오류 도메인: ${err.domain}');
            AnalyticsService.log('ad_banner_failed', {'code': err.code});
            ad.dispose();
            if (mounted) {
              _isBannerAdReady = false;
              // 30초 후 재시도
              Timer(const Duration(seconds: 30), () {
                if (mounted) {
                  print('🔄 배너광고 재시도...');
                  _loadBannerAd();
                }
              });
            }
          },
          onAdOpened: (ad) {
            print('📱 배너광고 클릭됨');
          },
          onAdClosed: (ad) {
            print('📱 배너광고 닫힘');
          },
        ),
      );
      _bannerAd!.load();
    } catch (e) {
      print('💥 배너광고 로드 중 예외 발생: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final motivationalQuotes = getMotivationalQuotes(l10n);
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: Colors.red[900],
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: _showSettingsDialog,
          ),
        ],
      ),
      // 배너광고를 화면 하단에 표시
      bottomNavigationBar: _isBannerAdReady && _bannerAd != null
          ? Container(
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // === 생일 선택 버튼 ===
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red[900]?.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.red[300]!, width: 2),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cake,
                      color: Colors.red,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      selectedBirthDate == null
                          ? l10n.selectBirthday
                          : '${selectedBirthDate!.year}.${selectedBirthDate!.month.toString().padLeft(2, '0')}.${selectedBirthDate!.day.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _showBirthDatePicker,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      ),
                      child: Text(selectedBirthDate == null ? l10n.selectBirthday : l10n.change),
                    ),
                    
                    // === 남은 수명 보기 버튼 (생일 선택 후에만 표시) ===
                    if (selectedBirthDate != null && !showLifeStats) ...[
                      const SizedBox(height: 15),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            showLifeStats = true;
                            _calculateRemainingLife();
                            _startTimer();
                          });
                          AnalyticsService.log('stats_viewed', {'source': 'button'});
                          if (_launchCount >= 2) {
                            _tryShowInterstitial(trigger: 'view_stats');
                          }
                        },
                        icon: const Icon(Icons.visibility, color: Colors.white),
                        label: Text(
                          l10n.showRemainingLife,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[700],
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // === 남은 수명 표시 (showLifeStats가 true일 때만) ===
              if (selectedBirthDate != null && showLifeStats) ...[
                // 남은 수명 카운터
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red[900]!, Colors.red[700]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.timer,
                            color: Colors.white,
                            size: 30,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            l10n.remainingLife,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        _formatTime(remainingSeconds, l10n),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      // 인생 진행률 바
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.lifeProgress,
                                style: const TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                              Text(
                                '${lifePercentage.toStringAsFixed(1)}%',
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: lifePercentage / 100,
                            backgroundColor: Colors.white30,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              lifePercentage < 50 ? Colors.green : 
                              lifePercentage < 80 ? Colors.orange : Colors.red,
                            ),
                            minHeight: 8,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // === 오늘 남은 시간 & 올해 진행률 미니 카드 (매일 재방문 동기) ===
                Builder(
                  builder: (context) {
                    final now = DateTime.now();
                    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
                    final secLeftToday = max(0, endOfDay.difference(now).inSeconds);
                    final hLeft = (secLeftToday ~/ 3600).toString().padLeft(2, '0');
                    final mLeft = ((secLeftToday % 3600) ~/ 60).toString().padLeft(2, '0');
                    final sLeft = (secLeftToday % 60).toString().padLeft(2, '0');
                    final startOfYear = DateTime(now.year, 1, 1);
                    final nextYear = DateTime(now.year + 1, 1, 1);
                    final yearPct = (now.difference(startOfYear).inSeconds /
                            nextYear.difference(startOfYear).inSeconds *
                            100)
                        .clamp(0.0, 100.0);
                    return Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey[900],
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  l10n.todayRemaining,
                                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$hLeft:$mLeft:$sLeft',
                                  style: const TextStyle(
                                    color: Colors.orangeAccent,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey[900],
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  l10n.yearProgress,
                                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${yearPct.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    color: Colors.lightBlueAccent,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                // === 원탭 알림 켜기 배너 (알림 꺼져 있을 때만 표시, 닫기 가능) ===
                if (!notificationsEnabled && !_notifBannerDismissed) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.amber[900]?.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber[700]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.notifications_active, color: Colors.amber, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.enableDailyPromptTitle,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await NotificationService.requestPermissions();
                            await NotificationService.scheduleDaily(l10n);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('notifications_enabled', true);
                            await AnalyticsService.log('notif_toggled', {
                              'enabled': 1,
                              'source': 'banner_cta',
                            });
                            if (mounted) {
                              setState(() {
                                notificationsEnabled = true;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.notificationEnabled),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          child: Text(
                            l10n.enableDailyPromptAction,
                            style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54, size: 18),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('notif_banner_dismissed', true);
                            if (mounted) {
                              setState(() {
                                _notifBannerDismissed = true;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 24),
                
                // 공유 버튼
                Container(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      AnalyticsService.log('share_clicked');
                      _shareLifeStats();
                      final shown = await _tryShowInterstitial(trigger: 'share');
                      if (!shown && !_shownInterstitialThisSession) {
                        _maybeRequestReview(trigger: 'share');
                      }
                    },
                    icon: const Icon(Icons.share, color: Colors.white),
                    label: Text(
                      l10n.shareLifeStats,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // 동기부여 명언 섹션
                if (motivationalQuotes.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue[800]?.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.blue[300]!, width: 2),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.format_quote,
                          color: Colors.blue,
                          size: 30,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          motivationalQuotes[currentQuoteIndex],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: () {
                            final next = (currentQuoteIndex + 1 + Random().nextInt(motivationalQuotes.length - 1)) % motivationalQuotes.length;
                            setState(() {
                              currentQuoteIndex = next;
                            });
                            AnalyticsService.log('quote_tapped', {'index': next});
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[700],
                            foregroundColor: Colors.white,
                          ),
                          child: Text(l10n.viewOtherQuote),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    try {
      _timer?.cancel(); // 타이머 정리
      _interstitialAd?.dispose(); // 전면광고 정리
      _bannerAd?.dispose(); // 배너광고 정리
    } catch (e) {
      print('리소스 정리 중 오류: $e');
    }
    super.dispose();
  }
}
