import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/models/ride_model.dart';
import 'package:carpooling_frontend/providers/ride_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class RequestRideScreen extends ConsumerStatefulWidget {
  const RequestRideScreen({super.key});

  @override
  ConsumerState<RequestRideScreen> createState() => _RequestRideScreenState();
}

class _RequestRideScreenState extends ConsumerState<RequestRideScreen> {
  final _pickupController = TextEditingController(text: 'Current Location');
  final _dropoffController = TextEditingController();
  String _selectedType = 'economy';
  bool _showDropoffError = false;

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  Future<void> _requestRide() async {
    if (_dropoffController.text.trim().isEmpty) {
      setState(() => _showDropoffError = true);
      return;
    }
    setState(() => _showDropoffError = false);

    final ride = await ref.read(rideNotifierProvider.notifier).request(
          pickupLabel: _pickupController.text.trim(),
          dropoffLabel: _dropoffController.text.trim(),
          rideType: _selectedType,
        );

    if (ride == null || !mounted) return;

    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DriverMatchedSheet(
        ride: ride,
        onDone: () {
          Navigator.pop(ctx);
          ref.read(rideNotifierProvider.notifier).reset();
          ref.invalidate(myRidesProvider);
          context.goNamed('bookings');
        },
        onCancel: () async {
          await ref
              .read(rideNotifierProvider.notifier)
              .cancel(ride.id);
          ref.invalidate(myRidesProvider);
          if (ctx.mounted) Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rideAsync = ref.watch(rideNotifierProvider);
    final isLoading = rideAsync is AsyncLoading;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Request a Ride'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.space24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Pickup / Dropoff ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppTheme.space16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                children: [
                  _LocationField(
                    controller: _pickupController,
                    icon: Icons.my_location_rounded,
                    iconColor: AppTheme.accent,
                    hint: 'Pickup location',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space8, vertical: 4),
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        Container(
                          width: 1.5,
                          height: 20,
                          color: AppTheme.divider,
                        ),
                      ],
                    ),
                  ),
                  _LocationField(
                    controller: _dropoffController,
                    icon: Icons.location_on_rounded,
                    iconColor: AppTheme.error,
                    hint: 'Where to?',
                    hasError: _showDropoffError,
                    onChanged: (_) {
                      if (_showDropoffError) {
                        setState(() => _showDropoffError = false);
                      }
                    },
                  ),
                ],
              ),
            ),

            if (_showDropoffError) ...[
              const SizedBox(height: 6),
              Text(
                'Please enter your destination',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.error),
              ),
            ],

            const SizedBox(height: AppTheme.space24),

            // ─── Ride Type ────────────────────────────────────────────
            Text('Choose Ride Type',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppTheme.space12),
            Row(
              children: [
                _RideTypeCard(
                  type: 'economy',
                  icon: Icons.directions_car_rounded,
                  label: 'Economy',
                  description: 'Affordable everyday rides',
                  price: 'from GHS 15',
                  selected: _selectedType == 'economy',
                  onTap: () => setState(() => _selectedType = 'economy'),
                ),
                const SizedBox(width: AppTheme.space12),
                _RideTypeCard(
                  type: 'comfort',
                  icon: Icons.airline_seat_recline_extra_rounded,
                  label: 'Comfort',
                  description: 'Newer cars, extra legroom',
                  price: 'from GHS 30',
                  selected: _selectedType == 'comfort',
                  onTap: () => setState(() => _selectedType = 'comfort'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.space12),
            _RideTypeCard(
              type: 'xl',
              icon: Icons.airport_shuttle_rounded,
              label: 'XL',
              description: 'Space for up to 6 passengers',
              price: 'from GHS 50',
              selected: _selectedType == 'xl',
              onTap: () => setState(() => _selectedType = 'xl'),
              fullWidth: true,
            ),

            const SizedBox(height: AppTheme.space24),

            // ─── Estimate Banner ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppTheme.space16),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(color: AppTheme.accent.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppTheme.accent, size: 18),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: Text(
                      'Fare is estimated based on distance and ride type. '
                      'Final price may vary slightly.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.space32),

            // ─── CTA ──────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: isLoading
                  ? _SearchingDriverButton()
                  : ElevatedButton.icon(
                      onPressed: _requestRide,
                      icon: const Icon(Icons.local_taxi_rounded, size: 20),
                      label: const Text('Request Ride'),
                      style: ElevatedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
            ),
            const SizedBox(height: AppTheme.space16),
          ],
        ),
      ),
    );
  }
}

class _LocationField extends StatelessWidget {
  const _LocationField({
    required this.controller,
    required this.icon,
    required this.iconColor,
    required this.hint,
    this.hasError = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final IconData icon;
  final Color iconColor;
  final String hint;
  final bool hasError;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: iconColor, size: 20),
        filled: true,
        fillColor: hasError
            ? AppTheme.error.withValues(alpha: 0.06)
            : AppTheme.surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: hasError
              ? const BorderSide(color: AppTheme.error, width: 1)
              : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: hasError
              ? const BorderSide(color: AppTheme.error, width: 1)
              : BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}

class _RideTypeCard extends StatelessWidget {
  const _RideTypeCard({
    required this.type,
    required this.icon,
    required this.label,
    required this.description,
    required this.price,
    required this.selected,
    required this.onTap,
    this.fullWidth = false,
  });

  final String type;
  final IconData icon;
  final String label;
  final String description;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppTheme.accent : AppTheme.divider;

    Widget card = GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(AppTheme.space16),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.accent.withValues(alpha: 0.1)
              : AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
        ),
        child: fullWidth
            ? Row(
                children: [
                  Icon(icon,
                      color: selected ? AppTheme.accent : AppTheme.textSecondary,
                      size: 28),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                    color: selected
                                        ? AppTheme.accent
                                        : AppTheme.textPrimary)),
                        Text(description,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  Text(price,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: selected
                                ? AppTheme.accent
                                : AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          )),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon,
                      color: selected ? AppTheme.accent : AppTheme.textSecondary,
                      size: 28),
                  const SizedBox(height: AppTheme.space8),
                  Text(label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: selected
                              ? AppTheme.accent
                              : AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(description,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppTheme.textSecondary)),
                  const SizedBox(height: AppTheme.space8),
                  Text(price,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: selected
                                ? AppTheme.accent
                                : AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          )),
                ],
              ),
      ),
    );

    return fullWidth ? card : Expanded(child: card);
  }
}

class _SearchingDriverButton extends StatefulWidget {
  @override
  State<_SearchingDriverButton> createState() => _SearchingDriverButtonState();
}

class _SearchingDriverButtonState extends State<_SearchingDriverButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  int _dots = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() => _dots = (_dots + 1) % 4);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotStr = '.' * _dots;
    return ElevatedButton.icon(
      onPressed: null,
      icon: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white.withValues(alpha: 0.8),
        ),
      ),
      label: Text('Finding your driver$dotStr'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle:
            const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ─── Driver Matched Bottom Sheet ────────────────────────────────────────────

class _DriverMatchedSheet extends StatelessWidget {
  const _DriverMatchedSheet({
    required this.ride,
    required this.onDone,
    required this.onCancel,
  });

  final RideModel ride;
  final VoidCallback onDone;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(
          AppTheme.space24, AppTheme.space24, AppTheme.space24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppTheme.space24),

          // Driver found header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: AppTheme.success, size: 22),
              ),
              const SizedBox(width: AppTheme.space12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Driver Found!',
                      style: Theme.of(context).textTheme.titleMedium),
                  if (ride.driverEta != null)
                    Text(
                      'Arriving in ~${ride.driverEta} min',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppTheme.space20),
          const Divider(),
          const SizedBox(height: AppTheme.space20),

          // Driver & vehicle info
          Row(
            children: [
              ProfileAvatar(
                imageUrl: ride.driverPicture,
                name: ride.driverName,
                radius: 26,
              ),
              const SizedBox(width: AppTheme.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ride.driverName ?? 'Driver',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (ride.driverRating != null)
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 14, color: AppTheme.warning),
                          const SizedBox(width: 3),
                          Text(ride.driverRating!.toStringAsFixed(1),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppTheme.textSecondary)),
                        ],
                      ),
                    if (ride.vehicleModel != null)
                      Text(
                        '${ride.vehicleColor ?? ''} ${ride.vehicleModel}'
                            .trim(),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.textTertiary),
                      ),
                    if (ride.vehiclePlate != null)
                      Text(
                        ride.vehiclePlate!,
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'GHS ${ride.estimatedPrice?.toStringAsFixed(0) ?? '--'}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    'estimated',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppTheme.textTertiary),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppTheme.space20),

          // Route recap
          Container(
            padding: const EdgeInsets.all(AppTheme.space12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: TripRoute(
              origin: ride.pickupLabel,
              destination: ride.dropoffLabel,
              compact: true,
            ),
          ),

          const SizedBox(height: AppTheme.space24),

          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Cancel Ride',
                  variant: AppButtonVariant.secondary,
                  onPressed: onCancel,
                ),
              ),
              const SizedBox(width: AppTheme.space12),
              Expanded(
                child: AppButton(
                  label: 'View in Trips',
                  onPressed: onDone,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
