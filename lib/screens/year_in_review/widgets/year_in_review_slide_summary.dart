import 'package:two_eight_two/support/app_haptics.dart';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewSlideSummary extends StatefulWidget {
  final YearInReview yearInReview;
  final Function() onWatchAgain;
  const YearInReviewSlideSummary({
    super.key,
    required this.yearInReview,
    required this.onWatchAgain,
  });

  @override
  State<YearInReviewSlideSummary> createState() => _YearInReviewSlideSummaryState();
}

class _YearInReviewSlideSummaryState extends State<YearInReviewSlideSummary> {
  final GlobalKey _cardKey = GlobalKey();
  bool _sharing = false;

  void _trackShared(Analytics analytics, String status) {
    analytics.track(
      AnalyticsEvent.yearInReviewShared,
      props: widget.yearInReview.toJson(),
    );
  }

  void share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    int year = widget.yearInReview.year;
    final analytics = context.read<Analytics>();

    try {
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ImageByteFormat.png);
        if (byteData == null) throw StateError('Could not encode Year in Review image');
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/282_year_in_review_$year.png');
        await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

        if (mounted) {
          final link = await context.read<ShareState>().createYearInReviewLink(year: year);
          final text = link == null ? 'My $year in the hills with 282' : 'My $year in the hills with 282 - $link';
          final result = await SharePlus.instance.share(
            ShareParams(
              files: [XFile(file.path, mimeType: 'image/png')],
              text: text,
            ),
          );
          _trackShared(analytics, result.status.name);
        }
      }
    } catch (error, stackTrace) {
      _trackShared(analytics, AnalyticsShareStatus.failed);
      if (!mounted) return;
      context.read<Logger>().error('Error sharing Year in Review', error: error, stackTrace: stackTrace);
      showSnackBar(context, 'Error sharing Year in Review');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(
        children: [
          YearInReviewEntrance(
            child: Text(
              'That\'s a wrap on ${widget.yearInReview.year}',
              textAlign: TextAlign.center,
              style: AppTextStyles.yearInReviewHeadline,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: YearInReviewEntrance(
                delay: const Duration(milliseconds: 150),
                offset: const Offset(0, 0.08),
                child: RepaintBoundary(
                  key: _cardKey,
                  child: YearInReviewSummaryCard(yearInReview: widget.yearInReview),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          YearInReviewEntrance(
            delay: const Duration(milliseconds: 900),
            child: PrimaryButton(
              onPressed: _sharing ? null : share,
              foregroundColor: context.colors.yearInReviewDeep,
              backgroundColor: context.colors.yearInReviewAccent,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10,
                children: [
                  const Icon(PhosphorIconsBold.shareNetwork, size: 20),
                  const Text('Share my year'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              context.read<AppHaptics>().success();
              widget.onWatchAgain();
            },
            style: TextButton.styleFrom(foregroundColor: context.colors.yearInReviewText),
            child: const Text('Watch again'),
          ),
        ],
      ),
    );
  }
}
