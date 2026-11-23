import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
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

class _YearInReviewScreenState extends State<YearInReviewScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index, int slideCount) {
    if (index < 0 || index >= slideCount || !_pageController.hasClients) return;
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  void _onTapUp(TapUpDetails details, int currentIndex, int slideCount) {
    final width = MediaQuery.sizeOf(context).width;
    final isBack = details.globalPosition.dx < width * 0.3;
    _goTo(isBack ? currentIndex - 1 : currentIndex + 1, slideCount);
  }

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
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapUp: (details) => _onTapUp(details, state.currentSlideIndex, slides.length),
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
