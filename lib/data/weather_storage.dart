import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather.dart';

class WeatherStorage {
  static const _historyKey = 'weather_history';
  static const _calculationsKey = 'temperature_calculations';
  static const _apiKey = 'open_weather_api_key';

  Future<String> loadApiKey() async =>
      (await SharedPreferences.getInstance()).getString(_apiKey) ?? '';

  Future<void> saveApiKey(String key) async =>
      (await SharedPreferences.getInstance()).setString(_apiKey, key.trim());

  Future<List<Weather>> loadHistory() async {
    final values =
        (await SharedPreferences.getInstance()).getStringList(_historyKey) ??
        [];
    return values
        .map(
          (value) =>
              Weather.fromStoredJson(jsonDecode(value) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<String>> loadCalculations() async =>
      (await SharedPreferences.getInstance()).getStringList(_calculationsKey) ??
      [];

  Future<void> addWeather(Weather weather) async {
    final prefs = await SharedPreferences.getInstance();
    final values = prefs.getStringList(_historyKey) ?? [];
    values.insert(0, jsonEncode(weather.toJson()));
    if (!await prefs.setStringList(_historyKey, values.take(20).toList())) {
      throw StateError('Не удалось сохранить историю погоды');
    }
  }

  Future<void> addCalculation(String calculation) async {
    final prefs = await SharedPreferences.getInstance();
    final values = prefs.getStringList(_calculationsKey) ?? [];
    values.insert(0, calculation);
    if (!await prefs.setStringList(
      _calculationsKey,
      values.take(20).toList(),
    )) {
      throw StateError('Не удалось сохранить историю расчётов');
    }
  }
}
