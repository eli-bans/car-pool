import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/demo/mock_data.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';
import 'package:carpooling_frontend/models/booking_model.dart';
import 'package:carpooling_frontend/providers/auth_provider.dart';

final myBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  if (ref.watch(authProvider).isDemoMode) return mockBookings;
  final response = await ApiClient.instance.get(ApiEndpoints.bookings);
  final results = response.data as Map<String, dynamic>;
  final items = results['results'] as List? ?? results['data'] as List? ?? [];
  return items.map((e) => BookingModel.fromJson(e as Map<String, dynamic>)).toList();
});

class BookingNotifier extends StateNotifier<AsyncValue<void>> {
  BookingNotifier() : super(const AsyncValue.data(null));

  final _api = ApiClient.instance;

  Future<BookingModel?> create({
    required String tripId,
    required int seats,
  }) async {
    state = const AsyncValue.loading();
    if (await TokenStorage.instance.isDemoMode()) {
      await Future.delayed(const Duration(milliseconds: 500));
      state = const AsyncValue.data(null);
      final trip = mockTrips.firstWhere(
        (t) => t.id == tripId,
        orElse: () => mockTrips.first,
      );
      return BookingModel(
        id: 'demo-booking-new',
        tripId: tripId,
        riderId: 'demo',
        riderName: 'Demo User',
        seatsBooked: seats,
        totalPrice: trip.pricePerSeat * seats,
        status: 'pending',
        paymentStatus: 'pending',
        trip: TripSummary(
          id: tripId,
          originLabel: trip.originLabel,
          destinationLabel: trip.destinationLabel,
          departureTime: trip.departureTime,
          pricePerSeat: trip.pricePerSeat,
          driverName: trip.driverName,
        ),
      );
    }
    try {
      final response = await _api.post(
        ApiEndpoints.bookings,
        data: {'trip': tripId, 'seats_booked': seats},
      );
      state = const AsyncValue.data(null);
      return BookingModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<bool> cancel(String bookingId) async {
    state = const AsyncValue.loading();
    if (await TokenStorage.instance.isDemoMode()) {
      await Future.delayed(const Duration(milliseconds: 300));
      state = const AsyncValue.data(null);
      return true;
    }
    try {
      await _api.post(ApiEndpoints.cancelBooking(bookingId));
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> confirm(String bookingId) async {
    state = const AsyncValue.loading();
    if (await TokenStorage.instance.isDemoMode()) {
      await Future.delayed(const Duration(milliseconds: 300));
      state = const AsyncValue.data(null);
      return true;
    }
    try {
      await _api.post(ApiEndpoints.confirmBooking(bookingId));
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> initiatePayment({
    required String bookingId,
    required String network, // mtn | vodafone | airteltigo
    required String phone,
  }) async {
    state = const AsyncValue.loading();
    if (await TokenStorage.instance.isDemoMode()) {
      await Future.delayed(const Duration(milliseconds: 800));
      state = const AsyncValue.data(null);
      return true;
    }
    try {
      await _api.post(
        ApiEndpoints.initiatePayment,
        data: {
          'booking': bookingId,
          'network': network,
          'phone_number': phone,
        },
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final bookingNotifierProvider =
    StateNotifierProvider<BookingNotifier, AsyncValue<void>>(
  (ref) => BookingNotifier(),
);
