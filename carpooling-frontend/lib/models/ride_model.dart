class RideModel {
  final String id;
  final String pickupLabel;
  final String dropoffLabel;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String status; // requesting | accepted | in_progress | completed | cancelled
  final String rideType; // economy | comfort | xl
  final double? estimatedPrice;
  final double? finalPrice;
  final DateTime requestedAt;
  final DateTime? completedAt;
  final String? driverName;
  final String? driverPicture;
  final double? driverRating;
  final String? vehicleModel;
  final String? vehicleColor;
  final String? vehiclePlate;
  final int? driverEta; // minutes

  const RideModel({
    required this.id,
    required this.pickupLabel,
    required this.dropoffLabel,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    required this.status,
    this.rideType = 'economy',
    this.estimatedPrice,
    this.finalPrice,
    required this.requestedAt,
    this.completedAt,
    this.driverName,
    this.driverPicture,
    this.driverRating,
    this.vehicleModel,
    this.vehicleColor,
    this.vehiclePlate,
    this.driverEta,
  });

  bool get isRequesting => status == 'requesting';
  bool get isAccepted => status == 'accepted';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isActive => isRequesting || isAccepted || isInProgress;

  double get displayPrice => finalPrice ?? estimatedPrice ?? 0;

  factory RideModel.fromJson(Map<String, dynamic> json) {
    return RideModel(
      id: json['id'] as String,
      pickupLabel: json['pickup_label'] as String? ?? '',
      dropoffLabel: json['dropoff_label'] as String? ?? '',
      pickupLat: (json['pickup_lat'] as num?)?.toDouble(),
      pickupLng: (json['pickup_lng'] as num?)?.toDouble(),
      dropoffLat: (json['dropoff_lat'] as num?)?.toDouble(),
      dropoffLng: (json['dropoff_lng'] as num?)?.toDouble(),
      status: json['status'] as String,
      rideType: json['ride_type'] as String? ?? 'economy',
      estimatedPrice: double.tryParse(json['estimated_price']?.toString() ?? ''),
      finalPrice: double.tryParse(json['final_price']?.toString() ?? ''),
      requestedAt: DateTime.parse(json['requested_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      driverName: json['driver']?['profile']?['full_name'] as String?,
      driverPicture: json['driver']?['profile']?['profile_picture'] as String?,
      driverRating: double.tryParse(
        json['driver']?['profile']?['rating_average']?.toString() ?? '',
      ),
      vehicleModel: json['vehicle']?['model'] as String?,
      vehicleColor: json['vehicle']?['color'] as String?,
      vehiclePlate: json['vehicle']?['plate_number'] as String?,
      driverEta: json['driver_eta'] as int?,
    );
  }
}
