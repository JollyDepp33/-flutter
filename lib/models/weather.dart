class Weather {
  const Weather({
    required this.city,
    required this.description,
    required this.celsius,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.time,
  });

  final String city;
  final String description;
  final double celsius;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final DateTime time;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;
    final details =
        (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    return Weather(
      city: json['name'] as String,
      description: details['description'] as String,
      celsius: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: main['humidity'] as int,
      windSpeed: (wind['speed'] as num).toDouble(),
      time: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'city': city,
    'description': description,
    'celsius': celsius,
    'feelsLike': feelsLike,
    'humidity': humidity,
    'windSpeed': windSpeed,
    'time': time.toIso8601String(),
  };

  factory Weather.fromStoredJson(Map<String, dynamic> json) => Weather(
    city: json['city'] as String,
    description: json['description'] as String,
    celsius: (json['celsius'] as num).toDouble(),
    feelsLike: (json['feelsLike'] as num).toDouble(),
    humidity: json['humidity'] as int,
    windSpeed: (json['windSpeed'] as num).toDouble(),
    time: DateTime.parse(json['time'] as String),
  );
}
