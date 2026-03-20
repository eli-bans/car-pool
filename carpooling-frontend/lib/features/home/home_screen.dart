import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/models/trip_model.dart';
import 'package:carpooling_frontend/providers/auth_provider.dart';
import 'package:carpooling_frontend/providers/trip_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _search() {
    if (_originController.text.isEmpty || _destinationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter origin and destination')),
      );
      return;
    }
    // Update search params and navigate — using mock coords for Accra area
    ref.read(searchParamsProvider.notifier).state = SearchParams(
      originLabel: _originController.text.trim(),
      originLat: 5.6037,
      originLng: -0.1870,
      destinationLabel: _destinationController.text.trim(),
      destinationLat: 5.6200,
      destinationLng: -0.2000,
      seats: 1,
    );
    // Navigate to search results
    context.push('/search-results');
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final user = auth.user;
    final nearbyAsync = ref.watch(
      nearbyTripsProvider({'lat': 5.6037, 'lng': -0.1870}),
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ─── Header ───────────────────────────────────────────────
          SliverAppBar(
            pinned: false,
            floating: true,
            expandedHeight: 0,
            backgroundColor: AppTheme.background,
            flexibleSpace: null,
            title: null,
            automaticallyImplyLeading: false,
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppTheme.space24, AppTheme.space24, AppTheme.space24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppTheme.textSecondary),
                          ),
                          Text(
                            user?.fullName?.split(' ').first ?? 'Welcome',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => context.goNamed('profile'),
                        child: ProfileAvatar(
                          imageUrl: user?.profilePicture,
                          name: user?.fullName,
                          radius: 22,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.space24),

                  // Search card
                  Container(
                    padding: const EdgeInsets.all(AppTheme.space16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: Column(
                      children: [
                        // Origin
                        TextField(
                          controller: _originController,
                          style: Theme.of(context).textTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'From where?',
                            prefixIcon: const Icon(
                              Icons.my_location_rounded,
                              color: AppTheme.accent,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: AppTheme.surfaceElevated,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMd),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                        const SizedBox(height: AppTheme.space8),
                        // Destination
                        TextField(
                          controller: _destinationController,
                          style: Theme.of(context).textTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Going to?',
                            prefixIcon: const Icon(
                              Icons.location_on_rounded,
                              color: AppTheme.error,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: AppTheme.surfaceElevated,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMd),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                        const SizedBox(height: AppTheme.space8),
                        // Search button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _search,
                            icon: const Icon(Icons.search_rounded, size: 18),
                            label: const Text('Search'),
                            style: ElevatedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppTheme.space32),

                  // Quick actions
                  SectionHeader(
                    title: 'Quick Actions',
                    action: null,
                  ),
                  const SizedBox(height: AppTheme.space12),
                  Row(
                    children: [
                      _QuickActionButton(
                        icon: Icons.local_taxi_rounded,
                        label: 'Request\nRide',
                        color: AppTheme.accent,
                        onTap: () => context.pushNamed('requestRide'),
                      ),
                      const SizedBox(width: AppTheme.space12),
                      _QuickActionButton(
                        icon: Icons.add_circle_rounded,
                        label: 'Offer\nRide',
                        color: AppTheme.success,
                        onTap: () => context.pushNamed('createTrip'),
                      ),
                      const SizedBox(width: AppTheme.space12),
                      _QuickActionButton(
                        icon: Icons.star_rounded,
                        label: 'Become\nDriver',
                        color: AppTheme.warning,
                        onTap: () => context.pushNamed('driverApply'),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.space32),

                  // Nearby carpools section
                  const SectionHeader(title: 'Nearby Carpools'),
                ],
              ),
            ),
          ),

          // Nearby trips list
          nearbyAsync.when(
            loading: () => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.space24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => Padding(
                    padding: const EdgeInsets.only(top: AppTheme.space12),
                    child: ShimmerBox(height: 110),
                  ),
                  childCount: 3,
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space24),
                child: Text(
                  'Could not load nearby trips',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
              ),
            ),
            data: (trips) => trips.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.space24),
                      child: Text(
                        'No rides available nearby right now.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppTheme.textSecondary),
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppTheme.space24, AppTheme.space12, AppTheme.space24, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                          padding: const EdgeInsets.only(bottom: AppTheme.space12),
                          child: TripCard(trip: trips[i]),
                        ),
                        childCount: trips.length,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning ☀️';
    if (hour < 17) return 'Good afternoon 🌤️';
    return 'Good evening 🌙';
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              vertical: AppTheme.space16, horizontal: AppTheme.space8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trip card reused across home and search results
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip});

  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('EEE, MMM d · hh:mm a');

    return GestureDetector(
      onTap: () => context.pushNamed('tripDetail',
          pathParameters: {'tripId': trip.id}),
      child: Container(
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
                ProfileAvatar(
                  imageUrl: trip.driverPicture,
                  name: trip.driverName,
                  radius: 18,
                ),
                const SizedBox(width: AppTheme.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.driverName ?? 'Driver',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (trip.driverRating != null)
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 12, color: AppTheme.warning),
                            const SizedBox(width: 2),
                            Text(
                              trip.driverRating!.toStringAsFixed(1),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              trip.vehicleColor,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: AppTheme.textTertiary),
                            ),
                            Text(
                              ' · ${trip.vehicleModel}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: AppTheme.textTertiary),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'GHS ${trip.pricePerSeat.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      'per seat',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppTheme.textTertiary),
                    ),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTheme.space12),
              child: const Divider(),
            ),
            TripRoute(
              origin: trip.originLabel,
              destination: trip.destinationLabel,
              compact: true,
            ),
            const SizedBox(height: AppTheme.space12),
            Row(
              children: [
                Icon(Icons.access_time_rounded,
                    size: 14, color: AppTheme.textTertiary),
                const SizedBox(width: 4),
                Text(
                  formatter.format(trip.departureTime.toLocal()),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
                const Spacer(),
                SeatBadge(
                    available: trip.availableSeats, total: trip.totalSeats),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
