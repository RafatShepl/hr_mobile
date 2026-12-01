class WorkLocation {
  final int id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final int radiusMeters;
  final bool isActive;

  WorkLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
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
      radiusMeters: int.tryParse((json['radius_meters'] ?? '100').toString()) ?? 100,
      isActive: json['is_active'] != false,
    );
  }
}

class GeofenceStatus {
  final bool checking;
  final bool? inside;
  final String? locationName;
  final String? locationAddress;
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
    this.distanceMeters,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.error,
  });

  String get placeLabel {
    final name = (locationName ?? '').trim();
    if (name.isNotEmpty) return name;
    return 'الشركة';
  }

  String get subtitle {
    if (checking) return 'جاري التحقق...';
    if (error != null) return error!;
    if (inside == true) return 'داخل الشركة — $placeLabel';
    if (inside == false) {
      if (distanceMeters != null) {
        final km = distanceMeters! / 1000;
        if (km >= 1) {
          return 'خارج الشركة — على بعد ${km.toStringAsFixed(1)} كم من $placeLabel';
        }
        return 'خارج الشركة — على بعد ${distanceMeters!.round()} م من $placeLabel';
      }
      return 'خارج نطاق $placeLabel';
    }
    return 'جاري التحقق...';
  }
}
