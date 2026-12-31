import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Standardized page/section header uniting title, subtitle, and optional trailing CTA.
class AssetraSectionHeader extends StatelessWidget {
  const AssetraSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          AppSpacing.hMd,
          trailing!,
        ],
      ],
    );
  }
}

/// Consistent modern Forest Green hero surface with subtle gold outline and soft shadow.
class AssetraHeroSurface extends StatelessWidget {
  const AssetraHeroSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: AssetraGradients.hero,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(
          color: AssetraPalette.gold.withValues(alpha: 0.42),
        ),
        boxShadow: AssetraShadows.heroCard(),
      ),
      child: child,
    );
  }
}
