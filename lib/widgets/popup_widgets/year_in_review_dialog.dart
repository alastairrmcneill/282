import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewDialog extends StatelessWidget {
  final int year;

  const YearInReviewDialog({super.key, required this.year});

  static const List<Offset> _ridge = [
    Offset(0, 115),
    Offset(51, 75),
    Offset(89, 98),
    Offset(144, 45),
    Offset(188, 90),
    Offset(229, 64),
    Offset(280, 106),
    Offset(342, 80),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Dialog(
      backgroundColor: colors.yearInReviewGradientEnd,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      clipBehavior: Clip.antiAlias,
      elevation: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.yearInReviewGradientStart, colors.yearInReviewGradientEnd],
          ),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: colors.yearInReviewText),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 160,
                child: YearInReviewRidge(
                  points: _ridge,
                  artboardWidth: 342,
                  artboardHeight: 160,
                  color: colors.yearInReviewAccentFaint,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'YEAR IN REVIEW',
                      style: AppTextStyles.yearInReviewEyebrow.copyWith(color: colors.yearInReviewAccent),
                    ),
                    Text('$year', style: AppTextStyles.yearInReviewDisplay),
                    const SizedBox(height: 16),
                    Text('Your year on the hills is ready', style: AppTextStyles.yearInReviewHeadline),
                    const SizedBox(height: 8),
                    Text(
                      'Your summits, biggest days and favourite areas from $year, all in one place.',
                      style: AppTextStyles.yearInReviewBody.copyWith(color: colors.yearInReviewTextMuted),
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      height: 56,
                      backgroundColor: colors.yearInReviewAccent,
                      foregroundColor: colors.yearInReviewDeep,
                      child: const Text('See my year'),
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 48,
                      child: TextButton(
                        onPressed: () {
                          context.read<AppHaptics>().success();
                          Navigator.of(context).pop(false);
                        },
                        style: TextButton.styleFrom(foregroundColor: colors.yearInReviewTextMuted),
                        child: const Text('Maybe later'),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: IconButton(
                  onPressed: () {
                    context.read<AppHaptics>().success();
                    Navigator.of(context).pop(false);
                  },
                  tooltip: 'Close',
                  iconSize: 20,
                  color: colors.yearInReviewText,
                  icon: const Icon(PhosphorIconsBold.x),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
