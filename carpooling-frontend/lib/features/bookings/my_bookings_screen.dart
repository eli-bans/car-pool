import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/models/booking_model.dart';
import 'package:carpooling_frontend/providers/booking_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Trips'),
      ),
      body: bookingsAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.accent)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.textTertiary, size: 40),
              const SizedBox(height: 12),
              Text('Could not load bookings',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: AppTheme.textSecondary)),
              TextButton(
                onPressed: () => ref.invalidate(myBookingsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.confirmation_number_outlined,
                      color: AppTheme.textTertiary, size: 56),
                  const SizedBox(height: 16),
                  Text('No bookings yet',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Search for rides and book your first trip.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Find a Ride',
                    small: true,
                    icon: Icons.search_rounded,
                    onPressed: () => context.goNamed('home'),
                  ),
                ],
              ),
            );
          }

          final active = bookings
              .where((b) => !b.isCancelled && b.trip != null
                  ? b.trip!.departureTime.isAfter(DateTime.now())
                  : !b.isCancelled)
              .toList();
          final past = bookings.where((b) => !active.contains(b)).toList();

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: TabBar(
                    indicator: BoxDecoration(
                      color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppTheme.textSecondary,
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: 'Active (${active.length})'),
                      Tab(text: 'Past (${past.length})'),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.space8),
                Expanded(
                  child: TabBarView(
                    children: [
                      _BookingList(bookings: active),
                      _BookingList(bookings: past),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BookingList extends ConsumerWidget {
  const _BookingList({required this.bookings});

  final List<BookingModel> bookings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (bookings.isEmpty) {
      return Center(
        child: Text('None yet',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.textSecondary)),
      );
    }

    return RefreshIndicator(
      color: AppTheme.accent,
      backgroundColor: AppTheme.surfaceCard,
      onRefresh: () async => ref.invalidate(myBookingsProvider),
      child: ListView.separated(
        padding: const EdgeInsets.all(AppTheme.space16),
        itemCount: bookings.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppTheme.space12),
        itemBuilder: (ctx, i) => _BookingCard(booking: bookings[i]),
      ),
    );
  }
}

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
          if (booking.isPending) ...[
            const SizedBox(height: AppTheme.space12),
            AppButton(
              label: 'Cancel Booking',
              variant: AppButtonVariant.secondary,
              small: true,
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Cancel Booking?'),
                    content: const Text('This action cannot be undone.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Keep')),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Cancel Booking',
                              style: TextStyle(color: AppTheme.error))),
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
          ] else if (booking.isConfirmed) ...[
            const SizedBox(height: AppTheme.space12),
            AppButton(
              label: 'Rate this Trip',
              variant: AppButtonVariant.ghost,
              small: true,
              icon: Icons.star_outline_rounded,
              onPressed: () => context.pushNamed(
                'rateTrip',
                pathParameters: {'bookingId': booking.id},
              ),
            ),
          ],
        ],
      ),
    );
  }
}
