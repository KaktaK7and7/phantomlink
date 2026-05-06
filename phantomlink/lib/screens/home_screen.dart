import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/smart_server.dart';
import '../services/vpn_service.dart';
import '../theme/app_theme.dart';
import '../widgets/connection_orb.dart';
import '../widgets/gothic_card.dart';
import '../widgets/status_pill.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vpnService = VpnServiceScope.of(context);

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _HomeBackdrop()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 860;
                final maxWidth = isWide ? 1040.0 : 540.0;

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 34 : 20,
                        vertical: 22,
                      ),
                      child: AnimatedBuilder(
                        animation: vpnService,
                        builder: (context, _) {
                          final header = _Header(status: vpnService.status);
                          final panel = _ConnectionPanel(
                            vpnService: vpnService,
                          );

                          return isWide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(child: header),
                                    const SizedBox(width: 34),
                                    Expanded(child: panel),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    header,
                                    const SizedBox(height: 28),
                                    panel,
                                  ],
                                );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBackdrop extends StatelessWidget {
  const _HomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.18,
          colors: [Color(0xFF151018), AppTheme.obsidian, AppTheme.voidBlack],
          stops: [0.0, 0.38, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _CathedralBackdropPainter()),
          Align(
            alignment: Alignment.topRight,
            child: FractionallySizedBox(
              widthFactor: 0.62,
              heightFactor: 0.50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image: AssetImage('assets/images/phantom_cover.jpg'),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(260),
                  ),
                  backgroundBlendMode: BlendMode.srcOver,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.18),
                      AppTheme.voidBlack.withValues(alpha: 0.84),
                    ],
                  ),
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  AppTheme.voidBlack.withValues(alpha: 0.10),
                  AppTheme.voidBlack.withValues(alpha: 0.70),
                  AppTheme.voidBlack,
                ],
                stops: const [0.0, 0.44, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.status});

  final VpnStatus status;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PhantomLogo(),
        const SizedBox(height: 30),
        Text(
          'PhantomLink',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Colors.white, AppTheme.chrome, Color(0xFF77757E)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(const Rect.fromLTWH(0, 0, 360, 72)),
            shadows: [
              Shadow(
                color: AppTheme.silver.withValues(alpha: 0.18),
                blurRadius: 26,
              ),
              Shadow(
                color: AppTheme.purple.withValues(alpha: 0.12),
                blurRadius: 34,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Private routing for the underground signal.',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.chrome,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 22),
        StatusPill(status: status),
        const SizedBox(height: 28),
        GothicCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.silver.withValues(alpha: 0.22),
                  ),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/phantom_cover.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                foregroundDecoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.42),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'A black-silver control surface with smart routing and sealed session telemetry.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConnectionPanel extends StatelessWidget {
  const _ConnectionPanel({required this.vpnService});

  final VpnService vpnService;

  @override
  Widget build(BuildContext context) {
    final routeService = vpnService.smartRouteService;
    final currentServer = routeService.currentServer;
    final speed = switch (vpnService.status) {
      VpnStatus.connected => '184.6 Mbps',
      VpnStatus.connecting => 'calibrating',
      VpnStatus.disconnected => '0 Mbps',
    };
    final latency = currentServer == null
        ? (vpnService.isConnecting ? 'probing' : '--')
        : '${currentServer.latencyMs} ms';
    final routeQuality = currentServer == null
        ? '--'
        : '${currentServer.trust.round()}%';

    return Column(
      children: [
        GothicCard(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            children: [
              ConnectionOrb(
                status: vpnService.status,
                onPressed: vpnService.toggleConnection,
              ),
              const SizedBox(height: 24),
              _SmartRouteCard(
                server: currentServer,
                statusText: routeService.statusText,
              ),
              const SizedBox(height: 12),
              _MetricsCard(
                speed: speed,
                latency: latency,
                routeQuality: routeQuality,
              ),
              const SizedBox(height: 12),
              _ObservedNodesCard(servers: routeService.servers),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.tune, size: 19),
                      label: const Text('Settings'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _showAuthDialog(context),
                      icon: const Icon(Icons.person_outline, size: 19),
                      label: const Text('Sign in'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SmartRouteCard extends StatelessWidget {
  const _SmartRouteCard({required this.server, required this.statusText});

  final SmartServer? server;
  final String statusText;

  @override
  Widget build(BuildContext context) {
    final selected = server;

    return _InsetPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppTheme.silver, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Route',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selected == null
                          ? statusText
                          : '${selected.label} (${selected.countryCode})',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (selected != null) const _AutoSelectedBadge(),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _CompactMetric(
                  label: 'Latency',
                  value: selected == null ? '--' : '${selected.latencyMs} ms',
                ),
              ),
              Expanded(
                child: _CompactMetric(
                  label: 'Trust',
                  value: selected == null
                      ? '--'
                      : selected.trust.toStringAsFixed(0),
                ),
              ),
              Expanded(
                child: _CompactMetric(
                  label: 'Score',
                  value: selected == null
                      ? '--'
                      : selected.score.toStringAsFixed(1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AutoSelectedBadge extends StatelessWidget {
  const _AutoSelectedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.silver.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppTheme.silver.withValues(alpha: 0.20)),
      ),
      child: Text(
        'Auto-selected',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 11),
      ),
    );
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 3),
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.silver,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _ObservedNodesCard extends StatelessWidget {
  const _ObservedNodesCard({required this.servers});

  final List<SmartServer> servers;

  @override
  Widget build(BuildContext context) {
    return _InsetPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Observed nodes',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          for (final server in servers) ...[
            _ObservedNodeRow(server: server),
            if (server.id != servers.last.id)
              Divider(
                height: 13,
                color: AppTheme.silver.withValues(alpha: 0.08),
              ),
          ],
        ],
      ),
    );
  }
}

class _ObservedNodeRow extends StatelessWidget {
  const _ObservedNodeRow({required this.server});

  final SmartServer server;

  @override
  Widget build(BuildContext context) {
    final status = server.isActive ? 'Active' : 'Observed';
    final latency = server.latencyMs == 0 ? '--' : '${server.latencyMs} ms';
    final trust = server.trust == 0 ? '--' : server.trust.toStringAsFixed(0);

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: server.isActive ? AppTheme.silver : AppTheme.mutedSilver,
            boxShadow: server.isActive
                ? [
                    BoxShadow(
                      color: AppTheme.silver.withValues(alpha: 0.26),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '${server.label} ${server.countryCode}',
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.chrome,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$latency / $trust',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 66,
          child: Text(
            status,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: server.isActive ? AppTheme.silver : AppTheme.mutedSilver,
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthDialog extends StatefulWidget {
  const _AuthDialog();

  @override
  State<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<_AuthDialog> {
  bool _isCreatingAccount = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.voidBlack.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: AppTheme.silver.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.silver.withValues(alpha: 0.09),
                blurRadius: 32,
                spreadRadius: -12,
              ),
              BoxShadow(
                color: AppTheme.purple.withValues(alpha: 0.10),
                blurRadius: 44,
                spreadRadius: -18,
                offset: const Offset(0, 18),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.chrome.withValues(alpha: 0.10),
                AppTheme.charcoal.withValues(alpha: 0.72),
                AppTheme.voidBlack.withValues(alpha: 0.96),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isCreatingAccount ? 'Create account' : 'Sign in',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment<bool>(value: false, label: Text('Sign in')),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('Create account'),
                  ),
                ],
                selected: {_isCreatingAccount},
                onSelectionChanged: (selection) {
                  setState(() => _isCreatingAccount = selection.first);
                },
              ),
              const SizedBox(height: 16),
              const TextField(
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const TextField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_isCreatingAccount) ...[
                const SizedBox(height: 12),
                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Confirm password',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Auth backend will be connected later'),
                    ),
                  );
                },
                child: Text(_isCreatingAccount ? 'Create account' : 'Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showAuthDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _AuthDialog(),
  );
}

class _MetricsCard extends StatelessWidget {
  const _MetricsCard({
    required this.speed,
    required this.latency,
    required this.routeQuality,
  });

  final String speed;
  final String latency;
  final String routeQuality;

  @override
  Widget build(BuildContext context) {
    return _InsetPanel(
      child: Row(
        children: [
          Expanded(
            child: _Metric(label: 'Throughput', value: speed),
          ),
          Container(
            width: 1,
            height: 42,
            color: AppTheme.silver.withValues(alpha: 0.12),
          ),
          Expanded(
            child: _Metric(label: 'Latency', value: latency),
          ),
          Container(
            width: 1,
            height: 42,
            color: AppTheme.silver.withValues(alpha: 0.12),
          ),
          Expanded(
            child: _Metric(label: 'Route quality', value: routeQuality),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 5),
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.silver,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

class _InsetPanel extends StatelessWidget {
  const _InsetPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppTheme.voidBlack.withValues(alpha: 0.60),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.silver.withValues(alpha: 0.14)),
      ),
      child: child,
    );
  }
}

class _PhantomLogo extends StatelessWidget {
  const _PhantomLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 116,
      height: 116,
      child: CustomPaint(painter: _PhantomLogoPainter()),
    );
  }
}

class _PhantomLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppTheme.silver.withValues(alpha: 0.70);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppTheme.silver.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    final crest = Path()
      ..moveTo(center.dx, 6)
      ..lineTo(size.width - 13, 26)
      ..lineTo(size.width - 22, size.height - 18)
      ..lineTo(center.dx, size.height - 6)
      ..lineTo(22, size.height - 18)
      ..lineTo(13, 26)
      ..close();

    canvas.drawPath(crest, glow);
    canvas.drawPath(crest, border);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'PL',
        style: TextStyle(
          color: AppTheme.silver,
          fontSize: 36,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - 22),
    );

    canvas.drawLine(
      Offset(center.dx, 19),
      Offset(center.dx, size.height - 19),
      border,
    );
    canvas.drawLine(
      Offset(center.dx - 21, center.dy + 26),
      Offset(center.dx + 21, center.dy + 26),
      border,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CathedralBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppTheme.silver.withValues(alpha: 0.055);
    final bright = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AppTheme.silver.withValues(alpha: 0.10);

    for (var i = 0; i < 7; i++) {
      final x = size.width * (i / 6);
      final h = size.height * (0.34 + (i.isEven ? 0.12 : 0.02));
      final arch = Path()
        ..moveTo(x - 70, size.height)
        ..lineTo(x - 70, h)
        ..quadraticBezierTo(x, h - 130, x + 70, h)
        ..lineTo(x + 70, size.height);
      canvas.drawPath(arch, line);
    }

    final center = Offset(size.width * 0.50, size.height * 0.48);
    for (var i = 0; i < 18; i++) {
      final angle = -math.pi + i * math.pi / 17;
      final p1 = Offset(
        center.dx + math.cos(angle) * 120,
        center.dy + math.sin(angle) * 42,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * 250,
        center.dy + math.sin(angle) * 86,
      );
      canvas.drawLine(p1, p2, line);
    }

    for (final x in [size.width * 0.18, size.width * 0.82]) {
      canvas.drawLine(Offset(x, 86), Offset(x, 160), bright);
      canvas.drawLine(Offset(x - 17, 116), Offset(x + 17, 116), bright);
      canvas.drawLine(Offset(x - 10, 144), Offset(x + 10, 144), bright);
    }

    final thorns = Path();
    for (var x = 0.0; x <= size.width; x += 34) {
      thorns
        ..moveTo(x, size.height)
        ..lineTo(x + 12, size.height - 42)
        ..lineTo(x + 24, size.height);
    }
    canvas.drawPath(thorns, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
