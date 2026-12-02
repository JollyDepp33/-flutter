import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/requests/cat_api.dart';

void main() {
  test('запрашивает 10 изображений и разбирает ответ', () async {
    final api = CatApi(
      client: MockClient((request) async {
        expect(request.url.queryParameters['limit'], '10');
        return http.Response(
          jsonEncode(
            List.generate(
              10,
              (i) => {
                'id': '$i',
                'url': 'https://example.com/$i.jpg',
                'width': 640,
                'height': 480,
              },
            ),
          ),
          200,
        );
      }),
    );
    final photos = await api.loadPhotos();
    expect(photos, hasLength(10));
    expect(photos.first.width, 640);
    api.close();
  });

  test('показывает ошибку сервера', () async {
    final api = CatApi(client: MockClient((_) async => http.Response('', 503)));
    expect(api.loadPhotos(), throwsException);
    api.close();
  });
}
