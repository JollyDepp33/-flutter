class CatPhoto {
  const CatPhoto({
    required this.id,
    required this.url,
    required this.width,
    required this.height,
  });

  final String id;
  final String url;
  final int width;
  final int height;

  factory CatPhoto.fromJson(Map<String, dynamic> json) {
    return CatPhoto(
      id: json['id'] as String,
      url: json['url'] as String,
      width: json['width'] as int,
      height: json['height'] as int,
    );
  }
}
