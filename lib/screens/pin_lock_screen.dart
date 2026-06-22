import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlock;
  const PinLockScreen({super.key, required this.onUnlock});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final _pinController = TextEditingController();
  final _settingsService = SettingsService();
  String _error = '';

  void _checkPin() {
    if (_pinController.text == _settingsService.settings.passcode) {
      widget.onUnlock();
    } else {
      setState(() {
        _error = 'Неверный код';
        _pinController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 64, color: Colors.blue),
              const SizedBox(height: 24),
              const Text('Введите код доступа', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 16),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  errorText: _error.isEmpty ? null : _error,
                  border: const OutlineInputBorder(),
                  hintText: '****',
                ),
                onSubmitted: (_) => _checkPin(),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _checkPin,
                child: const Text('Разблокировать'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}