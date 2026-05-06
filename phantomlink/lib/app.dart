import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/smart_route_service.dart';
import 'services/vpn_service.dart';
import 'theme/app_theme.dart';

class PhantomLinkApp extends StatefulWidget {
  const PhantomLinkApp({super.key});

  @override
  State<PhantomLinkApp> createState() => _PhantomLinkAppState();
}

class _PhantomLinkAppState extends State<PhantomLinkApp> {
  late final SmartRouteService _smartRouteService = SmartRouteService();
  late final VpnService _vpnService = VpnService(
    smartRouteService: _smartRouteService,
  );

  @override
  void dispose() {
    _vpnService.dispose();
    _smartRouteService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VpnServiceScope(
      service: _vpnService,
      child: MaterialApp(
        title: 'PhantomLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: const HomeScreen(),
      ),
    );
  }
}
