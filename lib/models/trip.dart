// ignore_for_file: avoid_print

enum TripStatus { planned, active, completed, cancelled }

class Trip {
  final String id;
  final String destination;
  final String departureCity;
  final DateTime eta;
  final double distanceKm;
  final double remainingDistanceKm;
  final TripStatus status;
  final String driverName;
  final String plateNumber;
  final String? cargoType;
  final double? cargoWeightTons;
  final List<String> waypoints;

  Trip({
    required this.id,
    required this.destination,
    required this.departureCity,
    required this.eta,
    required this.distanceKm,
    required this.remainingDistanceKm,
    required this.status,
    required this.driverName,
    required this.plateNumber,
    this.cargoType,
    this.cargoWeightTons,
    this.waypoints = const [],
  });

  Trip copyWith({
    String? id,
    String? destination,
    String? departureCity,
    DateTime? eta,
    double? distanceKm,
    double? remainingDistanceKm,
    TripStatus? status,
    String? driverName,
    String? plateNumber,
    String? cargoType,
    double? cargoWeightTons,
    List<String>? waypoints,
  }) {
    return Trip(
      id: id ?? this.id,
      destination: destination ?? this.destination,
      departureCity: departureCity ?? this.departureCity,
      eta: eta ?? this.eta,
      distanceKm: distanceKm ?? this.distanceKm,
      remainingDistanceKm: remainingDistanceKm ?? this.remainingDistanceKm,
      status: status ?? this.status,
      driverName: driverName ?? this.driverName,
      plateNumber: plateNumber ?? this.plateNumber,
      cargoType: cargoType ?? this.cargoType,
      cargoWeightTons: cargoWeightTons ?? this.cargoWeightTons,
      waypoints: waypoints ?? this.waypoints,
    );
  }

  String get statusLabel {
    switch (status) {
      case TripStatus.planned:
        return 'Planlandı';
      case TripStatus.active:
        return 'Aktif';
      case TripStatus.completed:
        return 'Tamamlandı';
      case TripStatus.cancelled:
        return 'İptal';
    }
  }

  bool get isActive => status == TripStatus.active;

  double get progressPercent {
    if (distanceKm == 0) return 0;
    return ((distanceKm - remainingDistanceKm) / distanceKm).clamp(0.0, 1.0);
  }
}
