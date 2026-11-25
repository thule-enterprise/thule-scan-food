import 'package:flutter/material.dart';

/// Enum per definire l'origine del dato
enum DataSourceType { off, ai }

class SourceBadge extends StatelessWidget {
  final DataSourceType type;
  final String label;

  const SourceBadge({
    super.key,
    required this.type,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Logica colori fissa: Verde per OFF, Blu per AI
    final bool isOff = type == DataSourceType.off;
    final Color primaryColor = isOff ? Colors.green.shade700 : Colors.blue.shade700;
    final Color bgColor = isOff ? Colors.green.shade50 : Colors.blue.shade50;
    final IconData icon = isOff ? Icons.verified_user_rounded : Icons.auto_awesome_rounded;

    // 2. Struttura del Widget
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12), // Stile moderno ma professionale
        border: Border.all(color: primaryColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // Occupa solo lo spazio necessario
        children: [
          Icon(icon, size: 14, color: primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primaryColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
