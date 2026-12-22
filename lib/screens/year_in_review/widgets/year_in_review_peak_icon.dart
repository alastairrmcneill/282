import 'package:flutter/widgets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewPeakIcon extends StatelessWidget {
  final double fill;
  const YearInReviewPeakIcon({
    super.key,
    this.fill = 1,
  });

  static const double _size = 18;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: _size,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: fill,
              child: Icon(PhosphorIconsFill.mountains, size: _size, color: context.colors.yearInReviewAccent),
            ),
          ),
        ),
      ),
    );
  }
}
