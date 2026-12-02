import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cat_photo.dart';

class CatApi {
  CatApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<List<CatPhoto>> loadPhotos() async {
    final uri = Uri.https('api.thecatapi.com', '/v1/images/search', {
      'limit': '10',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Сервер вернул код ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    final photos = data
        .map((item) => CatPhoto.fromJson(item as Map<String, dynamic>))
        .toList();
    if (photos.isEmpty) throw Exception('Сервер не вернул изображения');
    return photos;
  }

  void close() => _client.close();
}
