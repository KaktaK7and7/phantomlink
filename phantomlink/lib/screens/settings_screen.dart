import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/gothic_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoConnect = true;
  bool _killSwitch = false;
  String _protocol = 'Phantom UDP';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  'Connection profile',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Placeholders for policies the native secure engine can own later.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 22),
                GothicCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: _autoConnect,
                        onChanged: (value) {
                          setState(() => _autoConnect = value);
                        },
                        title: const Text('Auto connect'),
                        subtitle: const Text('Connect on app launch'),
                      ),
                      Divider(
                        height: 1,
                        color: AppTheme.silver.withValues(alpha: 0.08),
                      ),
                      SwitchListTile(
                        value: _killSwitch,
                        onChanged: (value) {
                          setState(() => _killSwitch = value);
                        },
                        title: const Text('Kill switch'),
                        subtitle: const Text('Block traffic if tunnel drops'),
                      ),
                      Divider(
                        height: 1,
                        color: AppTheme.silver.withValues(alpha: 0.08),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        child: DropdownButtonFormField<String>(
                          initialValue: _protocol,
                          dropdownColor: AppTheme.charcoal,
                          decoration: const InputDecoration(
                            labelText: 'Protocol placeholder',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Phantom UDP',
                              child: Text('Phantom UDP'),
                            ),
                            DropdownMenuItem(
                              value: 'WireGuard ready',
                              child: Text('WireGuard ready'),
                            ),
                            DropdownMenuItem(
                              value: 'IKEv2 ready',
                              child: Text('IKEv2 ready'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _protocol = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: AppTheme.voidBlack,
    );
  }
}
