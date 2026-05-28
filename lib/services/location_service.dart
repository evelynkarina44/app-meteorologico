import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationServiceException implements Exception {
  final String message;

  LocationServiceException(this.message);

  @override
  String toString() => message;
}

class LocationService {
  Future<void> _ensureServiceEnabled() async {
    final bool enabled =
        await Geolocator.isLocationServiceEnabled();

    if (!enabled) {
      throw LocationServiceException(
          'Ative o serviço de localização do dispositivo.');
    }
  }

  Future<void> _ensurePermission() async {
    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw LocationServiceException(
          'Permissão de localização negada.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationServiceException(
          'Permissão negada permanentemente. Habilite nas configurações.');
    }
  }

  Future<String> getCurrentCity() async {
    final position = await getCurrentPosition();
    return getCityFromCoordinates(
      position.latitude,
      position.longitude,
    );
  }

  Future<String> getCityFromCoordinates(
      double latitude,
      double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) {
        throw LocationServiceException(
            'Não foi possível encontrar a cidade.');
      }

      return placemarks.first.locality ??
          'Cidade desconhecida';
    } catch (e) {
      throw LocationServiceException(
          'Não foi possível resolver o endereço.');
    }
  }

  Future<Location> getLocationFromCity(
      String city) async {
    try {
      List<Location> locations =
          await locationFromAddress(city);

      if (locations.isEmpty) {
        throw LocationServiceException(
            'Localização não encontrada para: $city');
      }

      return locations.first;
    } catch (e) {
      throw LocationServiceException(
          'Erro ao geocodificar "$city": ${e.toString()}');
    }
  }

  Future<Position> getCurrentPosition() async {
    await _ensureServiceEnabled();
    await _ensurePermission();

    return await Geolocator.getCurrentPosition();
  }
}
