import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/onboarding/screens/munro_question_screen.dart';
import 'package:two_eight_two/screens/screens.dart';

class OnboardingScreen extends StatefulWidget {
  static const String route = '/onboarding';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnboardingState>().init();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    final state = context.read<OnboardingState>();
    if (!state.isLastPage) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _onNo() async {
    final onboardingState = context.read<OnboardingState>();
    await context.read<AuthState>().discardGuest();
    await onboardingState.markOnboardingCompleted(branch: 'no');
    // RootGate rebuilds automatically when hasCompletedOnboarding changes
  }

  Future<void> _onYes() async {
    if (mounted) {
      Navigator.pushNamed(context, OnboardingBulkLogScreen.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<OnboardingState>();

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: state.goToPage,
        children: [
          OnboardingWelcomeScreen(onNext: _nextPage),
          MunroQuestionScreen(onNo: _onNo, onYes: _onYes, source: AnalyticsSource.firstRunOnboarding),
        ],
      ),
    );
  }
}
