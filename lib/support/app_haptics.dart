import 'package:two_eight_two/screens/notifiers.dart';
import 'package:flutter/services.dart';

class AppHaptics {
  final SettingsState settingsState;
  AppHaptics({required this.settingsState});

  bool get _on => settingsState.hapticsEnabled;

  void selection() {
    if (_on) HapticFeedback.selectionClick();
  }

  void light() {
    if (_on) HapticFeedback.lightImpact();
  }

  void medium() {
    if (_on) HapticFeedback.mediumImpact();
  }

  void heavy() {
    if (_on) HapticFeedback.heavyImpact();
  }

  void success() {
    if (_on) HapticFeedback.successNotification();
  }

  void warning() {
    if (_on) HapticFeedback.warningNotification();
  }

  void error() {
    if (_on) HapticFeedback.errorNotification();
  }
}
