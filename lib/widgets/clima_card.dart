import 'package:flutter/material.dart';

import '../models/clima_model.dart';

class WeatherCard
    extends StatelessWidget {

  final WeatherModel weather;
  final double? displayTemperature;
  final String temperatureUnitLabel;

  const WeatherCard({
    super.key,
    required this.weather,
    this.displayTemperature,
    this.temperatureUnitLabel = '°C',
  });

  @override
  Widget build(BuildContext context) {
    final double temperature =
        displayTemperature ?? weather.temperature;
    final String temperatureText =
        temperature.toStringAsFixed(1);

    return Card(

      elevation: 5,

      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(16),
      ),

      child: Padding(

        padding:
            const EdgeInsets.all(20),

        child: Column(

          children: [

            Text(
              weather.city,

              style: const TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Semantics(
              label:
                  'Temperatura atual',

              child: Text(
                '$temperatureText $temperatureUnitLabel',

                style: const TextStyle(
                  fontSize: 22,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Umidade: ${weather.humidity}%',
            ),

            Text(
              'Precipitação: ${weather.precipitation} mm',
            ),

            Text(weather.description),
          ],
        ),
      ),
    );
  }
}
