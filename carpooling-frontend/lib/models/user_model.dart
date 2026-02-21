class UserModel {
  final String id;
  final String phone;
  final String? fullName;
  final String? profilePicture;
  final double ratingAverage;
  final int ratingCount;

  const UserModel({
    required this.id,
    required this.phone,
    this.fullName,
    this.profilePicture,
    this.ratingAverage = 5.0,
    this.ratingCount = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      fullName: json['profile']?['full_name'] as String?,
      profilePicture: json['profile']?['profile_picture'] as String?,
      ratingAverage: double.tryParse(
            json['profile']?['rating_average']?.toString() ?? '5.0',
          ) ??
          5.0,
      ratingCount: json['profile']?['rating_count'] as int? ?? 0,
    );
  }
}

class DriverProfileModel {
  final String id;
  final String verificationStatus; // pending | approved | rejected
  final String? rejectionReason;

  const DriverProfileModel({
    required this.id,
    required this.verificationStatus,
    this.rejectionReason,
  });

  bool get isApproved => verificationStatus == 'approved';
  bool get isPending => verificationStatus == 'pending';

  factory DriverProfileModel.fromJson(Map<String, dynamic> json) {
    return DriverProfileModel(
      id: json['id'] as String,
      verificationStatus: json['verification_status'] as String,
      rejectionReason: json['rejection_reason'] as String?,
    );
  }
}

class VehicleModel {
  final String id;
  final String plateNumber;
  final String model;
  final String color;
  final int seatCapacity;
  final bool isActive;

  const VehicleModel({
    required this.id,
    required this.plateNumber,
    required this.model,
    required this.color,
    required this.seatCapacity,
    required this.isActive,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as String,
      plateNumber: json['plate_number'] as String,
      model: json['model'] as String,
      color: json['color'] as String,
      seatCapacity: json['seat_capacity'] as int,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'plate_number': plateNumber,
        'model': model,
        'color': color,
        'seat_capacity': seatCapacity,
      };
}
