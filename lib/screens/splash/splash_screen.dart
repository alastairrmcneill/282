import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatelessWidget {
  static const String route = '/splash';
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/login_background1.png', fit: BoxFit.cover),
          Center(
            child: SizedBox(
              width: 256,
              height: 256,
              child: Image.asset('assets/icons/app_icon_transparent.png'),
            ),
          ),
        ],
      ),
    );
  }
}
