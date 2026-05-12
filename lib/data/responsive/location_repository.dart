import 'package:joggapp/data/services/location_service.dart';
import 'package:latlong2/latlong.dart';

class LocationRepository {
  final LocationService _service = LocationService();

  Stream<LatLng> getLocationStream() async* {
    final hasPermission = await _service.handlePermission();
    if (!hasPermission) return;
    print("hasPermission: $hasPermission");
    await for (final pos in _service.getPositionStream()) {
      yield LatLng(pos.latitude, pos.longitude);
    }
  }
}
