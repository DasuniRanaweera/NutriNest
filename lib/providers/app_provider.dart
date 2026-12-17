
import 'package:material_ui/material_ui.dart';

class AppProvider extends ChangeNotifier {
  // Store the currently selected navigation index.
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  // Update the selected navigation screen.
  void changeSelectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  // Store the current theme preference.
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  // Switch between light and dark mode.
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}
