import 'dart:convert';
import 'dart:developer';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class LocationService {
  Future<bool> requestPermission() async {
    if (kIsWeb) {
      return true;
    }

    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<Position?> getCurrentLocation() async {
    bool hasPermission = await requestPermission();
    if (!hasPermission) {
      return null;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    if (kIsWeb) {
      return await _getAddressFromGoogleAPI(latitude, longitude);
    }

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        String city =
            place.locality ??
            place.subLocality ??
            place.subAdministrativeArea ??
            place.administrativeArea ??
            '';
        String postalCode = place.postalCode ?? '';

        if (city.isEmpty && postalCode.isEmpty) {
          return 'Location unavailable';
        }

        if (postalCode.isNotEmpty && city.isNotEmpty) {
          return '$city $postalCode';
        } else if (city.isNotEmpty) {
          return city;
        } else {
          return 'Postal Code: $postalCode';
        }
      }
      return 'Location unavailable';
    } catch (e) {
      log('Error getting address: $e');

      return 'Location unavailable';
    }
  }

  Future<String?> _getAddressFromGoogleAPI(
    double latitude,
    double longitude,
  ) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$latitude&lon=$longitude',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'];

        if (address != null) {
          String city =
              address['city'] ??
              address['town'] ??
              address['village'] ??
              address['county'] ??
              address['state_district'] ??
              '';
          String postalCode = address['postcode'] ?? '';
          String state = address['state'] ?? '';

          if (city.isNotEmpty && postalCode.isNotEmpty) {
            return '$city $postalCode';
          } else if (city.isNotEmpty) {
            return city;
          } else if (state.isNotEmpty) {
            return state;
          } else if (postalCode.isNotEmpty) {
            return 'PIN: $postalCode';
          }
        }
      }

      return 'Location unavailable';
    } catch (e) {
      log('Error getting address from API: $e');
      return 'Location unavailable';
    }
  }

  Future<String?> getCurrentAddress() async {
    Position? position = await getCurrentLocation();
    if (position == null) {
      return null;
    }

    return await getAddressFromCoordinates(
      position.latitude,
      position.longitude,
    );
  }
}
