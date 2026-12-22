import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/age_gate/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class AgeGateScreen extends StatefulWidget {
  final Widget child;
  const AgeGateScreen({super.key, required this.child});

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgeGateState>().checkAgeGate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AgeGateState>().status;

    return switch (status) {
      AgeGateStatus.allowed => widget.child,
      AgeGateStatus.restricted => const Scaffold(body: AgeRestrictedView()),
      AgeGateStatus.needsConfirmation => const Scaffold(body: AgeConfirmationPromptView()),
      AgeGateStatus.needsBirthdate => const Scaffold(body: BirthdatePromptView()),
      AgeGateStatus.checking => const Scaffold(body: LoadingWidget(text: null)),
    };
  }
}
