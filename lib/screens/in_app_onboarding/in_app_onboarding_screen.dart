import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/onboarding/screens/munro_question_screen.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class InAppOnboardingScreenArgs {
  final String userId;
  final String? gateSource;

  InAppOnboardingScreenArgs({required this.userId, this.gateSource});
}

class InAppOnboardingScreen extends StatefulWidget {
  final InAppOnboardingScreenArgs args;
  static const String route = '/in_app_onboarding';

  const InAppOnboardingScreen({super.key, required this.args});

  @override
  State<InAppOnboardingScreen> createState() => _InAppOnboardingState();
}

class _InAppOnboardingState extends State<InAppOnboardingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InAppOnboardingState>().init(widget.args.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final inAppOnboardingState = context.watch<InAppOnboardingState>();

    // Gate UI while loading
    if (inAppOnboardingState.status == InAppOnboardingStatus.loading ||
        inAppOnboardingState.status == InAppOnboardingStatus.initial) {
      return const Scaffold(body: LoadingWidget());
    }

    return const PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: MunroQuestionScreen(source: AnalyticsSource.inAppOnboarding),
      ),
    );
  }
}
