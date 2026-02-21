import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
  bool _loading = false;

  @override
  void dispose() {
    _ghCardController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_ghCardController.text.isEmpty || _licenseController.text.isEmpty) return;

    setState(() => _loading = true);
    try {
      await ApiClient.instance.post(ApiEndpoints.driverApply, data: {
        'ghana_card_number': _ghCardController.text.trim(),
        'license_number': _licenseController.text.trim(),
      });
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
        child: Column(
          children: [
            TextField(
              controller: _ghCardController,
              decoration: const InputDecoration(labelText: 'Ghana Card Number (GHA-XXXXXXXXX-X)'),
            ),
            const SizedBox(height: AppTheme.space16),
            TextField(
              controller: _licenseController,
              decoration: const InputDecoration(labelText: 'Driver License Number'),
            ),
            const Spacer(),
            AppButton(
              label: 'Submit Application',
              isLoading: _loading,
              onPressed: _submit,
            ),
          ],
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
