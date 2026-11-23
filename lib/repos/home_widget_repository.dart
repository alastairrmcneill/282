import 'package:home_widget/home_widget.dart';
import 'package:two_eight_two/config/app_config.dart';

class HomeWidgetRepository {
  final AppEnvironment _environment;
  HomeWidgetRepository(this._environment);

  static const String completedKey = 'munros_completed';
  static const String totalKey = 'munros_total';
  static const String iOSName = 'MunroProgressWidget';
  // Fully qualified: the Kotlin package differs from the applicationId, so `androidName` wouldn't resolve.
  static const String qualifiedAndroidName = 'com.example.two_eight_two.MunroProgressWidgetProvider';

  // Must match the App Group on the Runner and MunroProgressWidget targets in Xcode.
  String get appGroupId => _environment == AppEnvironment.prod
      ? 'group.com.alastairrmcneill.TwoEightTwo'
      : 'group.com.alastairrmcneill.TwoEightTwo.dev';

  Future<void> saveProgress({required int completed, required int total}) async {
    await HomeWidget.saveWidgetData<int>(completedKey, completed, appGroupId: appGroupId);
    await HomeWidget.saveWidgetData<int>(totalKey, total, appGroupId: appGroupId);
    await _update();
  }

  Future<void> clear() async {
    await HomeWidget.saveWidgetData<int>(completedKey, null, appGroupId: appGroupId);
    await HomeWidget.saveWidgetData<int>(totalKey, null, appGroupId: appGroupId);
    await _update();
  }

  Future<void> _update() async {
    await HomeWidget.updateWidget(iOSName: iOSName, qualifiedAndroidName: qualifiedAndroidName);
  }
}
