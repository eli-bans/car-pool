class TripModel {
  final String id;
  final String driverId;
  final String? driverName;
  final String? driverPicture;
  final double? driverRating;
  final String vehicleModel;
  final String vehicleColor;
  final String vehiclePlate;
  final double originLat;
  final double originLng;
  final double destinationLat;
  final double destinationLng;
  final String originLabel;
  final String destinationLabel;
  final DateTime departureTime;
  final double pricePerSeat;
  final int totalSeats;
  final int availableSeats;
  final String status; // active | completed | cancelled
  final String? notes;

  const TripModel({
    required this.id,
    required this.driverId,
    this.driverName,
    this.driverPicture,
    this.driverRating,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.vehiclePlate,
    required this.originLat,
    required this.originLng,
    required this.destinationLat,
    required this.destinationLng,
    required this.originLabel,
    required this.destinationLabel,
    required this.departureTime,
    required this.pricePerSeat,
    required this.totalSeats,
    required this.availableSeats,
    required this.status,
    this.notes,
  });

  bool get isActive => status == 'active';
  bool get hasSeats => availableSeats > 0;

  factory TripModel.fromJson(Map<String, dynamic> json) {
    // Origin is GeoJSON point: {"type":"Point","coordinates":[lng,lat]}
    final originCoords = json['origin']?['coordinates'] as List?;
    final destCoords = json['destination']?['coordinates'] as List?;

    return TripModel(
      id: json['id'] as String,
      driverId: json['driver']?['id'] as String? ?? '',
      driverName: json['driver']?['profile']?['full_name'] as String?,
      driverPicture: json['driver']?['profile']?['profile_picture'] as String?,
      driverRating: double.tryParse(
        json['driver']?['profile']?['rating_average']?.toString() ?? '5.0',
      ),
      vehicleModel: json['vehicle']?['model'] as String? ?? '',
      vehicleColor: json['vehicle']?['color'] as String? ?? '',
      vehiclePlate: json['vehicle']?['plate_number'] as String? ?? '',
      originLat: (originCoords?[1] as num?)?.toDouble() ?? 0.0,
      originLng: (originCoords?[0] as num?)?.toDouble() ?? 0.0,
      destinationLat: (destCoords?[1] as num?)?.toDouble() ?? 0.0,
      destinationLng: (destCoords?[0] as num?)?.toDouble() ?? 0.0,
      originLabel: json['origin_label'] as String,
      destinationLabel: json['destination_label'] as String,
      departureTime: DateTime.parse(json['departure_time'] as String),
      pricePerSeat: double.parse(json['price_per_seat'].toString()),
      totalSeats: json['total_seats'] as int,
      availableSeats: json['available_seats'] as int,
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toCreateJson({required String vehicleId}) => {
        'vehicle': vehicleId,
        'origin': {
          'type': 'Point',
          'coordinates': [originLng, originLat],
        },
        'destination': {
          'type': 'Point',
          'coordinates': [destinationLng, destinationLat],
        },
        'origin_label': originLabel,
        'destination_label': destinationLabel,
        'departure_time': departureTime.toIso8601String(),
        'price_per_seat': pricePerSeat,
        'total_seats': totalSeats,
        if (notes != null) 'notes': notes,
      };
}
