import 'package:material_ui/material_ui.dart';

class LayoutState extends ChangeNotifier {
  double _bottomNavBarHeight = 0;

  double get bottomNavBarHeight => _bottomNavBarHeight;

  set setBottomNavBarHeight(double bottomNavBarHeight) {
    _bottomNavBarHeight = bottomNavBarHeight;
    notifyListeners();
  }
}
