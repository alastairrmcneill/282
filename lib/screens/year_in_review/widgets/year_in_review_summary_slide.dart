import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_share_helper.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_summary_card.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewSummarySlide extends StatefulWidget {
  final YearInReview review;
  final String? displayName;

  const YearInReviewSummarySlide({
    super.key,
    required this.review,
    this.displayName,
  });

  @override
  State<YearInReviewSummarySlide> createState() => _YearInReviewSummarySlideState();
}

class _YearInReviewSummarySlideState extends State<YearInReviewSummarySlide> {
  final GlobalKey _cardKey = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);

    final yearInReviewState = context.read<YearInReviewState>();
    final shareState = context.read<ShareState>();
    final logger = context.read<Logger>();

    try {
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final link = await shareState.createAppLink();
      await YearInReviewShareHelper.shareBoundary(boundary: boundary, year: widget.review.year, link: link);
      yearInReviewState.trackShared();
    } catch (error, stackTrace) {
      logger.error(error.toString(), stackTrace: stackTrace);
      if (mounted) showSnackBar(context, 'Sorry, we couldn\'t share your Year in Review.');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'That\'s a wrap on ${widget.review.year}',
                      style: textTheme.headlineMedium?.copyWith(color: context.colors.storyText),
                    ),
                    const SizedBox(height: 16),
                    RepaintBoundary(
                      key: _cardKey,
                      child: YearInReviewSummaryCard(review: widget.review, displayName: widget.displayName),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            onPressed: _sharing ? null : _share,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(PhosphorIconsBold.shareNetwork, size: 18),
                const SizedBox(width: 8),
                Text(_sharing ? 'Preparing...' : 'Share my year'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
