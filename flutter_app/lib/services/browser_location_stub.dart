import 'device_location_service.dart';

Future<DeviceLocation> getCurrentLocation() async =>
    throw const DeviceLocationUnavailableException();
