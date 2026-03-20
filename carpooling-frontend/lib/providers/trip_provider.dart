import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/demo/mock_data.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';
import 'package:carpooling_frontend/models/trip_model.dart';
import 'package:carpooling_frontend/providers/auth_provider.dart';

// ─── Search Parameters ───────────────────────────────────────────────────────

class SearchParams {
  final String? originLabel;
  final double? originLat;
  final double? originLng;
  final String? destinationLabel;
  final double? destinationLat;
  final double? destinationLng;
  final DateTime? date;
  final int? seats;

  const SearchParams({
    this.originLabel,
    this.originLat,
    this.originLng,
    this.destinationLabel,
    this.destinationLat,
    this.destinationLng,
    this.date,
    this.seats,
  });

  bool get isValid =>
      originLabel != null &&
      destinationLabel != null &&
      originLat != null &&
      destinationLat != null;

  SearchParams copyWith({
    String? originLabel,
    double? originLat,
    double? originLng,
    String? destinationLabel,
    double? destinationLat,
    double? destinationLng,
    DateTime? date,
    int? seats,
  }) {
    return SearchParams(
      originLabel: originLabel ?? this.originLabel,
      originLat: originLat ?? this.originLat,
      originLng: originLng ?? this.originLng,
      destinationLabel: destinationLabel ?? this.destinationLabel,
      destinationLat: destinationLat ?? this.destinationLat,
      destinationLng: destinationLng ?? this.destinationLng,
      date: date ?? this.date,
      seats: seats ?? this.seats,
    );
  }

  Map<String, dynamic> toQueryParams() => {
        if (originLat != null) 'origin_lat': originLat.toString(),
        if (originLng != null) 'origin_lng': originLng.toString(),
        if (destinationLat != null) 'destination_lat': destinationLat.toString(),
        if (destinationLng != null) 'destination_lng': destinationLng.toString(),
        if (date != null) 'date': date!.toIso8601String().split('T').first,
        if (seats != null) 'seats': seats.toString(),
      };
}

// ─── Search Provider ─────────────────────────────────────────────────────────

final searchParamsProvider = StateProvider<SearchParams>((ref) => const SearchParams());

final tripSearchProvider = FutureProvider.family<List<TripModel>, SearchParams>(
  (ref, params) async {
    if (!params.isValid) return [];
    if (ref.watch(authProvider).isDemoMode) return mockTrips;
    final response = await ApiClient.instance.get(
      ApiEndpoints.searchTrips,
      queryParams: params.toQueryParams(),
    );
    final results = response.data as Map<String, dynamic>;
    final items = results['results'] as List? ?? results['data'] as List? ?? [];
    return items
        .map((e) => TripModel.fromJson(e as Map<String, dynamic>))
        .toList();
  },
);

final nearbyTripsProvider = FutureProvider.family<List<TripModel>, Map<String, double>>(
  (ref, coords) async {
    if (ref.watch(authProvider).isDemoMode) return mockTrips;
    final lat = coords['lat']!;
    final lng = coords['lng']!;
    final response = await ApiClient.instance.get(
      ApiEndpoints.nearbyTrips,
      queryParams: {'lat': lat.toString(), 'lng': lng.toString(), 'radius': '10000'},
    );
    final results = response.data as Map<String, dynamic>;
    final items = results['results'] as List? ?? results['data'] as List? ?? [];
    return items
        .map((e) => TripModel.fromJson(e as Map<String, dynamic>))
        .toList();
  },
);

final tripDetailProvider = FutureProvider.family<TripModel, String>(
  (ref, tripId) async {
    if (ref.watch(authProvider).isDemoMode) {
      return mockTrips.firstWhere(
        (t) => t.id == tripId,
        orElse: () => mockTrips.first,
      );
    }
    final response = await ApiClient.instance.get(ApiEndpoints.tripDetail(tripId));
    return TripModel.fromJson(response.data as Map<String, dynamic>);
  },
);

final driverTripsProvider = FutureProvider<List<TripModel>>((ref) async {
  if (ref.watch(authProvider).isDemoMode) return [];
  final response = await ApiClient.instance.get(ApiEndpoints.trips);
  final results = response.data as Map<String, dynamic>;
  final items = results['results'] as List? ?? results['data'] as List? ?? [];
  return items.map((e) => TripModel.fromJson(e as Map<String, dynamic>)).toList();
});

// ─── Trip Notifier (driver actions) ─────────────────────────────────────────

class TripNotifier extends StateNotifier<AsyncValue<void>> {
  TripNotifier() : super(const AsyncValue.data(null));

  Future<bool> cancel(String tripId) async {
    state = const AsyncValue.loading();
    if (await TokenStorage.instance.isDemoMode()) {
      await Future.delayed(const Duration(milliseconds: 400));
      state = const AsyncValue.data(null);
      return true;
    }
    try {
      await ApiClient.instance.post(ApiEndpoints.cancelTrip(tripId));
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final tripNotifierProvider =
    StateNotifierProvider<TripNotifier, AsyncValue<void>>(
  (ref) => TripNotifier(),
);
