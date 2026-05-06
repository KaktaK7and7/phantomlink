import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/vpn_service.dart';
import '../theme/app_theme.dart';

class ConnectionOrb extends StatefulWidget {
  const ConnectionOrb({
    required this.status,
    required this.onPressed,
    super.key,
  });

  final VpnStatus status;
  final VoidCallback onPressed;

  @override
  State<ConnectionOrb> createState() => _ConnectionOrbState();
}

class _ConnectionOrbState extends State<ConnectionOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isProtected = widget.status == VpnStatus.connected;
    final isConnecting = widget.status == VpnStatus.connecting;
    final accent = isProtected
        ? AppTheme.silver
        : isConnecting
        ? AppTheme.purple
        : AppTheme.danger;
    final label = switch (widget.status) {
      VpnStatus.connected => 'PROTECTED',
      VpnStatus.connecting => 'CONNECTING',
      VpnStatus.disconnected => 'EXPOSED',
    };

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: isConnecting ? null : widget.onPressed,
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, _) {
            final pulse = isProtected ? _pulseController.value : 0.0;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              width: 238,
              height: 238,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: isProtected ? 0.20 : 0.12),
                    AppTheme.obsidian.withValues(alpha: 0.92),
                    AppTheme.voidBlack,
                  ],
                  stops: const [0.0, 0.54, 1.0],
                ),
                border: Border.all(
                  color: accent.withValues(alpha: isProtected ? 0.74 : 0.42),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18 + pulse * 0.20),
                    blurRadius: 38 + pulse * 36,
                    spreadRadius: -14 + pulse * 4,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.86),
                    blurRadius: 42,
                    offset: const Offset(0, 24),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size.square(214),
                    painter: _GothicOrbPainter(color: accent, pulse: pulse),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isProtected
                            ? Icons.shield_outlined
                            : Icons.power_settings_new,
                        color: accent,
                        size: 34,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        label,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppTheme.silver,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isProtected ? 'shadow circuit sealed' : 'tap to veil',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppTheme.mutedSilver),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GothicOrbPainter extends CustomPainter {
  const _GothicOrbPainter({required this.color, required this.pulse});

  final Color color;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final line = Paint()
      ..color = color.withValues(alpha: 0.32 + pulse * 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;
    final sharp = Paint()
      ..color = AppTheme.silver.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius * 0.94, line);
    canvas.drawCircle(center, radius * 0.71, line);

    for (var i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + i * math.pi / 6;
      final outer = Offset(
        center.dx + math.cos(angle) * radius * 0.99,
        center.dy + math.sin(angle) * radius * 0.99,
      );
      final inner = Offset(
        center.dx + math.cos(angle) * radius * 0.84,
        center.dy + math.sin(angle) * radius * 0.84,
      );
      canvas.drawLine(inner, outer, sharp);
    }

    final cross = Path()
      ..moveTo(center.dx, center.dy - radius * 0.58)
      ..lineTo(center.dx, center.dy + radius * 0.50)
      ..moveTo(center.dx - radius * 0.27, center.dy - radius * 0.20)
      ..lineTo(center.dx + radius * 0.27, center.dy - radius * 0.20)
      ..moveTo(center.dx - radius * 0.16, center.dy + radius * 0.08)
      ..lineTo(center.dx + radius * 0.16, center.dy + radius * 0.08);
    canvas.drawPath(cross, sharp);

    final sigil = Path()
      ..moveTo(center.dx, center.dy - radius * 0.78)
      ..lineTo(center.dx + radius * 0.48, center.dy + radius * 0.42)
      ..lineTo(center.dx - radius * 0.48, center.dy + radius * 0.42)
      ..close();
    canvas.drawPath(sigil, line);
  }

  @override
  bool shouldRepaint(covariant _GothicOrbPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pulse != pulse;
  }
}
