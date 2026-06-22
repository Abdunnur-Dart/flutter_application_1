import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../models/card_model.dart';









class AppSettings {



  
  ThemeMode themeMode;
  bool autoHideNumbers;
  bool confirmDelete;
  bool showCopyNotifications;
  bool enablePasscode;
  String passcode;
  String language;

  AppSettings({
    this.themeMode = ThemeMode.system,
    this.autoHideNumbers = true,
    this.confirmDelete = true,
    this.showCopyNotifications = false,
    this.enablePasscode = false,
    this.passcode = '',
    this.language = 'ru',
  });

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.index,
      'autoHideNumbers': autoHideNumbers,
      'confirmDelete': confirmDelete,
      'showCopyNotifications': showCopyNotifications,
      'enablePasscode': enablePasscode,
      'passcode': passcode,
      'language': language,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values[json['themeMode'] ?? 0],
      autoHideNumbers: json['autoHideNumbers'] ?? true,
      confirmDelete: json['confirmDelete'] ?? true,
      showCopyNotifications: json['showCopyNotifications'] ?? false,
      enablePasscode: json['enablePasscode'] ?? false,
      passcode: json['passcode'] ?? '',
      language: json['language'] ?? 'ru',
    );
  }
}




class SecurityUtils {
  static String hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
  
  static bool verifyPin(String inputPin, String hashedPin) {
    return hashPin(inputPin) == hashedPin;
  }
}


class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  AppSettings _settings = AppSettings();
  List<CardModel> _cards = [];

  AppSettings get settings => _settings;
  List<CardModel> get cards => _cards;

  Future<void> loadSettings() async {
    try {
      final settingsJson = await _storage.read(key: 'app_settings');
      if (settingsJson != null) {
        _settings = AppSettings.fromJson(jsonDecode(settingsJson));
      }
      
      final cardsJson = await _storage.read(key: 'user_cards');
      if (cardsJson != null) {
        final List<dynamic> decoded = jsonDecode(cardsJson);
        _cards = decoded.map((e) => CardModel.fromJson(e)).toList();
      }
    } catch (e) {
      print('Ошибка загрузки данных: $e');
    }
  }

  Future<void> _saveSettings() async {
    await _storage.write(key: 'app_settings', value: jsonEncode(_settings.toJson()));
  }

  Future<void> _saveCards() async {
    final cardsList = _cards.map((c) => c.toJson()).toList();
    await _storage.write(key: 'user_cards', value: jsonEncode(cardsList));
  }

  Future<void> updateTheme(ThemeMode theme) async {
    _settings.themeMode = theme;
    await _saveSettings();
  }

  Future<void> updateAutoHideNumbers(bool value) async {
    _settings.autoHideNumbers = value;
    await _saveSettings();
  }

  Future<void> updateConfirmDelete(bool value) async {
    _settings.confirmDelete = value;
    await _saveSettings();
  }

  Future<void> updateShowCopyNotifications(bool value) async {
    _settings.showCopyNotifications = value;
    await _saveSettings();
  }

  Future<void> updateEnablePasscode(bool value) async {
    _settings.enablePasscode = value;
    if (!value) _settings.passcode = '';
    await _saveSettings();
  }

  Future<void> updatePasscode(String passcode) async {
    _settings.passcode = passcode;
    await _saveSettings();
  }

  Future<void> addCard(CardModel card) async {
    _cards.add(card);
    await _saveCards();
  }

  Future<void> deleteCard(String id) async {
    _cards.removeWhere((card) => card.id == id);
    await _saveCards();
  }

  Future<void> clearAllData() async {
    _settings = AppSettings();
    _cards = [];
    await _storage.deleteAll();
  }
}