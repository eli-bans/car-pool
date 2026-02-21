import 'package:flutter/material.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';

/// Primary full-width button with loading state
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.small = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final height = small ? 44.0 : 54.0;

    switch (variant) {
      case AppButtonVariant.primary:
        return SizedBox(
          height: height,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        );
      case AppButtonVariant.secondary:
        return SizedBox(
          height: height,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        );
      case AppButtonVariant.ghost:
        return SizedBox(
          height: height,
          child: TextButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        );
    }
  }
}

enum AppButtonVariant { primary, secondary, ghost }

/// Status badge chip
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
      ),
    );
  }
}

/// Profile avatar with rating overlay
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.rating,
    this.radius = 20,
  });

  final String? imageUrl;
  final String? name;
  final double? rating;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: AppTheme.surfaceElevated,
          backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
          child: imageUrl == null
              ? Text(
                  (name?.isNotEmpty == true ? name![0].toUpperCase() : '?'),
                  style: TextStyle(
                    fontSize: radius * 0.8,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                )
              : null,
        ),
        if (rating != null) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star_rounded, size: 12, color: AppTheme.warning),
              const SizedBox(width: 2),
              Text(
                rating!.toStringAsFixed(1),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.textPrimary,
                    ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Seat availability indicator
class SeatBadge extends StatelessWidget {
  const SeatBadge({super.key, required this.available, required this.total});

  final int available;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = available == 0
        ? AppTheme.error
        : available <= 2
            ? AppTheme.warning
            : AppTheme.success;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event_seat_rounded, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          '$available/$total',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

/// Section header
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (action != null) action!,
      ],
    );
  }
}

/// Divider line with label
class LabeledDivider extends StatelessWidget {
  const LabeledDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: AppTheme.textTertiary)),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Trip route line widget (origin → destination)
class TripRoute extends StatelessWidget {
  const TripRoute({
    super.key,
    required this.origin,
    required this.destination,
    this.compact = false,
  });

  final String origin;
  final String destination;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textStyle = compact
        ? Theme.of(context).textTheme.bodySmall
        : Theme.of(context).textTheme.bodyMedium;

    return IntrinsicHeight(
      child: Row(
        children: [
          // Vertical line with dots
          Column(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accent,
                ),
              ),
              Expanded(
                child: Container(
                  width: 1.5,
                  color: AppTheme.divider,
                  margin: const EdgeInsets.symmetric(vertical: 3),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.accent, width: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          // Labels
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(origin,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              SizedBox(height: compact ? 12 : 16),
              Text(destination,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shimmer loading placeholder
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key, required this.height, this.width, this.radius = 8});

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
