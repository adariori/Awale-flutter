import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_config.dart';
import '../services/sound_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._sound);

  final SoundService _sound;

  bool _soundEnabled = true;
  AiLevel _aiLevel = AiLevel.medium;

  bool get soundEnabled => _soundEnabled;
  AiLevel get aiLevel => _aiLevel;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool('soundEnabled') ?? true;
    final idx = prefs.getInt('aiLevel') ?? AiLevel.medium.index;
    _aiLevel = AiLevel.values[idx.clamp(0, AiLevel.values.length - 1)];
    _sound.enabled = _soundEnabled;
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    _sound.enabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', value);
  }

  Future<void> setAiLevel(AiLevel level) async {
    _aiLevel = level;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('aiLevel', level.index);
  }
}