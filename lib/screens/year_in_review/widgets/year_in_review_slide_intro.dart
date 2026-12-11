import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/widgets/widgets.dart';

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

  static const List<Offset> _backRidge = [
    Offset(0, 150),
    Offset(60, 95),
    Offset(95, 120),
    Offset(150, 55),
    Offset(200, 110),
    Offset(240, 80),
    Offset(300, 135),
    Offset(340, 100),
    Offset(390, 130),
  ];

  static const List<Offset> _frontRidge = [
    Offset(0, 185),
    Offset(45, 150),
    Offset(100, 175),
    Offset(170, 120),
    Offset(230, 165),
    Offset(280, 140),
    Offset(330, 170),
    Offset(390, 150),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: YearInReviewIntroWaves()),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: YearInReviewEntrance(
            delay: Duration.zero,
            offset: const Offset(0, 0.4),
            child: YearInReviewRidge(
              points: _backRidge,
              artboardWidth: 390,
              artboardHeight: 220,
              color: context.colors.yearInReviewAccentFaint,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: YearInReviewEntrance(
            delay: const Duration(milliseconds: 150),
            offset: const Offset(0, 0.4),
            child: YearInReviewRidge(
              points: _frontRidge,
              artboardWidth: 390,
              artboardHeight: 220,
              color: context.colors.yearInReviewShadow,
            ),
          ),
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
          child: YearInReviewEntrance(
            delay: const Duration(milliseconds: 1200),
            child: YearInReviewTapToContinue(onContinue: onContinue),
          ),
        ),
      ],
    );
  }
}
