// Файл: lib/screens/cards_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/card_model.dart';
import '../widgets/card_item.dart';
import '../widgets/add_card_dialog.dart';
import '../services/settings_service.dart';
import 'settings_screen.dart';

class CardsScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  final VoidCallback? onLockRequested; // <--- Добавлен callback для блокировки

  const CardsScreen({
    super.key, 
    required this.onThemeChanged,
    this.onLockRequested, // <--- Инициализация
  });

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final SettingsService _settingsService = SettingsService();
  List<CardModel> _cards = [];

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    setState(() {
      _cards = _settingsService.cards;
    });
  }

  Future<void> _deleteCard(String id) async {
    if (_settingsService.settings.confirmDelete) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Удалить карту?'),
          content: const Text('Это действие нельзя отменить'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false), 
              child: const Text('Отмена')
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true), 
              child: const Text('Удалить', style: TextStyle(color: Colors.red))
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }
    await _settingsService.deleteCard(id);
    _loadCards();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    if (_settingsService.settings.showCopyNotifications) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label скопирован'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showLegalDocuments() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Правовая информация'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Приложение работает по принципу Local-First. Данные не передаются на серверы.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), 
            child: const Text('Закрыть')
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('💳 Мои карты'),
        centerTitle: true,
        elevation: 0,
        actions: [
          // <--- КНОПКА БЫСТРОЙ БЛОКИРОВКИ
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: 'Заблокировать приложение',
            onPressed: widget.onLockRequested, // Вызываем callback из main.dart
          ),
          
          // Кнопка настроек
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Настройки',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (ctx) => const SettingsScreen()),
              ).then((_) => _loadCards());
            },
          ),
          
          // Правовая информация
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Правовая информация',
            onPressed: _showLegalDocuments,
          ),
        ],
      ),
      body: _cards.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.credit_card, 
                    size: 80, 
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.5)
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Нет добавленных карт', 
                    style: Theme.of(context).textTheme.titleLarge
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _cards.length,
              itemBuilder: (context, index) {
                final card = _cards[index];
                return Dismissible(
                  key: Key(card.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.red, 
                      borderRadius: BorderRadius.circular(16)
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete, color: Colors.white, size: 32),
                  ),
                  onDismissed: (_) => _deleteCard(card.id),
                  child: CardItem(
                    card: card,
                    showFullNumber: !_settingsService.settings.autoHideNumbers,
                    onCopyNumber: () => _copyToClipboard(card.cardNumber, 'Номер карты'),
                    onCopyExpiry: () => _copyToClipboard(card.expiryDate, 'Срок действия'),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await showDialog(
            context: context, 
            builder: (ctx) => const AddCardDialog()
          );
          if (result == true) _loadCards();
        },
        icon: const Icon(Icons.add),
        label: const Text('Добавить карту'),
      ),
    );
  }
}
//A