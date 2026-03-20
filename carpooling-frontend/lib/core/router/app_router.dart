import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';
import 'package:carpooling_frontend/features/auth/phone_screen.dart';
import 'package:carpooling_frontend/features/auth/otp_screen.dart';
import 'package:carpooling_frontend/features/shell/app_shell.dart';
import 'package:carpooling_frontend/features/home/home_screen.dart';
import 'package:carpooling_frontend/features/trips/trip_detail_screen.dart';
import 'package:carpooling_frontend/features/trips/booking_flow_screen.dart';
import 'package:carpooling_frontend/features/driver/create_trip_screen.dart';
import 'package:carpooling_frontend/features/driver/driver_trips_screen.dart';
import 'package:carpooling_frontend/features/bookings/my_bookings_screen.dart';
import 'package:carpooling_frontend/features/profile/profile_screen.dart';
import 'package:carpooling_frontend/features/misc_screens.dart';
import 'package:carpooling_frontend/features/rides/request_ride_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  return GoRouter(
    initialLocation: '/auth/phone',
    redirect: (context, state) async {
      final hasToken = await TokenStorage.instance.hasTokens();
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      if (!hasToken && !isAuthRoute) return '/auth/phone';
      if (hasToken && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      // ─── Auth ───────────────────────────────────────────────────────
      GoRoute(
        path: '/auth/phone',
        name: 'phone',
        builder: (context, state) => const PhoneScreen(),
      ),
      GoRoute(
        path: '/auth/otp',
        name: 'otp',
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return OtpScreen(phoneNumber: phone);
        },
      ),

      // ─── Main shell with bottom nav ─────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/bookings',
            name: 'bookings',
            builder: (context, state) => const MyBookingsScreen(),
          ),
          GoRoute(
            path: '/messages',
            name: 'messages',
            builder: (context, state) => const MessagesScreen(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // ─── Trips ──────────────────────────────────────────────────────
      GoRoute(
        path: '/trips/:tripId',
        name: 'tripDetail',
        builder: (context, state) {
          final tripId = state.pathParameters['tripId']!;
          return TripDetailScreen(tripId: tripId);
        },
      ),
      GoRoute(
        path: '/book/:tripId',
        name: 'bookTrip',
        builder: (context, state) {
          final tripId = state.pathParameters['tripId']!;
          return BookingFlowScreen(tripId: tripId);
        },
      ),

      // ─── Driver ─────────────────────────────────────────────────────
      GoRoute(
        path: '/driver/create',
        name: 'createTrip',
        builder: (context, state) => const CreateTripScreen(),
      ),
      GoRoute(
        path: '/driver/trips',
        name: 'driverTrips',
        builder: (context, state) => const DriverTripsScreen(),
      ),

      // ─── Profile ────────────────────────────────────────────────────
      GoRoute(
        path: '/profile/driver-apply',
        name: 'driverApply',
        builder: (context, state) => const DriverApplyScreen(),
      ),
      GoRoute(
        path: '/profile/vehicles',
        name: 'vehicles',
        builder: (context, state) => const VehicleScreen(),
      ),

      // ─── Instant Rides ──────────────────────────────────────────────
      GoRoute(
        path: '/rides/request',
        name: 'requestRide',
        builder: (context, state) => const RequestRideScreen(),
      ),

      // ─── Rating ─────────────────────────────────────────────────────
      GoRoute(
        path: '/rate/:bookingId',
        name: 'rateTrip',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return RateTripScreen(bookingId: bookingId);
        },
      ),
    ],
  );
}
