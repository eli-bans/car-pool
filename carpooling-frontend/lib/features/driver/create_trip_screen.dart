import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/models/user_model.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class CreateTripScreen extends ConsumerStatefulWidget {
  const CreateTripScreen({super.key});

  @override
  ConsumerState<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends ConsumerState<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _priceController = TextEditingController();
  final _seatsController = TextEditingController(text: '4');
  final _notesController = TextEditingController();

  DateTime? _departureTime;
  String? _selectedVehicleId;
  List<VehicleModel> _vehicles = [];
  bool _loading = false;
  bool _loadingVehicles = true;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadVehicles() async {
    try {
      final resp = await ApiClient.instance.get(ApiEndpoints.vehicles);
      final data = resp.data as Map<String, dynamic>;
      final items = data['results'] as List? ?? data['data'] as List? ?? resp.data as List? ?? [];
      setState(() {
        _vehicles = (items as List)
            .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
            .where((v) => v.isActive)
            .toList();
        _loadingVehicles = false;
        if (_vehicles.isNotEmpty) _selectedVehicleId = _vehicles.first.id;
      });
    } catch (_) {
      setState(() => _loadingVehicles = false);
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx)
            .copyWith(colorScheme: const ColorScheme.dark(primary: AppTheme.accent)),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx)
            .copyWith(colorScheme: const ColorScheme.dark(primary: AppTheme.accent)),
        child: child!,
      ),
    );
    if (time == null) return;

    setState(() {
      _departureTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_departureTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select departure time')),
      );
      return;
    }
    if (_selectedVehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a vehicle first')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await ApiClient.instance.post(ApiEndpoints.trips, data: {
        'vehicle': _selectedVehicleId,
        'origin': {'type': 'Point', 'coordinates': [-0.187, 5.6037]},
        'destination': {'type': 'Point', 'coordinates': [-0.2, 5.62]},
        'origin_label': _originController.text.trim(),
        'destination_label': _destinationController.text.trim(),
        'departure_time': _departureTime!.toUtc().toIso8601String(),
        'price_per_seat': double.parse(_priceController.text),
        'total_seats': int.parse(_seatsController.text),
        if (_notesController.text.isNotEmpty) 'notes': _notesController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip created successfully!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Offer a Ride'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.space24),
          children: [
            // ─── Route ─────────────────────────────────────────────
            _SectionLabel(label: 'Route'),
            _FormField(
              controller: _originController,
              hint: 'Starting from',
              icon: Icons.my_location_rounded,
              iconColor: AppTheme.accent,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: AppTheme.space8),
            _FormField(
              controller: _destinationController,
              hint: 'Going to',
              icon: Icons.location_on_rounded,
              iconColor: AppTheme.error,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),

            const SizedBox(height: AppTheme.space24),

            // ─── Schedule ──────────────────────────────────────────
            _SectionLabel(label: 'Schedule'),
            GestureDetector(
              onTap: _pickDateTime,
              child: Container(
                padding: const EdgeInsets.all(AppTheme.space16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(
                    color: _departureTime != null ? AppTheme.accent : AppTheme.divider,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      color: _departureTime != null ? AppTheme.accent : AppTheme.textTertiary,
                      size: 20,
                    ),
                    const SizedBox(width: AppTheme.space12),
                    Text(
                      _departureTime != null
                          ? DateFormat('EEE, MMM d · hh:mm a').format(_departureTime!)
                          : 'Select departure date & time',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: _departureTime != null
                                ? AppTheme.textPrimary
                                : AppTheme.textTertiary,
                          ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppTheme.space24),

            // ─── Pricing & Seats ───────────────────────────────────
            _SectionLabel(label: 'Pricing & Seats'),
            Row(
              children: [
                Expanded(
                  child: _FormField(
                    controller: _priceController,
                    hint: 'Price per seat (GHS)',
                    icon: Icons.attach_money_rounded,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v!.isEmpty) return 'Required';
                      if (double.tryParse(v) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.space8),
                Expanded(
                  child: _FormField(
                    controller: _seatsController,
                    hint: 'Total seats',
                    icon: Icons.event_seat_rounded,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v!.isEmpty) return 'Required';
                      if (int.tryParse(v) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.space24),

            // ─── Vehicle ───────────────────────────────────────────
            _SectionLabel(label: 'Vehicle'),
            if (_loadingVehicles)
              const ShimmerBox(height: 56)
            else if (_vehicles.isEmpty)
              GestureDetector(
                onTap: () => context.pushNamed('vehicles'),
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.space16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentSurface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add_circle_rounded, color: AppTheme.accent),
                      const SizedBox(width: AppTheme.space8),
                      Text('Add a vehicle first',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.accent,
                              )),
                    ],
                  ),
                ),
              )
            else
              DropdownButtonFormField<String>(
                value: _selectedVehicleId,
                dropdownColor: AppTheme.surfaceElevated,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    borderSide: const BorderSide(color: AppTheme.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    borderSide: const BorderSide(color: AppTheme.divider),
                  ),
                ),
                items: _vehicles
                    .map(
                      (v) => DropdownMenuItem(
                        value: v.id,
                        child: Text('${v.color} ${v.model} · ${v.plateNumber}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedVehicleId = v),
              ),

            const SizedBox(height: AppTheme.space24),

            // ─── Notes ─────────────────────────────────────────────
            _SectionLabel(label: 'Notes (optional)'),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'e.g. No smoking. Luggage OK.',
                filled: true,
                fillColor: AppTheme.surfaceElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
              ),
            ),

            const SizedBox(height: AppTheme.space32),

            AppButton(
              label: 'Post Trip',
              icon: Icons.check_rounded,
              isLoading: _loading,
              onPressed: _submit,
            ),

            const SizedBox(height: AppTheme.space24),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.space8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.iconColor,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final Color? iconColor;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: Theme.of(context).textTheme.bodyMedium,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: iconColor ?? AppTheme.textTertiary, size: 20),
      ),
    );
  }
}
