import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the user's theme choices (light / dark / system, and accent colour)
/// and saves them so the app reopens looking the same.
class ThemeController extends ChangeNotifier {
  static const _modeKey = 'theme_mode';
  static const _seedKey = 'theme_seed';

  /// Accent colours the user can pick from.
  static const seeds = <Color>[
    Color(0xFF6750A4), // violet
    Color(0xFF0B6E4F), // green
    Color(0xFF1565C0), // blue
    Color(0xFFD84315), // orange
    Color(0xFFC2185B), // pink
  ];

  ThemeMode _mode = ThemeMode.system;
  Color _seed = seeds.first;

  ThemeMode get mode => _mode;
  Color get seed => _seed;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt(_modeKey);
    if (modeIndex != null && modeIndex < ThemeMode.values.length) {
      _mode = ThemeMode.values[modeIndex];
    }
    final seedValue = prefs.getInt(_seedKey);
    if (seedValue != null) _seed = Color(seedValue);
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_modeKey, mode.index);
  }

  Future<void> setSeed(Color seed) async {
    if (seed == _seed) return;
    _seed = seed;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_seedKey, seed.toARGB32());
  }
}
