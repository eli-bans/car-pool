import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/models/booking_model.dart';
import 'package:carpooling_frontend/providers/booking_provider.dart';
import 'package:carpooling_frontend/providers/trip_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

enum _BookingStep { confirm, payment, done }

const _networks = [
  {'id': 'mtn', 'name': 'MTN MoMo', 'color': 0xFFFFCC00},
  {'id': 'vodafone', 'name': 'Vodafone Cash', 'color': 0xFFE60000},
  {'id': 'airteltigo', 'name': 'AirtelTigo Money', 'color': 0xFF0073CF},
];

class BookingFlowScreen extends ConsumerStatefulWidget {
  const BookingFlowScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  _BookingStep _step = _BookingStep.confirm;
  int _seats = 1;
  String? _selectedNetwork;
  final _phoneController = TextEditingController();
  BookingModel? _createdBooking;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _createBooking() async {
    final notifier = ref.read(bookingNotifierProvider.notifier);
    final booking = await notifier.create(tripId: widget.tripId, seats: _seats);
    if (booking != null) {
      setState(() {
        _createdBooking = booking;
        _step = _BookingStep.payment;
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to create booking. Try again.'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _pay() async {
    if (_selectedNetwork == null || _phoneController.text.isEmpty) return;
    final notifier = ref.read(bookingNotifierProvider.notifier);
    final success = await notifier.initiatePayment(
      bookingId: _createdBooking!.id,
      network: _selectedNetwork!,
      phone: _phoneController.text.trim(),
    );
    if (success) {
      HapticFeedback.heavyImpact();
      setState(() => _step = _BookingStep.done);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment failed. Try again.'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(tripDetailProvider(widget.tripId));
    final bookingState = ref.watch(bookingNotifierProvider);
    final isLoading = bookingState.isLoading;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (_step == _BookingStep.payment) {
              setState(() => _step = _BookingStep.confirm);
            } else if (_step == _BookingStep.confirm) {
              context.pop();
            }
          },
        ),
        title: Text(_stepTitle()),
      ),
      body: tripAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accent)),
        error: (e, _) => const Center(child: Text('Failed to load trip')),
        data: (trip) {
          if (_step == _BookingStep.done) {
            return _DoneStep(
              bookingId: _createdBooking?.id ?? '',
              onGoHome: () => context.goNamed('home'),
              onViewBookings: () => context.goNamed('bookings'),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(AppTheme.space24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress indicator
                LinearProgressIndicator(
                  value: _step == _BookingStep.confirm ? 0.5 : 1.0,
                  backgroundColor: AppTheme.divider,
                  color: AppTheme.accent,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: AppTheme.space24),

                if (_step == _BookingStep.confirm) ...[
                  _ConfirmStep(
                    trip: trip,
                    seats: _seats,
                    onSeatsChanged: (v) => setState(() => _seats = v),
                  ),
                ] else ...[
                  _PaymentStep(
                    selectedNetwork: _selectedNetwork,
                    phoneController: _phoneController,
                    onNetworkSelected: (n) => setState(() => _selectedNetwork = n),
                    total: trip.pricePerSeat * _seats,
                  ),
                ],

                const Spacer(),

                AppButton(
                  label: _step == _BookingStep.confirm ? 'Confirm Booking' : 'Pay Now',
                  icon: _step == _BookingStep.confirm
                      ? Icons.check_rounded
                      : Icons.payment_rounded,
                  isLoading: isLoading,
                  onPressed: _step == _BookingStep.confirm ? _createBooking : _pay,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _stepTitle() {
    switch (_step) {
      case _BookingStep.confirm:
        return 'Confirm Booking';
      case _BookingStep.payment:
        return 'Payment';
      case _BookingStep.done:
        return 'Booked!';
    }
  }
}

class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({required this.trip, required this.seats, required this.onSeatsChanged});

  final dynamic trip;
  final int seats;
  final ValueChanged<int> onSeatsChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Trip Summary', style: Theme.of(context).textTheme.titleMedium),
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
        Text('Seats', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppTheme.space12),
        Row(
          children: [
            IconButton(
              onPressed: seats > 1 ? () => onSeatsChanged(seats - 1) : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
              color: AppTheme.accent,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                seats.toString(),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              onPressed: seats < (trip.availableSeats as int)
                  ? () => onSeatsChanged(seats + 1)
                  : null,
              icon: const Icon(Icons.add_circle_outline_rounded),
              color: AppTheme.accent,
            ),
            const Spacer(),
            Text(
              'Total: GHS ${(trip.pricePerSeat * seats).toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.accent,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.selectedNetwork,
    required this.phoneController,
    required this.onNetworkSelected,
    required this.total,
  });

  final String? selectedNetwork;
  final TextEditingController phoneController;
  final ValueChanged<String> onNetworkSelected;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.space16),
          decoration: BoxDecoration(
            color: AppTheme.accentSurface,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total to pay', style: Theme.of(context).textTheme.bodyMedium),
              Text(
                'GHS ${total.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.space24),
        Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppTheme.space12),
        ..._networks.map((n) {
          final isSelected = selectedNetwork == n['id'];
          return GestureDetector(
            onTap: () => onNetworkSelected(n['id'] as String),
            child: Container(
              margin: const EdgeInsets.only(bottom: AppTheme.space8),
              padding: const EdgeInsets.all(AppTheme.space16),
              decoration: BoxDecoration(
                color: isSelected
                    ? Color(n['color'] as int).withOpacity(0.1)
                    : AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(
                  color: isSelected
                      ? Color(n['color'] as int)
                      : AppTheme.divider,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(n['color'] as int),
                    ),
                  ),
                  const SizedBox(width: AppTheme.space12),
                  Text(
                    n['name'] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded,
                        color: AppTheme.accent, size: 20),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: AppTheme.space16),
        Text('MoMo Number', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppTheme.space8),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: '0XX XXX XXXX',
            prefixText: '+233  ',
          ),
        ),
      ],
    );
  }
}

class _DoneStep extends StatelessWidget {
  const _DoneStep({
    required this.bookingId,
    required this.onGoHome,
    required this.onViewBookings,
  });

  final String bookingId;
  final VoidCallback onGoHome;
  final VoidCallback onViewBookings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.space24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                color: AppTheme.success, size: 40),
          ),
          const SizedBox(height: AppTheme.space24),
          Text(
            'Booking Confirmed!',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppTheme.space8),
          Text(
            'Your payment is being processed. You\'ll receive a notification once confirmed.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: AppTheme.space12),
          if (bookingId.isNotEmpty)
            Text(
              'Booking ID: ${bookingId.substring(0, 8).toUpperCase()}',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: AppTheme.textTertiary),
            ),
          const SizedBox(height: AppTheme.space48),
          AppButton(label: 'View My Bookings', onPressed: onViewBookings),
          const SizedBox(height: AppTheme.space12),
          AppButton(
              label: 'Back to Home',
              variant: AppButtonVariant.secondary,
              onPressed: onGoHome),
        ],
      ),
    );
  }
}
