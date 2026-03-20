class ApiEndpoints {
  ApiEndpoints._();

  // ─── Auth ────────────────────────────────────────────────────────────
  static const String requestOtp = '/api/v1/auth/request-otp/';
  static const String verifyOtp = '/api/v1/auth/verify-otp/';
  static const String refreshToken = '/api/v1/auth/refresh/';
  static const String me = '/api/v1/auth/me/';

  // ─── Users / Profile ────────────────────────────────────────────────
  static const String myProfile = '/api/v1/users/me/';
  static String publicProfile(String userId) => '/api/v1/users/$userId/';
  static const String driverApply = '/api/v1/users/driver/apply/';
  static const String driverStatus = '/api/v1/users/driver/status/';
  static const String vehicles = '/api/v1/users/vehicles/';
  static String vehicleDetail(String vehicleId) => '/api/v1/users/vehicles/$vehicleId/';

  // ─── Trips ───────────────────────────────────────────────────────────
  static const String trips = '/api/v1/trips/';
  static String tripDetail(String tripId) => '/api/v1/trips/$tripId/';
  static String cancelTrip(String tripId) => '/api/v1/trips/$tripId/cancel/';

  // ─── Search ──────────────────────────────────────────────────────────
  static const String searchTrips = '/api/v1/search/trips/';
  static const String nearbyTrips = '/api/v1/search/nearby/';

  // ─── Bookings ────────────────────────────────────────────────────────
  static const String bookings = '/api/v1/bookings/';
  static String cancelBooking(String bookingId) => '/api/v1/bookings/$bookingId/cancel/';
  static String confirmBooking(String bookingId) => '/api/v1/bookings/$bookingId/confirm/';

  // ─── Payments ────────────────────────────────────────────────────────
  static const String initiatePayment = '/api/v1/payments/initiate/';

  // ─── Ratings ─────────────────────────────────────────────────────────
  static const String ratings = '/api/v1/ratings/';

  // ─── Instant Rides ───────────────────────────────────────────────────
  static const String rides = '/api/v1/rides/';
  static const String requestRide = '/api/v1/rides/';
  static String cancelRide(String rideId) => '/api/v1/rides/$rideId/cancel/';
  static String rideDetail(String rideId) => '/api/v1/rides/$rideId/';

  // ─── Notifications ───────────────────────────────────────────────────
  static const String deviceTokens = '/api/v1/notifications/device-tokens/';
}
