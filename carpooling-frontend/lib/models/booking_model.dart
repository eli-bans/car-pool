class BookingModel {
  final String id;
  final String tripId;
  final String riderId;
  final String? riderName;
  final int seatsBooked;
  final double totalPrice;
  final String status; // pending | confirmed | cancelled
  final String paymentStatus; // pending | paid | failed | refunded
  final TripSummary? trip;

  const BookingModel({
    required this.id,
    required this.tripId,
    required this.riderId,
    this.riderName,
    required this.seatsBooked,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    this.trip,
  });

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';
  bool get isPaid => paymentStatus == 'paid';

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      tripId: json['trip'] is String
          ? json['trip'] as String
          : json['trip']?['id'] as String? ?? '',
      riderId: json['rider']?['id'] as String? ?? '',
      riderName: json['rider']?['profile']?['full_name'] as String?,
      seatsBooked: json['seats_booked'] as int,
      totalPrice: double.parse(json['total_price'].toString()),
      status: json['status'] as String,
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      trip: json['trip'] is Map
          ? TripSummary.fromJson(json['trip'] as Map<String, dynamic>)
          : null,
    );
  }
}

class TripSummary {
  final String id;
  final String originLabel;
  final String destinationLabel;
  final DateTime departureTime;
  final double pricePerSeat;
  final String? driverName;

  const TripSummary({
    required this.id,
    required this.originLabel,
    required this.destinationLabel,
    required this.departureTime,
    required this.pricePerSeat,
    this.driverName,
  });

  factory TripSummary.fromJson(Map<String, dynamic> json) {
    return TripSummary(
      id: json['id'] as String,
      originLabel: json['origin_label'] as String? ?? '',
      destinationLabel: json['destination_label'] as String? ?? '',
      departureTime: DateTime.parse(json['departure_time'] as String),
      pricePerSeat: double.tryParse(json['price_per_seat']?.toString() ?? '0') ?? 0,
      driverName: json['driver']?['profile']?['full_name'] as String?,
    );
  }
}
