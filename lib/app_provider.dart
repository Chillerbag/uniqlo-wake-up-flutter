import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniqlo_wake_up/utils/api.dart';
import 'package:uniqlo_wake_up/utils/geolocation_service.dart';

class AppProvider with ChangeNotifier {
  Api? api;
  GeolocationService? geoService;
  SharedPreferences? sharedPreferences;
  double? curLatitude;
  double? curLongitude;
  bool needsLocationPrompt = false;
  bool hasInitialised = false;
  String? locationString;
  late Directory localDirectory;
  late File alarmDataFile;
  ({WeatherType weatherType, double curTemp, double maxTemp, double minTemp})?
  weatherData;

  AppProvider();

  Future<void> init() async {
    geoService = GeolocationService();
    sharedPreferences = await SharedPreferences.getInstance();
    await geoService!.init();
    if (geoService!.locationTurnedOff ||
        sharedPreferences!.getBool('location_turned_off') == true) {
      curLatitude = sharedPreferences!.getDouble('cur_latitude');
      curLongitude = sharedPreferences!.getDouble('cur_longitude');
      // TODO might this not be null?
      locationString = sharedPreferences!.getString('loc_string');
      if (curLatitude == null ||
          curLongitude == null ||
          locationString == null) {
        needsLocationPrompt = true;
      } else {
        await initApi();
        hasInitialised = true;
      }
      notifyListeners();
      return;
    }
    if (!geoService!.isConfigured &&
        (sharedPreferences!.getBool('location_turned_off') == false ||
            sharedPreferences!.getBool('location_turned_off') == null)) {
      // not blocked, but still needs to request perms.
      needsLocationPrompt = true;
      notifyListeners();
      return;
    } else if (geoService!.isConfigured) {
      // case where we know we're ready to get location data.
      final (lat, long) = await geoService!.getPosition();
      curLatitude = lat;
      curLongitude = long;
    }
    // after getting loc data from location prompt, we must call initApi
    if (!needsLocationPrompt) {
      await initApi();
      // set after location is retrieved so it isnt overwritten before checking place.
      sharedPreferences!.setDouble('cur_latitude', curLatitude!);
      sharedPreferences!.setDouble('cur_longitude', curLongitude!);
      hasInitialised = true;
    }
    // get the handle to the alarm data file, or create it.
    localDirectory = await getApplicationDocumentsDirectory();
    alarmDataFile = File('${localDirectory.path}/alarm_data.json');

    notifyListeners();
  }

  Future<void> noLocationInit(String userLocString) async {
    // TODO this is awful. refactor
    sharedPreferences!.setBool('location_turned_off', true);
    api = Api(curLatitude: null, curLongitude: null);
    var coords = await api!.getCoordsFromString(userLocString);
    if (coords != null) {
      sharedPreferences!.setDouble('cur_latitude', coords.$1!);
      sharedPreferences!.setDouble('cur_longitude', coords.$2!);
      api!.curLatitude = api!.savedLatitude = coords.$1!;
      api!.curLongitude = api!.savedLongitude = coords.$2!;
      sharedPreferences!.setString('loc_string', userLocString);
      hasInitialised = true;
      needsLocationPrompt = false;
    } else {
      needsLocationPrompt = true; // use this as sign to reprompt
    }
    notifyListeners();
  }

  // only call once we know curlat and curlong is set
  Future<void> initApi() async {
    api = Api(
      curLatitude: curLatitude!,
      curLongitude: curLongitude!,
      savedLatitude: sharedPreferences!.getDouble('cur_latitude'),
      savedLongitude: sharedPreferences!.getDouble('cur_longitude'),
    );
    // TODO why is this dead code?
    if (geoService!.locationTurnedOff ||
        sharedPreferences!.getBool('location_turned_off') == true) {
      // TODO this is probably set by this point..!
      String? savedLocString = sharedPreferences!.getString('loc_string');
      if (savedLocString != null) {
        locationString = savedLocString;
      } else {
        needsLocationPrompt = true;
      }
    }
    final result = await api!.getGeneralLocation();
    if (result == null) {
      // TODO handle this properly
    } else {
      locationString = '${result.$1} ${result.$2}';
      if (locationString!.isNotEmpty) {
        sharedPreferences!.setString('loc_string', locationString!);
      } else {
        // TODO handle this error case.
      }
    }
    final weatherResult = await api!.getWeather();
    weatherData = weatherResult;
  }
}
