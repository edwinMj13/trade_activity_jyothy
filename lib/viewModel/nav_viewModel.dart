import 'package:flutter/cupertino.dart';

class NavViewModel extends ChangeNotifier {
  int index = 0;

  void changeIndex(int newIndex, {bool needRefresh = true}) {
    index = newIndex;
    if (needRefresh) notifyListeners();
  }

  bool isDrawerOpen = true;
  void toggleDrawer() {
    isDrawerOpen = !isDrawerOpen;
    notifyListeners();
  }
}
