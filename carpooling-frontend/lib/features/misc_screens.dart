import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Note: implementation depends on how params are passed. For now, shell placeholder.
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Search Results'),
      ),
      body: const Center(
        child: Text('Results will appear here.'),
      ),
    );
  }
}

class DriverApplyScreen extends ConsumerStatefulWidget {
  const DriverApplyScreen({super.key});

  @override
  ConsumerState<DriverApplyScreen> createState() => _DriverApplyScreenState();
}

class _DriverApplyScreenState extends ConsumerState<DriverApplyScreen> {
  final _ghCardController = TextEditingController();
  final _licenseController = TextEditingController();
  final _picker = ImagePicker();
  XFile? _ghanaCardFront;
  XFile? _ghanaCardBack;
  XFile? _selfie;
  bool _loading = false;

  @override
  void dispose() {
    _ghCardController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  Future<void> _pickGhanaCardFront() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() => _ghanaCardFront = file);
  }

  Future<void> _pickGhanaCardBack() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() => _ghanaCardBack = file);
  }

  Future<void> _pickSelfie() async {
    final file = await _picker.pickImage(source: ImageSource.camera);
    if (file == null) return;
    setState(() => _selfie = file);
  }

  Future<void> _submit() async {
    if (_ghCardController.text.isEmpty || _licenseController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in Ghana card and license number')),
      );
      return;
    }

    if (_ghanaCardFront == null || _ghanaCardBack == null || _selfie == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload Ghana card (front & back) and a selfie')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final frontBytes = await _ghanaCardFront!.readAsBytes();
      final backBytes = await _ghanaCardBack!.readAsBytes();
      final selfieBytes = await _selfie!.readAsBytes();

      final formData = FormData.fromMap({
        'ghana_card_number': _ghCardController.text.trim(),
        'license_number': _licenseController.text.trim(),
        // Assumed backend field names for file uploads:
        'ghana_card_front': MultipartFile.fromBytes(
          frontBytes,
          filename: _ghanaCardFront!.name,
        ),
        'ghana_card_back': MultipartFile.fromBytes(
          backBytes,
          filename: _ghanaCardBack!.name,
        ),
        'selfie': MultipartFile.fromBytes(
          selfieBytes,
          filename: _selfie!.name,
        ),
      });

      await ApiClient.instance.dio.post(
        ApiEndpoints.driverApply,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application submitted!')),
        );
        context.pop();
      }
    } catch (_) {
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
        title: const Text('Become a Driver'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.space24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _ghCardController,
                decoration: const InputDecoration(
                  labelText: 'Ghana Card Number (GHA-XXXXXXXXX-X)',
                ),
              ),
              const SizedBox(height: AppTheme.space16),
              TextField(
                controller: _licenseController,
                decoration: const InputDecoration(
                  labelText: 'Driver License Number',
                ),
              ),
              const SizedBox(height: AppTheme.space24),
              Text(
                'Upload Ghana Card',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.space12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _loading ? null : _pickGhanaCardFront,
                      icon: const Icon(Icons.credit_card_rounded),
                      label: Text(
                        _ghanaCardFront == null ? 'Front' : 'Front added',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _loading ? null : _pickGhanaCardBack,
                      icon: const Icon(Icons.credit_card_rounded),
                      label: Text(
                        _ghanaCardBack == null ? 'Back' : 'Back added',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.space24),
              Text(
                'Upload Selfie',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.space12),
              OutlinedButton.icon(
                onPressed: _loading ? null : _pickSelfie,
                icon: const Icon(Icons.photo_camera_rounded),
                label: Text(
                  _selfie == null ? 'Take selfie' : 'Selfie added',
                ),
              ),
              const SizedBox(height: AppTheme.space32),
              AppButton(
                label: 'Submit Application',
                isLoading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VehicleScreen extends ConsumerWidget {
  const VehicleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('My Vehicles'),
      ),
      body: const Center(child: Text('Vehicle management placeholder')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppTheme.accent,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class RateTripScreen extends ConsumerWidget {
  const RateTripScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Trip'),
      ),
      body: const Center(child: Text('Ratings placeholder')),
    );
  }
}

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Messages'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline_rounded,
                size: 64, color: AppTheme.textTertiary),
            SizedBox(height: 16),
            Text('Coming Soon', style: TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
