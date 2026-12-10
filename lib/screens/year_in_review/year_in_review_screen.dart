import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewScreenArgs {
  final int year;
  YearInReviewScreenArgs({required this.year});
}

class YearInReviewScreen extends StatefulWidget {
  static const String route = '/year-in-review';
  const YearInReviewScreen({super.key});

  @override
  State<YearInReviewScreen> createState() => _YearInReviewScreenState();
}

class _YearInReviewScreenState extends State<YearInReviewScreen> with SingleTickerProviderStateMixin {
  static const Duration _slideDuration = Duration(seconds: 6);

  final PageController _pageController = PageController();
  late final AnimationController _timer = AnimationController(vsync: this, duration: _slideDuration);
  int currentIndex = 0;
  int _slideCount = 0;
  bool _timerStarted = false;

  @override
  void initState() {
    super.initState();
    _timer.addStatusListener((status) {
      if (status == AnimationStatus.completed && currentIndex < _slideCount - 1) {
        _goToPage(currentIndex + 1);
      }
    });
  }

  @override
  void dispose() {
    _timer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _restartTimer() {
    if (currentIndex >= _slideCount - 1) {
      _timer.stop();
      _timer.value = 1;
    } else {
      _timer.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final yearInReviewState = context.watch<YearInReviewState>();
    final userState = context.watch<UserState>();

    final currentUser = userState.currentUser;
    final yearInReview = yearInReviewState.yearInReview;

    if (yearInReview == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    List<Widget> slides = [
      YearInReviewSlideIntro(
        name: currentUser?.firstName ?? "",
        year: yearInReview.year,
        onContinue: () => _goToPage(currentIndex + 1),
      ),
      YearInReviewSlideSummits(yearInReview: yearInReview),
      YearInReviewSlideHeight(yearInReview: yearInReview),
      YearInReviewSlideMonths(yearInReview: yearInReview),
      YearInReviewSlideAreas(yearInReview: yearInReview),
      YearInReviewSlideHighlights(yearInReview: yearInReview),
      if (yearInReview.annualGoal != null && yearInReview.annualGoal! > 0)
        YearInReviewSlideChallenge(yearInReview: yearInReview),
      YearInReviewSlideCommunity(yearInReview: yearInReview),
      YearInReviewSlideSummary(
        yearInReview: yearInReview,
        onWatchAgain: () => _goToPage(0),
      ),
    ];
    _slideCount = slides.length;
    if (!_timerStarted) {
      _timerStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restartTimer();
      });
    }
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.colors.yearInReviewGradientStart,
              context.colors.yearInReviewGradientEnd,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: context.colors.yearInReviewText),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _timer,
                  builder: (context, _) => YearInReviewTopBar(
                    index: currentIndex,
                    progress: _timer.value,
                    slideCount: slides.length,
                    onClose: () {
                      Navigator.of(context).pop();
                    },
                    onItemTapped: _goToPage,
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapUp: (details) {
                      bool rightSide = details.localPosition.dx > MediaQuery.of(context).size.width * 0.3;
                      if (currentIndex == 0 && !rightSide) return;
                      if (currentIndex == slides.length - 1 && rightSide) return;

                      _goToPage(rightSide ? currentIndex + 1 : currentIndex - 1);
                    },
                    onLongPressDown: (details) {
                      _timer.stop();
                    },
                    onLongPressEnd: (details) {
                      _timer.forward();
                    },
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: slides.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                        _restartTimer();
                      },
                      itemBuilder: (context, index) => slides[index],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
