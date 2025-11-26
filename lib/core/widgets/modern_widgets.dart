import 'package:fluent_ui/fluent_ui.dart';

import '../theme/app_theme.dart';

/// Modern Card Widget with shadows and curves
class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final bool elevated;
  final VoidCallback? onTap;

  const ModernCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.elevated = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = elevated
        ? AppTheme.elevatedCard(context, color: color)
        : AppTheme.modernCard(context, color: color);

    final widget = Container(
      padding: padding ?? const EdgeInsets.all(AppTheme.paddingLarge),
      decoration: decoration,
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: widget);
    }

    return widget;
  }
}

/// Modern Button with gradient
class ModernButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isLoading;
  final IconData? icon;

  const ModernButton({
    super.key,
    required this.child,
    this.onPressed,
    this.isPrimary = true,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = FluentTheme.of(context).brightness == Brightness.dark;

    if (isLoading) {
      return Button(
        onPressed: null,
        child: const SizedBox(
          width: 20,
          height: 20,
          child: ProgressRing(strokeWidth: 2),
        ),
      );
    }

    final buttonChild = icon != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(icon, size: 18), const SizedBox(width: 8), child],
          )
        : child;

    if (isPrimary) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [AppTheme.primaryDark, AppTheme.accentDark]
                : [AppTheme.primaryLight, AppTheme.accentLight],
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          boxShadow: [
            BoxShadow(
              color: (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                  .withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: onPressed,
          style: ButtonStyle(
            backgroundColor: ButtonState.all(Colors.transparent),
            shadowColor: ButtonState.all(Colors.transparent),
          ),
          child: buttonChild,
        ),
      );
    }

    return Button(onPressed: onPressed, child: buttonChild);
  }
}

/// Stats Card for Dashboard
class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      elevated: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              if (onTap != null)
                Icon(
                  FluentIcons.chevron_right,
                  size: 16,
                  color: FluentTheme.of(context).typography.caption?.color,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(
              color: FluentTheme.of(context).typography.caption?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.headlineLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: FluentTheme.of(context).typography.body?.color,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: AppTheme.bodySmall.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Section Header
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.paddingMedium),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.headlineMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: AppTheme.bodySmall.copyWith(
                      color: FluentTheme.of(context).typography.caption?.color,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
