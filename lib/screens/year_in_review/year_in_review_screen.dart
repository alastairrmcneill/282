import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/widgets/widgets.dart';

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

  Widget _buildPageView(List<Widget> slides) {
    return DefaultTextStyle.merge(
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
    );
  }

  void _logPastMunros() {
    if (context.read<AuthState>().currentUserId == null) {
      Navigator.of(context).pushNamed(AuthHomeScreen.route);
      return;
    }

    context.read<BulkMunroUpdateState>().setStartingBulkMunroUpdateList =
        context.read<MunroCompletionState>().munroCompletions;
    context.read<MunroState>().clearFilterAndSorting();
    Navigator.of(context).pushNamed(BulkMunroUpdateScreen.route);
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(PhosphorIconsRegular.warning, color: context.colors.yearInReviewAccent, size: 64),
          const SizedBox(height: 16),
          Text(
            "Unable to load a year in review for you.",
            style: TextStyle(color: context.colors.yearInReviewText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: PrimaryButton(
              child: Text('Exit'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          )
        ],
      ),
    );
  }

  List<Widget> _buildSlides(YearInReview yearInReview, String firstName) {
    return [
      YearInReviewSlideIntro(
        name: firstName,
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
  }

  Widget _buildLoaded(YearInReview yearInReview, String firstName) {
    final slides = _buildSlides(yearInReview, firstName);
    _slideCount = slides.length;
    if (!_timerStarted) {
      _timerStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restartTimer();
      });
    }
    return _buildPageView(slides);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<YearInReviewState>();
    final firstName = context.watch<UserState>().currentUser?.firstName ?? "";
    final yearInReview = state.yearInReview;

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
        child: switch (state.status) {
          YearInReviewStatus.error => _buildError(),
          YearInReviewStatus.empty => YearInReviewEmpty(
              year: state.year,
              onClose: () => Navigator.of(context).pop(),
              onLogPastMunros: _logPastMunros,
            ),
          YearInReviewStatus.loaded when yearInReview != null => _buildLoaded(yearInReview, firstName),
          _ => LoadingWidget(text: null, color: context.colors.yearInReviewAccent),
        },
      ),
    );
  }
}
