// Файл: lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settingsService = SettingsService();
  final _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Если код уже был установлен, показываем звездочки или оставляем пустым для нового ввода
    if (_settingsService.settings.passcode.isNotEmpty) {
      _pinController.text = _settingsService.settings.passcode;
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _savePasscode() async {
    final pin = _pinController.text.trim();
    
    if (pin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Код должен содержать минимум 4 цифры')),
      );
      return;
    }

    // Сохраняем код и включаем защиту
    await _settingsService.updatePasscode(pin);
    await _settingsService.updateEnablePasscode(true);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Код доступа успешно установлен!')),
      );
    }
  }

  Future<void> _disablePasscode() async {
    await _settingsService.updateEnablePasscode(false);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settingsService.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки безопасности')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
// В файле lib/screens/settings_screen.dart внутри метода build

SwitchListTile(
  title: const Text('Включить код доступа'),
  subtitle: const Text('Требовать ввод PIN при запуске'),
  value: settings.enablePasscode,
  onChanged: (value) async { // <--- Добавлено async
    if (value) {
      // Если включаем, просто меняем состояние UI, чтобы показать поле ввода
      // Но также нужно сохранить флаг enablePasscode как true, иначе он не запомнится
      await _settingsService.updateEnablePasscode(true);
    } else {
      // Если выключаем, отключаем защиту и очищаем код
      await _disablePasscode();
    }
    // Обновляем UI после изменения данных
    setState(() {});
  },
),
          
          if (settings.enablePasscode) ...[
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Придумайте PIN-код:', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'PIN-код',
                  border: OutlineInputBorder(),
                  hintText: 'Минимум 4 цифры',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                onPressed: _savePasscode,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Сохранить код'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}