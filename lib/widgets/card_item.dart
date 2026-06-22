import 'package:flutter/material.dart';
import '../models/card_model.dart';

class CardItem extends StatefulWidget {
  final CardModel card;
  final bool showFullNumber;
  final VoidCallback onCopyNumber;
  final VoidCallback onCopyExpiry;

  const CardItem({
    super.key,
    required this.card,
    required this.showFullNumber,
    required this.onCopyNumber,
    required this.onCopyExpiry,
  });

  @override
  State<CardItem> createState() => _CardItemState();
}

class _CardItemState extends State<CardItem> {
  bool _showFullNumber = false;

  @override
  void initState() {
    super.initState();
    _showFullNumber = widget.showFullNumber;
  }

  @override
  void didUpdateWidget(CardItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showFullNumber != widget.showFullNumber) {
      setState(() {
        _showFullNumber = widget.showFullNumber;
      });
    }
  }

  Color _getCardColor(String type) {
    switch (type.toLowerCase()) {
      case 'visa': return const Color(0xFF1A237E);
      case 'mastercard': return const Color(0xFFB71C1C);
      case 'mir': return const Color(0xFF1B5E20);
      default: return const Color(0xFF37474F);
    }
  }

  IconData _getCardIcon(String type) {
    switch (type.toLowerCase()) {
      case 'visa': return Icons.payment;
      case 'mastercard': return Icons.credit_card;
      case 'mir': return Icons.account_balance;
      default: return Icons.credit_card;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = _getCardColor(widget.card.cardType);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cardColor, cardColor.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _showFullNumber = !_showFullNumber;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(_getCardIcon(widget.card.cardType), color: Colors.white, size: 28),
                        const SizedBox(width: 8),
                        Text(
                          widget.card.cardType.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(_showFullNumber ? Icons.visibility_off : Icons.visibility, color: Colors.white, size: 20),
                      onPressed: () {
                        setState(() {
                          _showFullNumber = !_showFullNumber;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  _showFullNumber ? widget.card.cardNumber : widget.card.maskedNumber,
                  style: const TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 2, fontFamily: 'monospace'),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ВЛАДЕЛЕЦ', style: TextStyle(color: Colors.white70, fontSize: 10)),
                          const SizedBox(height: 4),
                          Text(
                            widget.card.cardHolder.toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('СРОК ДЕЙСТВИЯ', style: TextStyle(color: Colors.white70, fontSize: 10)),
                        const SizedBox(height: 4),
                        Text(
                          widget.card.expiryDate,
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCopyButton(icon: Icons.copy, label: 'Номер', onTap: widget.onCopyNumber),
                    _buildCopyButton(icon: Icons.calendar_today, label: 'Срок', onTap: widget.onCopyExpiry),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCopyButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}