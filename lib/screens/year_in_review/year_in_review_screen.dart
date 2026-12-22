import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewScreenArgs {
  final int year;
  final String source;
  YearInReviewScreenArgs({required this.year, required this.source});
}

class YearInReviewScreen extends StatefulWidget {
  static const String route = '/year-in-review';
  final String source;
  const YearInReviewScreen({super.key, required this.source});

  @override
  State<YearInReviewScreen> createState() => _YearInReviewScreenState();
}

class _YearInReviewScreenState extends State<YearInReviewScreen> with SingleTickerProviderStateMixin {
  static const Duration _slideDuration = Duration(seconds: 6);

  final PageController _pageController = PageController();
  late final AnimationController _timer = AnimationController(vsync: this, duration: _slideDuration);
  late final YearInReviewState _state;
  late final Analytics _analytics;
  int currentIndex = 0;
  List<YearInReviewSlide> _slideIds = [];
  bool _timerStarted = false;
  int? _navigationTarget;
  DateTime _slideShownAt = DateTime.now();
  String _closeMethod = AnalyticsNavigation.systemBack;

  @override
  void initState() {
    super.initState();
    _state = context.read<YearInReviewState>();
    _analytics = context.read<Analytics>();
    _analytics.track(
      AnalyticsEvent.yearInReviewOpened,
      props: {AnalyticsProp.year: _state.year, AnalyticsProp.source: widget.source},
    );
    _timer.addStatusListener((status) {
      if (status == AnimationStatus.completed && currentIndex < _slideIds.length - 1) {
        _goToPage(currentIndex + 1, AnalyticsNavigation.autoAdvance);
      }
    });
  }

  @override
  void dispose() {
    if (_slideIds.isNotEmpty) _trackSlideViewed(_closeMethod);
    _analytics.track(
      AnalyticsEvent.yearInReviewClosed,
      props: {
        ..._analyticsProps,
        AnalyticsProp.source: widget.source,
        AnalyticsProp.status: _state.status.name,
        AnalyticsProp.method: _closeMethod,
        if (_slideIds.isNotEmpty) ...{
          AnalyticsProp.stepName: _slideIds[currentIndex].name,
          AnalyticsProp.stepNumber: currentIndex + 1,
          AnalyticsProp.slideCount: _slideIds.length,
        },
      },
    );
    _timer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index, String method) {
    _trackSlideViewed(method);
    _navigationTarget = index;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    if (_navigationTarget == null) {
      _trackSlideViewed(index > currentIndex ? AnalyticsNavigation.swipeForward : AnalyticsNavigation.swipeBack);
    }
    // Jumping several slides via the progress bar passes through the slides in between
    if (_navigationTarget == null || index == _navigationTarget) {
      _navigationTarget = null;
      _slideShownAt = DateTime.now();
    }

    setState(() {
      currentIndex = index;
    });
    _restartTimer();
  }

  // Sent as the user leaves a slide, so it carries how long they spent on it and how they moved on
  void _trackSlideViewed(String method) {
    _analytics.track(
      AnalyticsEvent.yearInReviewSlideViewed,
      props: {
        ..._analyticsProps,
        AnalyticsProp.stepName: _slideIds[currentIndex].name,
        AnalyticsProp.stepNumber: currentIndex + 1,
        AnalyticsProp.slideCount: _slideIds.length,
        AnalyticsProp.method: method,
        AnalyticsProp.durationMs: DateTime.now().difference(_slideShownAt).inMilliseconds,
      },
    );
  }

  Map<String, Object?> get _analyticsProps {
    final yearInReview = _state.yearInReview;
    return {
      AnalyticsProp.year: _state.year,
      if (yearInReview != null) ...yearInReview.toJson(),
    };
  }

  void _close() {
    _closeMethod = AnalyticsNavigation.closeButton;
    Navigator.of(context).pop();
  }

  void _restartTimer() {
    if (currentIndex >= _slideIds.length - 1) {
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
                onClose: _close,
                onItemTapped: (index) => _goToPage(index, AnalyticsNavigation.progressBar),
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapUp: (details) {
                  bool rightSide = details.localPosition.dx > MediaQuery.of(context).size.width * 0.3;
                  if (currentIndex == 0 && !rightSide) return;
                  if (currentIndex == slides.length - 1 && rightSide) return;

                  _goToPage(
                    rightSide ? currentIndex + 1 : currentIndex - 1,
                    rightSide ? AnalyticsNavigation.tapForward : AnalyticsNavigation.tapBack,
                  );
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
                    context.read<AppHaptics>().selection();

                    _onPageChanged(index);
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
              onPressed: _close,
              child: Text('Exit'),
            ),
          )
        ],
      ),
    );
  }

  List<(YearInReviewSlide, Widget)> _buildSlides(YearInReview yearInReview, String firstName) {
    return [
      (
        YearInReviewSlide.intro,
        YearInReviewSlideIntro(
          name: firstName,
          year: yearInReview.year,
          onContinue: () => _goToPage(currentIndex + 1, AnalyticsNavigation.tapToContinue),
        ),
      ),
      (YearInReviewSlide.summits, YearInReviewSlideSummits(yearInReview: yearInReview)),
      (YearInReviewSlide.height, YearInReviewSlideHeight(yearInReview: yearInReview)),
      (YearInReviewSlide.months, YearInReviewSlideMonths(yearInReview: yearInReview)),
      (YearInReviewSlide.areas, YearInReviewSlideAreas(yearInReview: yearInReview)),
      (YearInReviewSlide.highlights, YearInReviewSlideHighlights(yearInReview: yearInReview)),
      if (yearInReview.annualGoal != null && yearInReview.annualGoal! > 0)
        (YearInReviewSlide.challenge, YearInReviewSlideChallenge(yearInReview: yearInReview)),
      (YearInReviewSlide.community, YearInReviewSlideCommunity(yearInReview: yearInReview)),
      (
        YearInReviewSlide.summary,
        YearInReviewSlideSummary(
          yearInReview: yearInReview,
          onWatchAgain: () => _goToPage(0, AnalyticsNavigation.watchAgain),
        ),
      ),
    ];
  }

  Widget _buildLoaded(YearInReview yearInReview, String firstName) {
    final slides = _buildSlides(yearInReview, firstName);
    _slideIds = slides.map((slide) => slide.$1).toList();
    if (!_timerStarted) {
      _timerStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _slideShownAt = DateTime.now();
        _restartTimer();
      });
    }
    return _buildPageView(slides.map((slide) => slide.$2).toList());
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
              onClose: _close,
              onLogPastMunros: _logPastMunros,
            ),
          YearInReviewStatus.loaded when yearInReview != null => _buildLoaded(yearInReview, firstName),
          _ => LoadingWidget(text: null, color: context.colors.yearInReviewAccent),
        },
      ),
    );
  }
}
