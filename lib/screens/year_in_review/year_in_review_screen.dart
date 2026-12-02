import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_slide_durations.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewScreenArgs {
  final int year;
  YearInReviewScreenArgs({required this.year});
}

class YearInReviewScreen extends StatefulWidget {
  static const String route = '/year_in_review';
  final int year;

  const YearInReviewScreen({super.key, required this.year});

  @override
  State<YearInReviewScreen> createState() => _YearInReviewScreenState();
}

class _YearInReviewScreenState extends State<YearInReviewScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final PageController _pageController = PageController();
  late final AnimationController _timer = AnimationController(vsync: this)..addStatusListener(_onTimerStatus);
  late final YearInReviewState _state = context.read<YearInReviewState>();

  // Slide the timer is currently running for; null until the review has loaded.
  int? _timedIndex;
  bool _held = false;
  bool _autoAdvance = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state.addListener(_syncTimer);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncTimer());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Screen reader users move through slides themselves; content shouldn't move under them.
    _autoAdvance = !MediaQuery.accessibleNavigationOf(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.removeListener(_syncTimer);
    _timer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    lifecycle == AppLifecycleState.resumed ? _resume() : _timer.stop();
  }

  bool get _timerEnabled => _autoAdvance && _state.slides.length > 1;

  void _syncTimer() {
    if (!mounted) return;
    if (_state.status != YearInReviewStatus.loaded) {
      _timedIndex = null;
      _timer.stop();
      return;
    }

    final index = _state.currentSlideIndex;
    if (index == _timedIndex) return;
    _timedIndex = index;

    if (!_timerEnabled) {
      _timer.value = 1;
      return;
    }
    _timer.duration = YearInReviewSlideDurations.of(_state.slides[index]);
    _timer.value = 0;
    _resume();
  }

  void _onTimerStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _timerEnabled) _goTo(_state.currentSlideIndex + 1);
  }

  void _pause() {
    _held = true;
    _timer.stop();
  }

  void _resume() {
    _held = false;
    if (_timerEnabled && !_timer.isCompleted) _timer.forward();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _state.slides.length || !_pageController.hasClients) return;
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  void _back() {
    if (_state.currentSlideIndex == 0) {
      _timer.value = 0;
      if (!_held) _resume();
      return;
    }
    _goTo(_state.currentSlideIndex - 1);
  }

  void _forward() => _goTo(_state.currentSlideIndex + 1);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<YearInReviewState>();
    final slides = state.slides;

    return Scaffold(
      backgroundColor: context.colors.storyBackgroundEnd,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [context.colors.storyBackgroundStart, context.colors.storyBackgroundEnd],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              YearInReviewTopBar(
                slideCount: slides.length,
                currentIndex: state.currentSlideIndex,
                progress: _timer,
                onClose: () => Navigator.of(context).pop(),
              ),
              Expanded(child: _buildBody(context, state, slides)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, YearInReviewState state, List<YearInReviewSlide> slides) {
    switch (state.status) {
      case YearInReviewStatus.initial:
      case YearInReviewStatus.loading:
        return LoadingWidget(text: '', color: context.colors.storyText, size: 64);
      case YearInReviewStatus.error:
        return YearInReviewErrorView(
          message: state.error.message,
          onRetry: () => state.load(year: widget.year),
        );
      case YearInReviewStatus.loaded:
        return YearInReviewStoryGestures(
          onBack: _back,
          onForward: _forward,
          onHoldStart: _pause,
          onHoldEnd: _resume,
          child: PageView.builder(
            controller: _pageController,
            itemCount: slides.length,
            onPageChanged: (index) => state.setCurrentSlideIndex = index,
            itemBuilder: (context, index) => YearInReviewSlideView(slide: slides[index]),
          ),
        );
    }
  }
}
