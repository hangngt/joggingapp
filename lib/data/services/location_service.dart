import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<bool> handlePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission != LocationPermission.denied &&
        permission != LocationPermission.deniedForever;
  }

  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation, //  đổi high → best
        distanceFilter: 5,
        // accuracy: LocationAccuracy.bestForNavigation,
      ),
    );
  }
}
