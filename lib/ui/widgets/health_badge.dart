import 'package:flutter/material.dart';
import '../../l10n.dart';

class HealthBadge extends StatelessWidget {
  final String label;
  final bool? isAlert; // null = grigio (neutro), true = rosso (alert), false = verde (ok)
  final IconData icon;

  const HealthBadge({
    super.key,
    required this.label,
    required this.isAlert,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Definiamo il colore in base allo stato di allerta
    final Color color;
    if (isAlert == null) {
      color = Colors.grey.shade600;
    } else {
      color = isAlert! ? Colors.red.shade700 : Colors.green.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        // Sfondo leggermente colorato per dare profondità
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            label.toUpperCase(), // Forza il maiuscolo per uniformità
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Wrapper per la griglia dei bollini nutrizionali
class HealthBadgesWrap extends StatelessWidget {
  final Map<String, dynamic>? bollini;

  const HealthBadgesWrap({
    super.key,
    required this.bollini,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final b = bollini ?? {};

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        HealthBadge(
          label: l10n.labelSugar,
          isAlert: b['zuccheri_alti'],
          icon: Icons.bakery_dining,
        ),
        HealthBadge(
          label: l10n.labelSalt,
          isAlert: b['sale_alto'],
          icon: Icons.waves,
        ),
        HealthBadge(
          label: l10n.labelFat,
          isAlert: b['grassi_alti'],
          icon: Icons.opacity,
        ),
        if (b['ultra_processato'] != null)
          HealthBadge(
            label: l10n.tagUltraProcessed,
            isAlert: b['ultra_processato'] == true,
            icon: Icons.warning_amber,
          ),
      ],
    );
  }
}
