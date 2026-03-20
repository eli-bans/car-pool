import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/models/trip_model.dart';
import 'package:carpooling_frontend/models/booking_model.dart';
import 'package:carpooling_frontend/providers/trip_provider.dart';
import 'package:carpooling_frontend/providers/booking_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class DriverTripsScreen extends ConsumerWidget {
  const DriverTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsAsync = ref.watch(driverTripsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('My Trips'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.pushNamed('createTrip'),
          ),
        ],
      ),
      body: tripsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accent)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.textTertiary, size: 40),
              const SizedBox(height: 12),
              Text('Could not load trips',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: AppTheme.textSecondary)),
              TextButton(
                onPressed: () => ref.invalidate(driverTripsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (trips) {
          if (trips.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.directions_car_outlined,
                      color: AppTheme.textTertiary, size: 56),
                  const SizedBox(height: 16),
                  Text('No trips yet',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Post your first ride to get started.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppTheme.textSecondary)),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Offer a Ride',
                    small: true,
                    icon: Icons.add_rounded,
                    onPressed: () => context.pushNamed('createTrip'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: AppTheme.accent,
            backgroundColor: AppTheme.surfaceCard,
            onRefresh: () async => ref.invalidate(driverTripsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppTheme.space16),
              itemCount: trips.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppTheme.space12),
              itemBuilder: (ctx, i) => _DriverTripCard(trip: trips[i]),
            ),
          );
        },
      ),
    );
  }
}

class _DriverTripCard extends ConsumerStatefulWidget {
  const _DriverTripCard({required this.trip});

  final TripModel trip;

  @override
  ConsumerState<_DriverTripCard> createState() => _DriverTripCardState();
}

class _DriverTripCardState extends ConsumerState<_DriverTripCard> {
  bool _expanded = false;
  List<BookingModel>? _bookings;
  bool _loadingBookings = false;

  Future<void> _loadBookings() async {
    if (_bookings != null) return;
    setState(() => _loadingBookings = true);
    try {
      final resp = await ApiClient.instance.get(
        ApiEndpoints.bookings,
        queryParams: {'trip': widget.trip.id},
      );
      final data = resp.data as Map<String, dynamic>;
      final items = data['results'] as List? ?? data['data'] as List? ?? [];
      setState(() {
        _bookings = items
            .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } catch (_) {
      setState(() => _bookings = []);
    } finally {
      setState(() => _loadingBookings = false);
    }
  }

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
        .format(widget.trip.departureTime.toLocal());
    final seatsBooked = widget.trip.totalSeats - widget.trip.availableSeats;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _expanded = !_expanded);
              if (_expanded) _loadBookings();
            },
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(
                        label: widget.trip.status,
                        color: _statusColor(widget.trip.status),
                      ),
                      const Spacer(),
                      Text(
                        'GHS ${widget.trip.pricePerSeat.toStringAsFixed(0)}/seat',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppTheme.accent,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.space12),
                  TripRoute(
                    origin: widget.trip.originLabel,
                    destination: widget.trip.destinationLabel,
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
                        '$seatsBooked/${widget.trip.totalSeats} booked',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppTheme.textTertiary,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            if (_loadingBookings)
              const Padding(
                padding: EdgeInsets.all(AppTheme.space16),
                child: Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.accent, strokeWidth: 2),
                ),
              )
            else if (_bookings == null || _bookings!.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppTheme.space16),
                child: Text(
                  'No bookings yet',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppTheme.space16),
                itemCount: _bookings!.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppTheme.space8),
                itemBuilder: (ctx, i) =>
                    _BookingRow(booking: _bookings![i]),
              ),
            // Cancel trip button — only for active trips
            if (widget.trip.isActive) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(AppTheme.space16),
                child: AppButton(
                  label: 'Cancel Trip',
                  variant: AppButtonVariant.secondary,
                  small: true,
                  icon: Icons.cancel_outlined,
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Cancel Trip?'),
                        content: const Text(
                          'All accepted bookings will be cancelled. '
                          'This cannot be undone.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Keep'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text(
                              'Cancel Trip',
                              style: TextStyle(color: AppTheme.error),
                            ),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && mounted) {
                      final ok = await ref
                          .read(tripNotifierProvider.notifier)
                          .cancel(widget.trip.id);
                      if (ok && mounted) {
                        ref.invalidate(driverTripsProvider);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Trip cancelled.')),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _BookingRow extends ConsumerWidget {
  const _BookingRow({required this.booking});

  final BookingModel booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(bookingNotifierProvider.notifier);

    return Row(
      children: [
        ProfileAvatar(name: booking.riderName, radius: 16),
        const SizedBox(width: AppTheme.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(booking.riderName ?? 'Rider',
                  style: Theme.of(context).textTheme.bodyMedium),
              Text(
                '${booking.seatsBooked} seat${booking.seatsBooked > 1 ? 's' : ''} · GHS ${booking.totalPrice.toStringAsFixed(0)}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        if (booking.isPending) ...[
          GestureDetector(
            onTap: () => notifier.confirm(booking.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: const Text(
                'Accept',
                style: TextStyle(
                  color: AppTheme.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => notifier.cancel(booking.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: const Text(
                'Decline',
                style: TextStyle(
                  color: AppTheme.error,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ] else
          StatusBadge(
            label: booking.status,
            color: booking.isConfirmed ? AppTheme.success : AppTheme.textTertiary,
          ),
      ],
    );
  }
}
