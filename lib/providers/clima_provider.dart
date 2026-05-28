import 'package:flutter/material.dart';

import '../models/clima_model.dart';

import '../services/clima_service.dart';

class WeatherProvider
    extends ChangeNotifier {

  final WeatherService _service =
      WeatherService();

  WeatherModel? weather;

  bool loading = false;

  Future<void> getWeather(
      String city) async {

    loading = true;
    weather = null;

    notifyListeners();

    try {

      weather =
          await _service.fetchWeather(
              city);

    } catch (e) {

      debugPrint(e.toString());
    }

    loading = false;

    notifyListeners();
  }

  Future<void> getWeatherByCoordinates(
      double latitude,
      double longitude) async {

    loading = true;
    weather = null;

    notifyListeners();

    try {

      weather =
          await _service
              .fetchWeatherByCoordinates(
        latitude,
        longitude,
      );

    } catch (e) {

      debugPrint(e.toString());
    }

    loading = false;

    notifyListeners();
  }
}
