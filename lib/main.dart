// Файл: lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/cards_screen.dart';
import 'screens/pin_lock_screen.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Блокируем ориентацию только в портретный режим
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const CardWalletApp());
}

class CardWalletApp extends StatefulWidget {
  const CardWalletApp({super.key});

  @override
  State<CardWalletApp> createState() => _CardWalletAppState();
}

class _CardWalletAppState extends State<CardWalletApp> with WidgetsBindingObserver {
  final SettingsService _settingsService = SettingsService();
  bool _isLoaded = false;
  bool _isLocked = false;
  DateTime? _lastActivityTime;
  static const Duration _lockTimeout = Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Отслеживание сворачивания приложения
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _lastActivityTime = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      _checkLockTimeout();
    }
  }

  void _checkLockTimeout() {
    if (_lastActivityTime != null &&
        _settingsService.settings.enablePasscode &&
        _settingsService.settings.passcode.isNotEmpty) {
      final timePassed = DateTime.now().difference(_lastActivityTime!);
      if (timePassed > _lockTimeout) {
        setState(() {
          _isLocked = true;
        });
      }
    }
    _lastActivityTime = DateTime.now();
  }

  Future<void> _initApp() async {
    await _settingsService.loadSettings();
    setState(() {
      _isLoaded = true;
      _isLocked = _settingsService.settings.enablePasscode &&
          _settingsService.settings.passcode.isNotEmpty;
      _lastActivityTime = DateTime.now();
    });
  }

  void _updateTheme(ThemeMode mode) {
    setState(() {
      _settingsService.updateTheme(mode);
    });
  }

  void _unlockApp() {
    setState(() {
      _isLocked = false;
      _lastActivityTime = DateTime.now();
    });
  }

  // Метод для принудительной блокировки через кнопку
  void _lockAppNow() {
    setState(() {
      _isLocked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // Исправление ошибки Directionality: оборачиваем PinLockScreen в MaterialApp
    if (_isLocked) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: _settingsService.settings.themeMode,
        home: PinLockScreen(onUnlock: _unlockApp),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _lastActivityTime = DateTime.now();
      },
      child: MaterialApp(
        title: 'Card Wallet',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: _settingsService.settings.themeMode,
        home: CardsScreen(
          onThemeChanged: _updateTheme,
          onLockRequested: _lockAppNow, // <--- Передаем функцию блокировки
        ),
      ),
    );
  }
}