import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/models/booking_model.dart';
import 'package:carpooling_frontend/models/ride_model.dart';
import 'package:carpooling_frontend/models/trip_model.dart';
import 'package:carpooling_frontend/providers/booking_provider.dart';
import 'package:carpooling_frontend/providers/ride_provider.dart';
import 'package:carpooling_frontend/providers/trip_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    final ridesAsync = ref.watch(myRidesProvider);
    final driverTripsAsync = ref.watch(driverTripsProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Trips'),
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(AppTheme.space16,
                  AppTheme.space8, AppTheme.space16, 0),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: AppTheme.accent,
                  borderRadius:
                      BorderRadius.all(Radius.circular(AppTheme.radiusMd)),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppTheme.textSecondary,
                tabs: [
                  Tab(text: 'Carpools'),
                  Tab(text: 'Rides'),
                  Tab(text: 'Offered'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // ── Tab 1: Carpool bookings you've joined ──────────────
                  bookingsAsync.when(
                    loading: () => const Center(
                      child:
                          CircularProgressIndicator(color: AppTheme.accent),
                    ),
                    error: (e, _) => _ErrorState(
                      message: 'Could not load carpools',
                      onRetry: () => ref.invalidate(myBookingsProvider),
                    ),
                    data: (bookings) {
                      if (bookings.isEmpty) {
                        return _EmptyState(
                          icon: Icons.people_alt_outlined,
                          title: 'No carpools yet',
                          subtitle:
                              'Find a shared ride and book a seat with other passengers.',
                          primaryLabel: 'Find a Carpool',
                          onPrimaryPressed: () => context.goNamed('home'),
                        );
                      }

                      final active = bookings
                          .where((b) => !b.isCancelled && b.trip != null
                              ? b.trip!.departureTime.isAfter(DateTime.now())
                              : !b.isCancelled)
                          .toList();
                      final past = bookings
                          .where((b) => !active.contains(b))
                          .toList();

                      return RefreshIndicator(
                        color: AppTheme.accent,
                        backgroundColor: AppTheme.surfaceCard,
                        onRefresh: () async =>
                            ref.invalidate(myBookingsProvider),
                        child: ListView(
                          padding: const EdgeInsets.all(AppTheme.space16),
                          children: [
                            if (active.isNotEmpty) ...[
                              Text('Upcoming',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium),
                              const SizedBox(height: AppTheme.space8),
                              ...active.map((b) => Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: AppTheme.space12),
                                    child: _BookingCard(booking: b),
                                  )),
                              const SizedBox(height: AppTheme.space16),
                            ],
                            Text(
                              'Past',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: AppTheme.space8),
                            if (past.isEmpty)
                              Text(
                                'No past carpools yet.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: AppTheme.textSecondary),
                              )
                            else
                              ...past.map((b) => Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: AppTheme.space12),
                                    child: _BookingCard(booking: b),
                                  )),
                          ],
                        ),
                      );
                    },
                  ),

                  // ── Tab 2: Instant rides (Uber-like) ──────────────────
                  ridesAsync.when(
                    loading: () => const Center(
                      child:
                          CircularProgressIndicator(color: AppTheme.accent),
                    ),
                    error: (e, _) => _ErrorState(
                      message: 'Could not load rides',
                      onRetry: () => ref.invalidate(myRidesProvider),
                    ),
                    data: (rides) {
                      if (rides.isEmpty) {
                        return _EmptyState(
                          icon: Icons.local_taxi_outlined,
                          title: 'No rides yet',
                          subtitle:
                              'Request an instant ride and get picked up in minutes.',
                          primaryLabel: 'Request a Ride',
                          onPrimaryPressed: () =>
                              context.pushNamed('requestRide'),
                        );
                      }

                      final active =
                          rides.where((r) => r.isActive).toList();
                      final past =
                          rides.where((r) => !r.isActive).toList();

                      return RefreshIndicator(
                        color: AppTheme.accent,
                        backgroundColor: AppTheme.surfaceCard,
                        onRefresh: () async =>
                            ref.invalidate(myRidesProvider),
                        child: ListView(
                          padding: const EdgeInsets.all(AppTheme.space16),
                          children: [
                            if (active.isNotEmpty) ...[
                              Text('Active',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium),
                              const SizedBox(height: AppTheme.space8),
                              ...active.map((r) => Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: AppTheme.space12),
                                    child: _RideCard(ride: r),
                                  )),
                              const SizedBox(height: AppTheme.space16),
                            ],
                            Text(
                              'Past',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: AppTheme.space8),
                            if (past.isEmpty)
                              Text(
                                'No past rides yet.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: AppTheme.textSecondary),
                              )
                            else
                              ...past.map((r) => Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: AppTheme.space12),
                                    child: _RideCard(ride: r),
                                  )),
                          ],
                        ),
                      );
                    },
                  ),

                  // ── Tab 3: Trips offered as a driver ──────────────────
                  driverTripsAsync.when(
                    loading: () => const Center(
                      child:
                          CircularProgressIndicator(color: AppTheme.accent),
                    ),
                    error: (e, _) => _ErrorState(
                      message: 'Could not load your offered trips',
                      onRetry: () => ref.invalidate(driverTripsProvider),
                    ),
                    data: (tripsData) {
                      final trips = tripsData;

                      if (trips.isEmpty) {
                        return _EmptyState(
                          icon: Icons.directions_car_outlined,
                          title: 'No trips offered yet',
                          subtitle:
                              'Share your route and earn from empty seats.',
                          primaryLabel: 'Offer a Ride',
                          onPrimaryPressed: () =>
                              context.pushNamed('createTrip'),
                        );
                      }

                      return RefreshIndicator(
                        color: AppTheme.accent,
                        backgroundColor: AppTheme.surfaceCard,
                        onRefresh: () async =>
                            ref.invalidate(driverTripsProvider),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(AppTheme.space16),
                          itemCount: trips.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: AppTheme.space12),
                          itemBuilder: (ctx, i) =>
                              _DriverTripSummaryCard(trip: trips[i]),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Shared empty / error states ────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppTheme.textTertiary, size: 40),
          const SizedBox(height: 12),
          Text(message,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppTheme.textSecondary)),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimaryPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimaryPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.space32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.textTertiary, size: 56),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: primaryLabel,
              small: true,
              onPressed: onPrimaryPressed,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Carpool Booking Card ────────────────────────────────────────────────────

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.booking});

  final BookingModel booking;

  Color _statusColor(String s) {
    switch (s) {
      case 'confirmed':
        return AppTheme.success;
      case 'cancelled':
        return AppTheme.error;
      default:
        return AppTheme.warning;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = booking.trip;

    return Container(
      padding: const EdgeInsets.all(AppTheme.space16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: booking.status,
                color: _statusColor(booking.status),
              ),
              const SizedBox(width: AppTheme.space8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.people_alt_rounded,
                        size: 12, color: AppTheme.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      'Carpool',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'GHS ${booking.totalPrice.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          if (trip != null) ...[
            const SizedBox(height: AppTheme.space12),
            TripRoute(
              origin: trip.originLabel,
              destination: trip.destinationLabel,
              compact: true,
            ),
            const SizedBox(height: AppTheme.space12),
            Row(
              children: [
                Icon(Icons.access_time_rounded,
                    size: 13, color: AppTheme.textTertiary),
                const SizedBox(width: 4),
                Text(
                  DateFormat('EEE, MMM d · hh:mm a')
                      .format(trip.departureTime.toLocal()),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            if (trip.driverName != null) ...[
              const SizedBox(height: AppTheme.space4),
              Row(
                children: [
                  Icon(Icons.person_outline_rounded,
                      size: 13, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    'Driver: ${trip.driverName}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ],
          ],
          if (booking.isPending || booking.isConfirmed) ...[
            const SizedBox(height: AppTheme.space12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.secondary,
                    small: true,
                    onPressed: () async {
                      final isConfirmed = booking.isConfirmed;
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Cancel Booking?'),
                          content: Text(
                            isConfirmed
                                ? 'Your confirmed booking will be cancelled. This cannot be undone.'
                                : 'This action cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Keep')),
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Cancel Booking',
                                    style:
                                        TextStyle(color: AppTheme.error))),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await ref
                            .read(bookingNotifierProvider.notifier)
                            .cancel(booking.id);
                        ref.invalidate(myBookingsProvider);
                      }
                    },
                  ),
                ),
                if (booking.isConfirmed) ...[
                  const SizedBox(width: AppTheme.space8),
                  Expanded(
                    child: AppButton(
                      label: 'Rate',
                      variant: AppButtonVariant.ghost,
                      small: true,
                      icon: Icons.star_outline_rounded,
                      onPressed: () => context.pushNamed(
                        'rateTrip',
                        pathParameters: {'bookingId': booking.id},
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Instant Ride Card ───────────────────────────────────────────────────────

class _RideCard extends StatelessWidget {
  const _RideCard({required this.ride});

  final RideModel ride;

  Color _statusColor(String s) {
    switch (s) {
      case 'completed':
        return AppTheme.success;
      case 'cancelled':
        return AppTheme.error;
      case 'accepted':
      case 'in_progress':
        return AppTheme.accent;
      default:
        return AppTheme.warning;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'requesting':
        return 'Looking for driver';
      case 'accepted':
        return 'Driver on the way';
      case 'in_progress':
        return 'In progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('EEE, MMM d · hh:mm a');

    return Container(
      padding: const EdgeInsets.all(AppTheme.space16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: _statusLabel(ride.status),
                color: _statusColor(ride.status),
              ),
              const SizedBox(width: AppTheme.space8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_taxi_rounded,
                        size: 12, color: AppTheme.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      _rideTypeLabel(ride.rideType),
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'GHS ${ride.displayPrice.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.space12),
          TripRoute(
            origin: ride.pickupLabel,
            destination: ride.dropoffLabel,
            compact: true,
          ),
          const SizedBox(height: AppTheme.space12),
          Row(
            children: [
              Icon(Icons.access_time_rounded,
                  size: 13, color: AppTheme.textTertiary),
              const SizedBox(width: 4),
              Text(
                formatter.format(ride.requestedAt.toLocal()),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          if (ride.driverName != null) ...[
            const SizedBox(height: AppTheme.space4),
            Row(
              children: [
                Icon(Icons.person_outline_rounded,
                    size: 13, color: AppTheme.textTertiary),
                const SizedBox(width: 4),
                Text(
                  'Driver: ${ride.driverName}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
                if (ride.driverRating != null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.star_rounded,
                      size: 12, color: AppTheme.warning),
                  const SizedBox(width: 2),
                  Text(
                    ride.driverRating!.toStringAsFixed(1),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppTheme.textSecondary),
                  ),
                ],
              ],
            ),
          ],
          if (ride.isCompleted) ...[
            const SizedBox(height: AppTheme.space12),
            AppButton(
              label: 'Rate this Ride',
              variant: AppButtonVariant.ghost,
              small: true,
              icon: Icons.star_outline_rounded,
              onPressed: () {},
            ),
          ],
        ],
      ),
    );
  }

  String _rideTypeLabel(String type) {
    switch (type) {
      case 'comfort':
        return 'Comfort';
      case 'xl':
        return 'XL';
      default:
        return 'Economy';
    }
  }
}

// ─── Driver Offered Trip Card ────────────────────────────────────────────────

class _DriverTripSummaryCard extends StatelessWidget {
  const _DriverTripSummaryCard({required this.trip});

  final TripModel trip;

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return AppTheme.success;
      case 'cancelled':
        return AppTheme.error;
      default:
        return AppTheme.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d · hh:mm a')
        .format(trip.departureTime.toLocal());
    final seatsBooked = trip.totalSeats - trip.availableSeats;

    return Container(
      padding: const EdgeInsets.all(AppTheme.space16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: trip.status,
                color: _statusColor(trip.status),
              ),
              const Spacer(),
              Text(
                'GHS ${trip.pricePerSeat.toStringAsFixed(0)}/seat',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.accent,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.space12),
          TripRoute(
            origin: trip.originLabel,
            destination: trip.destinationLabel,
            compact: true,
          ),
          const SizedBox(height: AppTheme.space12),
          Row(
            children: [
              Icon(Icons.access_time_rounded,
                  size: 13, color: AppTheme.textTertiary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  dateStr,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Icon(Icons.people_rounded,
                  size: 13, color: AppTheme.textTertiary),
              const SizedBox(width: 4),
              Text(
                '$seatsBooked/${trip.totalSeats} booked',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
