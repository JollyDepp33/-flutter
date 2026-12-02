import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/models/temperature_converter.dart';
import 'package:my_app/requests/weather_api.dart';

void main() {
  test('конвертирует температуры в обе стороны', () {
    expect(convertTemperature(0, fromCelsius: true), 32);
    expect(convertTemperature(212, fromCelsius: false), 100);
    expect(
      () => convertTemperature(-274, fromCelsius: true),
      throwsArgumentError,
    );
  });

  test('запрашивает погоду в градусах Цельсия и разбирает ответ', () async {
    final api = WeatherApi(
      client: MockClient((request) async {
        expect(request.url.queryParameters['q'], 'Чита');
        expect(request.url.queryParameters['units'], 'metric');
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'name': 'Чита',
              'main': {'temp': -10.5, 'feels_like': -15.0, 'humidity': 75},
              'wind': {'speed': 3.2},
              'weather': [
                {'description': 'ясно'},
              ],
            }),
          ),
          200,
        );
      }),
    );
    final weather = await api.load('Чита', 'test-key');
    expect(weather.celsius, -10.5);
    expect(weather.city, 'Чита');
    api.close();
  });

  test('сообщает об отсутствии города', () async {
    final api = WeatherApi(
      client: MockClient((_) async => http.Response('', 404)),
    );
    expect(api.load('unknown', 'key'), throwsException);
    api.close();
  });
}
