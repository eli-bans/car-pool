import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';
import 'package:carpooling_frontend/models/ride_model.dart';
import 'package:carpooling_frontend/core/demo/mock_data.dart';

/// All instant rides the current user has taken or requested
final myRidesProvider = FutureProvider<List<RideModel>>((ref) async {
  final isDemoMode = await TokenStorage.instance.isDemoMode();
  if (isDemoMode) return mockRides;

  final dio = ApiClient.instance;
  final response = await dio.get(ApiEndpoints.rides);
  final data = response.data;
  final list = (data is Map ? data['results'] : data) as List;
  return list.map((e) => RideModel.fromJson(e as Map<String, dynamic>)).toList();
});

class RideNotifier extends StateNotifier<AsyncValue<RideModel?>> {
  RideNotifier() : super(const AsyncData(null));

  /// Request a new instant ride. Returns the created RideModel or null on failure.
  Future<RideModel?> request({
    required String pickupLabel,
    required String dropoffLabel,
    required String rideType,
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
  }) async {
    state = const AsyncLoading();

    final isDemoMode = await TokenStorage.instance.isDemoMode();
    if (isDemoMode) {
      await Future.delayed(const Duration(seconds: 3));
      final ride = RideModel(
        id: 'demo-ride-new',
        pickupLabel: pickupLabel,
        dropoffLabel: dropoffLabel,
        status: 'accepted',
        rideType: rideType,
        estimatedPrice: rideType == 'economy'
            ? 35
            : rideType == 'comfort'
                ? 55
                : 75,
        requestedAt: DateTime.now(),
        driverName: 'Kojo Afriyie',
        driverRating: 4.9,
        vehicleModel: rideType == 'xl' ? 'Toyota Fortuner' : 'Toyota Camry',
        vehicleColor: 'Black',
        vehiclePlate: 'GW 7890-23',
        driverEta: 4,
      );
      state = AsyncData(ride);
      return ride;
    }

    try {
      final dio = ApiClient.instance;
      final response = await dio.post(ApiEndpoints.requestRide, data: {
        'pickup_label': pickupLabel,
        'dropoff_label': dropoffLabel,
        'ride_type': rideType,
        if (pickupLat != null) 'pickup_lat': pickupLat,
        if (pickupLng != null) 'pickup_lng': pickupLng,
        if (dropoffLat != null) 'dropoff_lat': dropoffLat,
        if (dropoffLng != null) 'dropoff_lng': dropoffLng,
      });
      final ride = RideModel.fromJson(response.data as Map<String, dynamic>);
      state = AsyncData(ride);
      return ride;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }

  Future<bool> cancel(String rideId) async {
    final isDemoMode = await TokenStorage.instance.isDemoMode();
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 600));
      state = const AsyncData(null);
      return true;
    }

    try {
      await ApiClient.instance.post(ApiEndpoints.cancelRide(rideId));
      state = const AsyncData(null);
      return true;
    } catch (_) {
      return false;
    }
  }

  void reset() => state = const AsyncData(null);
}

final rideNotifierProvider =
    StateNotifierProvider<RideNotifier, AsyncValue<RideModel?>>(
  (ref) => RideNotifier(),
);
