
import 'package:flutter/material.dart';

class ShowMiniPlayerProvider extends ChangeNotifier {
  bool _show = true;

  ShowMiniPlayerProvider();

  bool get show => _show;

  void setShow(bool show) {
    _show = show;
    notifyListeners();
  }

  void toggle() {
    _show = !_show;
    notifyListeners();
  }

  void showPlayer() {
    if (!_show) {
      _show = true;
      notifyListeners();
    }
  }

  void hidePlayer() {
    if (_show) {
      _show = false;
      notifyListeners();
    }
  }
}