import 'package:device_geolocation/device_geolocation.dart';

// dont initialise this class if the user preferences is to not use geolocation and instead input a new location.
class GeolocationService {
  bool isConfigured = false;
  bool locationTurnedOff = true;
  GeolocationService();

  Future<void> init() async {
    DeviceGeolocation.configure(
      const DeviceLocationSettings(accuracy: DeviceLocationAccuracy.high),
    );

    final serviceOn = await DeviceGeolocation.isLocationServiceEnabled();
    final permission = await DeviceGeolocation.checkPermission();
    final granted =
        permission == DeviceLocationPermission.always ||
        permission == DeviceLocationPermission.whileInUse;

    isConfigured = serviceOn && granted;
    locationTurnedOff =
        !serviceOn || permission == DeviceLocationPermission.deniedForever;
  }

  // called when the user has chosen to turn it on from settings
  Future<void> tryToTurnOnPermission() async {
    await DeviceGeolocation.openAppSettings();
  }

  Future<void> tryToAskForPermission() async {
    DeviceLocationPermission newPermission =
        await DeviceGeolocation.requestPermission();
    if (newPermission == DeviceLocationPermission.always ||
        newPermission == DeviceLocationPermission.whileInUse) {
      isConfigured = true;
    }
  }

  // we should only call if we need to invalidate the current position.
  // once on app start? when do we stop relying on location saved to the device?
  // DO NOT RUN IF ISCONFIGURED IS FALSE! responsibility of caller.
  Future<(double, double)> getPosition() async {
    final position = await DeviceGeolocation.getCurrentPosition();
    return (position.latitude, position.longitude);
  }
}
