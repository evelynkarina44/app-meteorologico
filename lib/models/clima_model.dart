class WeatherModel {

  final String city;
  final double temperature;
  final int humidity;
  final double precipitation;
  final String description;
  final double? latitude;
  final double? longitude;

  WeatherModel({
    required this.city,
    required this.temperature,
    required this.humidity,
    required this.precipitation,
    required this.description,
    this.latitude,
    this.longitude,
  });

  factory WeatherModel.fromMap(
      Map<String, dynamic> map) {

    return WeatherModel(
      city: map['city'] ?? '',
      temperature:
          (map['temperature'] ?? 0).toDouble(),
      humidity: map['humidity'] ?? 0,
      precipitation:
          (map['precipitation'] ?? 0)
              .toDouble(),
      description:
          map['description'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {

    return {
      'city': city,
      'temperature': temperature,
      'humidity': humidity,
      'precipitation': precipitation,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}