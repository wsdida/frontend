// frontend/lib/providers/tab_provider.dart
import 'package:flutter/material.dart';

class TabProvider extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void switchToHome() {
    setCurrentIndex(0);
  }

  void switchToDiscover() {
    setCurrentIndex(1);
  }

  void switchToSubscriptions() {
    setCurrentIndex(2);
  }

  void switchToProfile() {
    setCurrentIndex(3);
  }
}