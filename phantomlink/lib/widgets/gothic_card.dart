import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GothicCard extends StatelessWidget {
  const GothicCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.voidBlack.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppTheme.silver.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.silver.withValues(alpha: 0.08),
            blurRadius: 28,
            spreadRadius: -16,
            offset: const Offset(0, -6),
          ),
          BoxShadow(
            color: AppTheme.purple.withValues(alpha: 0.07),
            blurRadius: 42,
            spreadRadius: -18,
            offset: const Offset(0, 18),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.62),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.chrome.withValues(alpha: 0.10),
            AppTheme.charcoal.withValues(alpha: 0.64),
            AppTheme.voidBlack.withValues(alpha: 0.94),
          ],
        ),
      ),
      child: child,
    );
  }
}
