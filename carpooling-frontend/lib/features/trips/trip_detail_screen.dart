import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/providers/trip_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class TripDetailScreen extends ConsumerWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripDetailProvider(tripId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Trip Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: tripAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.accent),
        ),
        error: (e, _) => Center(
          child: Text('Failed to load trip', style: Theme.of(context).textTheme.bodyLarge),
        ),
        data: (trip) {
          final dateStr =
              DateFormat('EEEE, MMMM d · hh:mm a').format(trip.departureTime.toLocal());

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.space24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── Driver Info ───────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(AppTheme.space16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: Row(
                          children: [
                            ProfileAvatar(
                              imageUrl: trip.driverPicture,
                              name: trip.driverName,
                              radius: 28,
                            ),
                            const SizedBox(width: AppTheme.space16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trip.driverName ?? 'Driver',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded,
                                          size: 14, color: AppTheme.warning),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${trip.driverRating?.toStringAsFixed(1) ?? '5.0'} rating',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: AppTheme.textSecondary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(Icons.chat_bubble_outline_rounded,
                                  color: AppTheme.accent),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.space16),

                      // ─── Vehicle Info ──────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(AppTheme.space16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppTheme.accentSurface,
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: const Icon(Icons.directions_car_rounded,
                                  color: AppTheme.accent, size: 22),
                            ),
                            const SizedBox(width: AppTheme.space12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${trip.vehicleColor} ${trip.vehicleModel}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  trip.vehiclePlate,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.space24),

                      // ─── Route ─────────────────────────────────────────
                      Text('Route', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppTheme.space12),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.space16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: TripRoute(
                          origin: trip.originLabel,
                          destination: trip.destinationLabel,
                        ),
                      ),

                      const SizedBox(height: AppTheme.space24),

                      // ─── Details Grid ──────────────────────────────────
                      Text('Details', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppTheme.space12),
                      Row(
                        children: [
                          Expanded(
                            child: _DetailTile(
                              icon: Icons.schedule_rounded,
                              label: 'Departure',
                              value: dateStr,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.space8),
                      Row(
                        children: [
                          Expanded(
                            child: _DetailTile(
                              icon: Icons.attach_money_rounded,
                              label: 'Price',
                              value: 'GHS ${trip.pricePerSeat.toStringAsFixed(0)} / seat',
                            ),
                          ),
                          const SizedBox(width: AppTheme.space8),
                          Expanded(
                            child: _DetailTile(
                              icon: Icons.event_seat_rounded,
                              label: 'Seats',
                              value: '${trip.availableSeats} available',
                            ),
                          ),
                        ],
                      ),

                      if (trip.notes != null && trip.notes!.isNotEmpty) ...[
                        const SizedBox(height: AppTheme.space24),
                        Text('Notes', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: AppTheme.space12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppTheme.space16),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceCard,
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                            border: Border.all(color: AppTheme.divider),
                          ),
                          child: Text(
                            trip.notes!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppTheme.textSecondary),
                          ),
                        ),
                      ],

                      const SizedBox(height: AppTheme.space32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: tripAsync.hasValue && tripAsync.value!.isActive && tripAsync.value!.hasSeats
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'GHS ${tripAsync.value!.pricePerSeat.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Text(
                          'per seat',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.space12),
                    AppButton(
                      label: 'Book This Ride',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => context.pushNamed(
                        'bookTrip',
                        pathParameters: {'tripId': tripId},
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.accentSurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: AppTheme.accent, size: 18),
          ),
          const SizedBox(width: AppTheme.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppTheme.textTertiary)),
                const SizedBox(height: 2),
                Text(value,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                        )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
