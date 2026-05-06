import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/smart_server.dart';

enum SmartRouteState { idle, scanning, active }

class SmartRouteService extends ChangeNotifier {
  SmartRouteService({Random? random}) : _random = random ?? Random() {
    _servers = _seedServers();
  }

  static const double _emaAlpha = 0.32;
  static const double _trustWeight = 1.2;
  static const double _switchThreshold = 10;

  final Random _random;
  Timer? _timer;
  SmartRouteState _state = SmartRouteState.idle;
  List<SmartServer> _servers = const [];
  SmartServer? _currentServer;

  List<SmartServer> get servers => List.unmodifiable(_servers);
  SmartServer? get currentServer => _currentServer;
  SmartRouteState get state => _state;

  String get statusText => switch (_state) {
    SmartRouteState.active => 'Smart route active',
    SmartRouteState.scanning => 'Scanning',
    SmartRouteState.idle => 'No route',
  };

  Future<void> scanServers() async {
    if (_state == SmartRouteState.scanning ||
        _state == SmartRouteState.active) {
      return;
    }

    _state = SmartRouteState.scanning;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 450));
    _refreshServers();
    _state = SmartRouteState.active;
    notifyListeners();

    _timer ??= Timer.periodic(const Duration(seconds: 3), (_) {
      _refreshServers();
      notifyListeners();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _state = SmartRouteState.idle;
    _currentServer = null;
    _servers = [
      for (final server in _servers) server.copyWith(isActive: false),
    ];
    notifyListeners();
  }

  void _refreshServers() {
    // TODO: Replace this mock signal with real ping samples from backend/native code.
    final updated = <SmartServer>[];
    for (final server in _servers) {
      final sample = _fakeLatencyFor(server);
      final ema = server.emaLatency == 0
          ? sample.toDouble()
          : server.emaLatency * (1 - _emaAlpha) + sample * _emaAlpha;
      final trust = _calculateTrust(sample, ema);
      final score = ema - trust * _trustWeight;

      updated.add(
        server.copyWith(
          latencyMs: sample,
          emaLatency: ema,
          trust: trust,
          score: score,
          isActive: false,
        ),
      );
    }

    final best = updated.reduce((a, b) => a.score <= b.score ? a : b);
    final selected = _shouldSwitch(best) ? best : _currentServer ?? best;

    _servers = [
      for (final server in updated)
        server.copyWith(isActive: server.id == selected.id),
    ];
    _currentServer = _servers.firstWhere((server) => server.id == selected.id);
  }

  bool _shouldSwitch(SmartServer candidate) {
    final current = _currentServer;
    if (current == null) {
      return true;
    }

    return candidate.id == current.id ||
        candidate.score < current.score - _switchThreshold;
  }

  int _fakeLatencyFor(SmartServer server) {
    final baseline = switch (server.id) {
      'ash-gate' => 38,
      'silver-crypt' => 54,
      'black-spire' => 70,
      _ => 62,
    };
    final jitter = _random.nextInt(31) - 12;
    final occasionalSpike = _random.nextDouble() < 0.12
        ? _random.nextInt(36)
        : 0;
    return max(18, baseline + jitter + occasionalSpike);
  }

  double _calculateTrust(int sample, double ema) {
    final stabilityPenalty = (sample - ema).abs() * 1.8;
    final latencyPenalty = max(0, ema - 35) * 0.35;
    return (96 - stabilityPenalty - latencyPenalty).clamp(35, 99);
  }

  List<SmartServer> _seedServers() {
    // TODO: Hydrate this list from the route backend once real nodes exist.
    return const [
      SmartServer(
        id: 'ash-gate',
        host: 'ash-gate.mock.phantomlink.local',
        label: 'Ash Gate',
        countryCode: 'US',
        latencyMs: 0,
        emaLatency: 0,
        trust: 0,
        score: 0,
        isActive: false,
      ),
      SmartServer(
        id: 'silver-crypt',
        host: 'silver-crypt.mock.phantomlink.local',
        label: 'Silver Crypt',
        countryCode: 'DE',
        latencyMs: 0,
        emaLatency: 0,
        trust: 0,
        score: 0,
        isActive: false,
      ),
      SmartServer(
        id: 'black-spire',
        host: 'black-spire.mock.phantomlink.local',
        label: 'Black Spire',
        countryCode: 'JP',
        latencyMs: 0,
        emaLatency: 0,
        trust: 0,
        score: 0,
        isActive: false,
      ),
    ];
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
