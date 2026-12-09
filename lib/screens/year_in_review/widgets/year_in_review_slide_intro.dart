import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewSlideIntro extends StatelessWidget {
  final String name;
  final int year;
  final VoidCallback onContinue;
  const YearInReviewSlideIntro({
    super.key,
    required this.name,
    required this.year,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: YearInReviewIntroWaves()),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: YearInReviewIntroRidge(),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 120),
            child: YearInReviewIntroContent(name: name, year: year),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 44,
          child: YearInReviewTapToContinue(onContinue: onContinue),
        ),
      ],
    );
  }
}
