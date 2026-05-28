import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clima_model.dart';

class FirebaseService {

  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  Future<void> saveWeather(
      WeatherModel weather) async {

    await _db.collection('weather').add({

      'city': weather.city,

      'temperature':
          weather.temperature,

      'humidity':
          weather.humidity,

      'precipitation':
          weather.precipitation,

      'description':
          weather.description,

      'timestamp':
          FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getHistory() {

    return _db
        .collection('weather')
        .orderBy(
          'timestamp',
          descending: true,
        )
        .snapshots();
  }
}