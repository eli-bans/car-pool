import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/providers/auth_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

// Profile Provider (Lazy Loaded)
final profileProvider = FutureProvider((ref) async {
  final meResp = await ApiClient.instance.get(ApiEndpoints.myProfile);
  try {
    final driverResp = await ApiClient.instance.get(ApiEndpoints.driverStatus);
    return {
      'user': meResp.data,
      'driver': driverResp.data,
    };
  } catch (_) {
    return {
      'user': meResp.data,
      'driver': null,
    };
  }
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        backgroundColor: AppTheme.surfaceCard,
        onRefresh: () async => ref.refresh(profileProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.space24),
          children: [
            // ─── Header ──────────────────────────────────────────────
            Center(
              child: Column(
                children: [
                  ProfileAvatar(
                    imageUrl: user?.profilePicture,
                    name: user?.fullName,
                    radius: 48,
                  ),
                  const SizedBox(height: AppTheme.space16),
                  Text(
                    user?.fullName ?? 'User',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppTheme.space4),
                  Text(
                    user?.phone ?? '',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: AppTheme.space12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star_rounded, color: AppTheme.warning, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${user?.ratingAverage.toStringAsFixed(1)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        ' (${user?.ratingCount} trips)',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.space48),

            // ─── Driver Status ───────────────────────────────────────
            profileAsync.when(
              loading: () => const ShimmerBox(height: 80),
              error: (_, __) => const SizedBox(),
              data: (data) {
                final driver = data['driver'] as Map<String, dynamic>?;
                if (driver == null) {
                  return _ProfileCard(
                    icon: Icons.directions_car_rounded,
                    title: 'Become a Driver',
                    subtitle: 'Offer rides and earn money',
                    onTap: () => context.pushNamed('driverApply'),
                  );
                }

                final status = driver['verification_status'] as String;
                if (status == 'pending') {
                  return _ProfileCard(
                    icon: Icons.hourglass_top_rounded,
                    title: 'Application Pending',
                    subtitle: 'We are reviewing your documents',
                    tag: 'In Review',
                    tagColor: AppTheme.warning,
                  );
                } else if (status == 'rejected') {
                  return _ProfileCard(
                    icon: Icons.error_outline_rounded,
                    title: 'Application Rejected',
                    subtitle: driver['rejection_reason'] ?? 'Please update your docs',
                    tag: 'Rejected',
                    tagColor: AppTheme.error,
                    onTap: () => context.pushNamed('driverApply'),
                  );
                }

                // Approved Driver
                return Column(
                  children: [
                    _ProfileCard(
                      icon: Icons.directions_car_rounded,
                      title: 'My Vehicles',
                      subtitle: 'Manage your cars',
                      onTap: () => context.pushNamed('vehicles'),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: AppTheme.space16),

            // ─── General ─────────────────────────────────────────────
            _ProfileCard(
              icon: Icons.person_outline_rounded,
              title: 'Personal Info',
            ),
            const SizedBox(height: AppTheme.space12),
            _ProfileCard(
              icon: Icons.payment_rounded,
              title: 'Payout Accounts',
              subtitle: 'Manage MoMo numbers',
            ),
            const SizedBox(height: AppTheme.space12),
            _ProfileCard(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
            ),

            const SizedBox(height: AppTheme.space48),

            // ─── Logout ──────────────────────────────────────────────
            AppButton(
              label: 'Log Out',
              variant: AppButtonVariant.ghost,
              icon: Icons.logout_rounded,
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.goNamed('phone');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.icon,
    required this.title,
    this.subtitle,
    this.tag,
    this.tagColor,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? tag;
  final Color? tagColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Icon(icon, color: AppTheme.textPrimary, size: 22),
            ),
            const SizedBox(width: AppTheme.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (tag != null)
              StatusBadge(label: tag!, color: tagColor ?? AppTheme.textPrimary)
            else if (onTap != null)
              const Icon(Icons.chevron_right_rounded,
                  color: AppTheme.textTertiary),
          ],
        ),
      ),
    );
  }
}
