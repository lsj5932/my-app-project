import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // 슬라이딩 및 배경색 애니메이션 컨트롤러
  late AnimationController _slideController;
  late AnimationController _backgroundController;
  late AnimationController _calendarController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _backgroundAnimation;
  late Animation<double> _calendarAnimation;

  // 카드 상태
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.3, 0.0),
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 33,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(-0.3, 0.0),
          end: const Offset(0.3, 0.0),
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 33,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0.3, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 34,
      ),
    ]).animate(_slideController);

    _backgroundAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );

    _calendarController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _calendarAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _calendarController, curve: Curves.easeInOut),
    );

    // 슬라이딩 완료 후 배경색 애니메이션 시작
    _slideController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted && _currentPage == 1) {
            _backgroundController.forward();
          }
        });
      }
    });

    // 배경색 애니메이션 완료 후 완료 상태로 전환
    _backgroundController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted && _currentPage == 1) {
            setState(() {
              _isCompleted = true;
            });
            // 완료 상태를 1초간 유지
            Future.delayed(const Duration(milliseconds: 1000), () {
              if (mounted && _currentPage == 1) {
                setState(() {
                  _isCompleted = false;
                });
                _slideController.reset();
                _backgroundController.reset();
                // 다시 슬라이딩 애니메이션 시작
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (mounted && _currentPage == 1) {
                    _slideController.forward();
                  }
                });
              }
            });
          }
        });
      }
    });

    // 캘린더 애니메이션 완료 후 반복
    _calendarController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted && _currentPage == 2) {
            _calendarController.reset();
            // 다시 캘린더 애니메이션 시작
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted && _currentPage == 2) {
                _calendarController.forward();
              }
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _slideController.dispose();
    _backgroundController.dispose();
    _calendarController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _onStartPressed() async {
    // SharedPreferences에 웰컴 스크린을 봤다는 상태 저장
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_welcome', true);

    // 홈 스크린으로 이동
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 페이지 콘텐츠
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });

                  // 2단계 페이지로 이동하면 슬라이딩 애니메이션 시작
                  if (index == 1) {
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (mounted && _currentPage == 1) {
                        _slideController.forward();
                      }
                    });
                  } else if (index == 2) {
                    // 3단계 페이지로 이동하면 캘린더 애니메이션 시작
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (mounted && _currentPage == 2) {
                        _calendarController.forward();
                      }
                    });
                  } else {
                    // 다른 페이지로 이동하면 상태 초기화
                    setState(() {
                      _isCompleted = false;
                    });
                    _slideController.reset();
                    _backgroundController.reset();
                    _calendarController.reset();
                  }
                },
                children: [
                  // 1단계: 앱 소개
                  _buildStep1(),

                  // 2단계: 목표 추가 및 슬라이딩 완료 설명
                  _buildStep2(),

                  // 3단계: 캘린더 진행률 표시
                  _buildStep3(),
                ],
              ),
            ),

            // 페이지 인디케이터
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == 0
                          ? Colors.black
                          : Colors.grey.shade300,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == 1
                          ? Colors.black
                          : Colors.grey.shade300,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == 2
                          ? Colors.black
                          : Colors.grey.shade300,
                    ),
                  ),
                ],
              ),
            ),

            // 하단 버튼
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  if (_currentPage > 0) ...[
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _previousPage,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.grey.shade100,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            '이전',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentPage == 0 || _currentPage == 1) {
                            _nextPage();
                          } else {
                            _onStartPressed();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          _currentPage == 2 ? '시작하기' : '다음',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // 앱 아이콘
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset('assets/icons/icon.png', fit: BoxFit.cover),
            ),
          ),

          const SizedBox(height: 32),

          // 앱 이름
          const Text(
            'WinDay',
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 16),

          // 앱 설명
          const Text(
            '인생의 성공은 오늘 하루의 성공에서 시작!!\n성공적인 하루를 만들어보세요',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, color: Colors.grey, height: 1.5),
          ),

          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // 슬라이딩 애니메이션 카드
          Stack(
            children: [
              // 완료된 카드 (슬라이딩 후 표시)
              if (_isCompleted)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.red.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.flag,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          '매일반복',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.red.shade700,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.red.shade500,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),

              // 슬라이딩 및 배경색 애니메이션 카드
              AnimatedBuilder(
                animation: Listenable.merge([
                  _slideAnimation,
                  _backgroundAnimation,
                ]),
                builder: (context, child) {
                  return SlideTransition(
                    position: _slideAnimation,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color:
                            Color.lerp(
                              Colors.grey.shade100,
                              Colors.red.shade100,
                              _backgroundAnimation.value,
                            ) ??
                            Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              Color.lerp(
                                Colors.grey.shade200,
                                Colors.red.shade200,
                                _backgroundAnimation.value,
                              ) ??
                              Colors.grey.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color:
                                  Color.lerp(
                                    Colors.grey.shade300,
                                    Colors.red.shade200,
                                    _backgroundAnimation.value,
                                  ) ??
                                  Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.flag,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              '매일반복',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color:
                                    Color.lerp(
                                      Colors.grey.shade700,
                                      Colors.red.shade700,
                                      _backgroundAnimation.value,
                                    ) ??
                                    Colors.grey.shade700,
                                decoration: _backgroundAnimation.value > 0.5
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          if (_backgroundAnimation.value > 0.5)
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.red.shade500,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 두 번째 목표 카드 (고정)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.flag, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    '오늘목표',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                Text(
                  '0/2',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 42),

          // 설명 텍스트
          const Text(
            '목표를 쉽게 기록하세요',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            '왼쪽으로 슬라이드하면 목표가 완료되고\n오른쪽으로 슬라이드하면 목표를 삭제할 수 있어요',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
          ),

          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // 간단한 캘린더 예시
          Container(
            width: 240,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 요일 헤더
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      'thu',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'fri',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'sat',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 날짜 원형들
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // 목요일 (진행 중)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '14',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),

                    // 금요일 (완료됨) - 애니메이션 적용
                    AnimatedBuilder(
                      animation: _calendarAnimation,
                      builder: (context, child) {
                        return Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _calendarAnimation.value > 0.5
                                ? Colors.black
                                : Colors.grey.shade200,
                            shape: BoxShape.circle,
                            border: _calendarAnimation.value > 0.5
                                ? Border.all(color: Colors.black, width: 2)
                                : null,
                          ),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: _calendarAnimation.value > 0.5
                                  ? const Icon(
                                      Icons.check,
                                      key: ValueKey('check'),
                                      color: Colors.white,
                                      size: 20,
                                    )
                                  : const Text(
                                      '15',
                                      key: ValueKey('text'),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),

                    // 토요일 (미완료)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '16',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 50),

          // 설명 텍스트
          const Text(
            '완료된 일정은 캘린더에서 확인',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            '목표를 완료하면 해당 날짜에\n진행률과 완료 상태가 표시됩니다',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, color: Colors.grey, height: 1.5),
          ),

          const Spacer(),
        ],
      ),
    );
  }
}
