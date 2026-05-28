import 'dart:convert';

import 'package:http/http.dart'
    as http;

import '../models/clima_model.dart';

class WeatherService {

  static const String _apiKey =
      '45c971fc18c4b03bc92b5018e1810bdc';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  double _extractPrecipitation(
      Map<String, dynamic> data) {
    final dynamic rain = data['rain'];
    final dynamic snow = data['snow'];

    double? value =
        _readPrecipitationValue(rain);
    value ??= _readPrecipitationValue(snow);

    return value ?? 0;
  }

  double? _asDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(
          value.replaceAll(',', '.'));
    }

    return null;
  }

  double? _readPrecipitationValue(
      dynamic source) {
    if (source is num || source is String) {
      return _asDouble(source);
    }

    if (source is! Map) {
      return null;
    }

    final dynamic oneHour = source['1h'];
    final dynamic threeHours = source['3h'];

    return _asDouble(oneHour) ??
        _asDouble(threeHours);
  }

  WeatherModel _mapToWeather(
      Map<String, dynamic> data) {
    final dynamic weatherList =
        data['weather'];
    String description = '';

    if (weatherList is List &&
        weatherList.isNotEmpty) {
      final dynamic item = weatherList.first;
      if (item is Map) {
        description =
            item['description'] ?? '';
      }
    }

    return WeatherModel(
      city: data['name'] ?? '',
      temperature:
          (data['main']['temp'] ?? 0)
              .toDouble(),
      humidity:
          data['main']['humidity'] ?? 0,
      precipitation:
          _extractPrecipitation(data),
      description: description,
      latitude: (data['coord']?['lat'] as num?)?.toDouble(),
      longitude: (data['coord']?['lon'] as num?)?.toDouble(),
    );
  }

  Future<WeatherModel> fetchWeather(
      String city) async {

    final url =
        '$_baseUrl?q=$city,BR&appid=$_apiKey&units=metric&lang=pt_br';

    final response =
        await http.get(Uri.parse(url));

    if (response.statusCode == 200) {

      final data =
          jsonDecode(response.body);

      return _mapToWeather(data);

    } else {

      throw Exception(
        'Erro API: ${response.body}',
      );
    }
  }

  Future<WeatherModel> fetchWeatherByCoordinates(
      double latitude,
      double longitude) async {
    final url =
        '$_baseUrl?lat=$latitude&lon=$longitude&appid=$_apiKey&units=metric&lang=pt_br';

    final response =
        await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data =
          jsonDecode(response.body);
      return _mapToWeather(data);
    }

    throw Exception(
      'Erro API: ${response.body}',
    );
  }
}
