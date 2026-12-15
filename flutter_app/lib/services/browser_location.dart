import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'device_location_service.dart';

Future<DeviceLocation> getCurrentLocation() async {
  final result = Completer<DeviceLocation>();
  final english = web.window.navigator.language.toLowerCase().startsWith('en');
  web.window.navigator.geolocation.getCurrentPosition(
    ((web.GeolocationPosition position) {
      if (result.isCompleted) return;
      // Keep approximate coordinates only, including in saved places/cache.
      final latitude = (position.coords.latitude * 100).round() / 100;
      final longitude = (position.coords.longitude * 100).round() / 100;
      result.complete(
        DeviceLocation(
          latitude: latitude,
          longitude: longitude,
          name: english ? 'Current location' : 'Posizione attuale',
          country:
              '${latitude.toStringAsFixed(2)}°, ${longitude.toStringAsFixed(2)}°',
        ),
      );
    }).toJS,
    ((web.GeolocationPositionError error) {
      if (result.isCompleted) return;
      result.completeError(
        error.code == 1
            ? const DeviceLocationPermissionDeniedException()
            : const DeviceLocationUnavailableException(),
      );
    }).toJS,
    web.PositionOptions(
      enableHighAccuracy: false,
      timeout: 12000,
      maximumAge: 300000,
    ),
  );
  return result.future.timeout(
    const Duration(seconds: 15),
    onTimeout: () => throw const DeviceLocationUnavailableException(),
  );
}
