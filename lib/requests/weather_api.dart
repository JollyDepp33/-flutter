import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

class WeatherApi {
  WeatherApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<Weather> load(String city, String apiKey) async {
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': city.trim(),
      'appid': apiKey.trim(),
      'units': 'metric',
      'lang': 'ru',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 401) {
      throw Exception('Неверный или ещё не активированный API ключ');
    }
    if (response.statusCode == 404) {
      throw Exception('Город не найден');
    }
    if (response.statusCode != 200) {
      throw Exception('Ошибка сервера: ${response.statusCode}');
    }
    return Weather.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  void close() => _client.close();
}
