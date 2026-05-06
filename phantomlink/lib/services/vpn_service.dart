import 'package:flutter/widgets.dart';

import 'smart_route_service.dart';

enum VpnStatus { disconnected, connecting, connected }

class VpnService extends ChangeNotifier {
  VpnService({required this.smartRouteService}) {
    smartRouteService.addListener(notifyListeners);
  }

  final SmartRouteService smartRouteService;
  VpnStatus _status = VpnStatus.disconnected;

  VpnStatus get status => _status;

  bool get isConnected => _status == VpnStatus.connected;
  bool get isConnecting => _status == VpnStatus.connecting;

  Future<void> connect() async {
    if (_status == VpnStatus.connecting || _status == VpnStatus.connected) {
      return;
    }

    _status = VpnStatus.connecting;
    notifyListeners();

    // TODO: Replace mock route scan with backend/native secure engine handshake.
    await smartRouteService.scanServers();
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    _status = VpnStatus.connected;
    notifyListeners();
  }

  void disconnect() {
    if (_status == VpnStatus.disconnected) {
      return;
    }

    _status = VpnStatus.disconnected;
    smartRouteService.stop();
    notifyListeners();
  }

  void toggleConnection() {
    if (_status == VpnStatus.connected) {
      disconnect();
    } else {
      connect();
    }
  }

  @override
  void dispose() {
    smartRouteService.removeListener(notifyListeners);
    super.dispose();
  }
}

class VpnServiceScope extends InheritedNotifier<VpnService> {
  const VpnServiceScope({
    required VpnService service,
    required super.child,
    super.key,
  }) : super(notifier: service);

  static VpnService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<VpnServiceScope>();
    assert(scope != null, 'VpnServiceScope not found in context');
    return scope!.notifier!;
  }
}
