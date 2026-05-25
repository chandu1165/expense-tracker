import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Security')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PIN protection',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.hasPin
                        ? 'PIN lock is active. You can lock the app or disable it.'
                        : 'Create a 4 digit PIN to protect the app locally.',
                  ),
                  const SizedBox(height: 14),
                  if (!state.hasPin) ...[
                    TextField(
                      controller: _pinController,
                      maxLength: 4,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New PIN',
                        prefixIcon: Icon(Icons.pin),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _savePin,
                      icon: const Icon(Icons.lock),
                      label: const Text('Enable PIN lock'),
                    ),
                  ] else ...[
                    FilledButton.icon(
                      onPressed: () => context.read<AppState>().lockNow(),
                      icon: const Icon(Icons.lock),
                      label: const Text('Lock now'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.read<AppState>().disablePin(),
                      icon: const Icon(Icons.lock_open),
                      label: const Text('Disable PIN'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.fingerprint),
              title: const Text('Fingerprint authentication'),
              subtitle: const Text(
                'This needs native biometric setup. PIN lock is working now as the secure fallback.',
              ),
              trailing: Icon(
                state.hasPin ? Icons.verified_user : Icons.info_outline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _savePin() async {
    final pin = _pinController.text.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 4 digit PIN.')),
      );
      return;
    }
    await context.read<AppState>().setPin(pin);
    if (!mounted) return;
    _pinController.clear();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('PIN lock enabled.')));
  }
}
