import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_primary_button.dart';

class YearInReviewErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const YearInReviewErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: context.colors.storyText),
          ),
          const SizedBox(height: 24),
          YearInReviewPrimaryButton(onPressed: onRetry, label: 'Try again'),
        ],
      ),
    );
  }
}
