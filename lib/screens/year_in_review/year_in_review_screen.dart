import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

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

class _YearInReviewScreenState extends State<YearInReviewScreen> {
  PageController _pageController = PageController();
  int currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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
        onContinue: () {
          _pageController.animateToPage(
            currentIndex + 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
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
        onWatchAgain: () {
          _pageController.animateToPage(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
      ),
    ];
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.dark.yearInReviewGradientStart,
              AppColors.dark.yearInReviewGradientEnd,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              YearInReviewTopBar(
                index: currentIndex,
                slideCount: slides.length,
                onClose: () {
                  Navigator.of(context).pop();
                },
                onItemTapped: (index) {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTapUp: (details) {
                    bool rightSide = details.localPosition.dx > MediaQuery.of(context).size.width * 0.3;
                    if (currentIndex == 0 && !rightSide) return;
                    if (currentIndex == slides.length - 1 && rightSide) return;

                    _pageController.animateToPage(
                      rightSide ? currentIndex + 1 : currentIndex - 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: slides.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) => slides[index],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
