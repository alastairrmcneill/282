import 'dart:async';

import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatelessWidget {
  static const String route = '/splash';
  static const String _backgroundAsset = 'assets/images/login_background1.png';
  static const String _logoAsset = 'assets/icons/splash_logo.png';
  const SplashScreen({super.key});

  static Future<void> preload() {
    return Future.wait([_backgroundAsset, _logoAsset].map(_resolve));
  }

  static Future<void> _resolve(String asset) {
    final completer = Completer<void>();
    final stream = AssetImage(asset).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (_, _) {
        stream.removeListener(listener);
        completer.complete();
      },
      onError: (_, _) {
        stream.removeListener(listener);
        completer.complete();
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Must match the native launch screen, which stretches the background
          Image.asset(_backgroundAsset, fit: BoxFit.fill),
          Center(
            child: SizedBox(
              width: 256,
              height: 256,
              child: Image.asset(_logoAsset),
            ),
          ),
        ],
      ),
    );
  }
}
