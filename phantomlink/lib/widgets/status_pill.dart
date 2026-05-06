import 'package:flutter/material.dart';

import '../services/vpn_service.dart';
import '../theme/app_theme.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({required this.status, super.key});

  final VpnStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      VpnStatus.disconnected => ('Exposed', AppTheme.danger),
      VpnStatus.connecting => ('Connecting', AppTheme.purple),
      VpnStatus.connected => ('Protected', AppTheme.success),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.38)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 22,
            spreadRadius: -8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: AppTheme.silver),
          ),
        ],
      ),
    );
  }
}
