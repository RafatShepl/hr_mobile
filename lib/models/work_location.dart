import '../utils/geo.dart';

class WorkLocation {
  final int id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  /// Original API string so place coords are never visually truncated.
  final String latitudeRaw;
  final String longitudeRaw;
  final int radiusMeters;
  final bool isActive;

  WorkLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.latitudeRaw,
    required this.longitudeRaw,
    required this.radiusMeters,
    required this.isActive,
  });

  factory WorkLocation.fromJson(Map<String, dynamic> json) {
    final latRaw = (json['latitude'] ?? '0').toString();
    final lngRaw = (json['longitude'] ?? '0').toString();
    return WorkLocation(
      id: json['id'] as int,
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      latitude: double.tryParse(latRaw) ?? 0,
      longitude: double.tryParse(lngRaw) ?? 0,
      latitudeRaw: latRaw,
      longitudeRaw: lngRaw,
      radiusMeters: int.tryParse((json['radius_meters'] ?? '100').toString()) ?? 100,
      isActive: json['is_active'] != false,
    );
  }

  String get fullCoords => '${formatCoord(latitude)}, ${formatCoord(longitude)}';
}

class GeofenceStatus {
  final bool checking;
  final bool? inside;
  final String? locationName;
  final String? locationAddress;
  final String? placeLatitude;
  final String? placeLongitude;
  final double? distanceMeters;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final String? error;

  const GeofenceStatus({
    this.checking = false,
    this.inside,
    this.locationName,
    this.locationAddress,
    this.placeLatitude,
    this.placeLongitude,
    this.distanceMeters,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.error,
  });

  String get subtitle {
    if (checking) return 'جاري التحقق...';
    if (error != null) return error!;
    if (inside == true) {
      final name = locationName ?? 'الشركة';
      return 'داخل الشركة — $name';
    }
    if (inside == false) {
      if (distanceMeters != null) {
        final km = distanceMeters! / 1000;
        if (km >= 1) {
          return 'خارج الشركة — على بعد ${km.toStringAsFixed(1)} كم';
        }
        return 'خارج الشركة — على بعد ${distanceMeters!.round()} م';
      }
      return 'خارج نطاق الشركة';
    }
    return 'جاري التحقق...';
  }

  String? get currentCoordsLabel {
    if (latitude == null || longitude == null) return null;
    return '${formatCoord(latitude!)}, ${formatCoord(longitude!)}';
  }

  String? get placeCoordsLabel {
    if (placeLatitude == null || placeLongitude == null) return null;
    return '$placeLatitude, $placeLongitude';
  }
}
