import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart' as http;

// todo save these coordinates for offline usage!

const reverseGeocodeApiKey = GEOCODE_API_KEY;

enum WeatherType { cloudy, partlyCloudy, rainy, snowy, stormy, sunny, foggy }

WeatherType getTypeFromCode(int code) {
  return switch (code) {
    0 || 1 => WeatherType.sunny,
    2 => WeatherType.partlyCloudy,
    3 || 51 || 53 => WeatherType.cloudy,
    45 || 48 => WeatherType.foggy,
    (> 53 && < 68) || 80 || 81 || 82 => WeatherType.rainy,
    (>= 71 && < 78) || 85 || 86 => WeatherType.snowy,
    95 || 96 || 99 => WeatherType.stormy,
    _ => WeatherType.sunny, // TODO - Unknown type ?
  };
}

String getFileStringForWeather(WeatherType weatherType) {
  return switch (weatherType) {
    WeatherType.cloudy => 'cloudy',
    WeatherType.stormy => 'stormy',
    WeatherType.sunny => 'sunny',
    WeatherType.snowy => 'snowy',
    WeatherType.rainy => 'rainy',
    WeatherType.partlyCloudy => 'partlycloudy',
    WeatherType.foggy => 'foggy',
    WeatherType.rainy => 'rainy',
    _ => 'unknown',
  };
}

// TODO make this a singleton too I guess, but I dont think we need it on anything other than the home page so no big deal...
// once the app has started though, we should not query this a second time. Provider for whole app?
class Api {
  double? curLatitude;
  double? curLongitude;
  double? savedLatitude;
  double? savedLongitude;

  Api({
    required this.curLatitude,
    required this.curLongitude,
    this.savedLatitude,
    this.savedLongitude,
  });

  // TODO get device timezone ?
  Future<
    ({WeatherType weatherType, double curTemp, double maxTemp, double minTemp})?
  >
  getWeather() async {
    final params = {
      'latitude': curLatitude.toString(),
      'longitude': curLongitude.toString(),
      'daily': 'temperature_2m_max,temperature_2m_min',
      'current': 'temperature_2m,weather_code',
      'timezone': 'auto',
      'forecast_days': '1',
    };

    try {
      final url = Uri.https('api.open-meteo.com', '/v1/forecast', params);
      final response = await http.get(url);

      if (response.statusCode != 200) {
        return null;
      }

      final Map<String, dynamic> weatherData = jsonDecode(response.body);
      final current = weatherData['current'] as Map<String, dynamic>?;
      final daily = weatherData['daily'] as Map<String, dynamic>?;

      if (current == null || daily == null) {
        return null;
      }

      final double curTemp = (current['temperature_2m'] as num).toDouble();
      final int weatherCode = (current['weather_code'] as num).toInt();
      final double maxTemp =
          ((daily['temperature_2m_max'] as List).first as num).toDouble();
      final double minTemp =
          ((daily['temperature_2m_min'] as List).first as num).toDouble();

      return (
        weatherType: getTypeFromCode(weatherCode),
        curTemp: curTemp,
        maxTemp: maxTemp,
        minTemp: minTemp,
      );
    } catch (e) {
      return null;
    }
  }

  Future<(double?, double?)?> getCoordsFromString(String userString) async {
    try {
      final queryParams = {'key': reverseGeocodeApiKey};
      String locString = Uri.encodeQueryComponent(userString);
      var url = Uri.https(
        'geocode.googleapis.com',
        '/v4/geocode/address/$locString',
        queryParams,
      );
      var response = await http.get(url);
      if (response.statusCode != 200) {
        throw HttpException('Failed to retrieve location data');
      }
      // TODO make this and other calls more safe...
      Map<String, dynamic> results = jsonDecode(response.body);
      Map<String, dynamic> loc = results['results'][0];
      double latitude = loc['location']['latitude'].toDouble();
      double longitude = loc['location']['longitude'].toDouble();
      return (latitude, longitude);
    } catch (e) {
      // we're pretty fucked if this fails.
      print('could not retrieve location data');
      return null;
    }
  }

  Future<(String?, String?)?> getGeneralLocation() async {
    if (curLatitude == savedLatitude && curLongitude == savedLongitude) {
      // TODO return saved location.
    }
    try {
      final queryParams = {
        'location.latitude': curLatitude,
        'location.longitude': curLongitude,
        'key': reverseGeocodeApiKey,
      };
      var url = Uri.https(
        'geocode.googleapis.com',
        '/v4/geocode/location',
        queryParams,
      );
      var response = await http.get(url);
      if (response.statusCode != 200) {
        return null;
      }
      Map<String, dynamic> result = jsonDecode(response.body);
      List<dynamic> address = result['results'][0]['addressComponents'];

      String? findComponent(List<String> types) {
        return address.firstWhereOrNull(
          (element) => (element["types"] as List<dynamic>).any(types.contains),
        )?['long_name'];
      }

      String? suburb = findComponent([
        "sublocality_level_1",
        "sublocality",
        "neighborhood",
        "locality",
      ]);

      String? city = findComponent([
        "locality",
        "postal_town",
        "administrative_area_level_2",
        "colloquial_area",
      ]);

      return (suburb, city);
    } catch (e) {
      print('couldnt find address');
      return ('Brunswick', 'Melbourne');
    }
  }
}
