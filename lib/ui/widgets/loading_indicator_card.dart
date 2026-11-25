import 'package:flutter/material.dart';
import '../../l10n.dart';

class LoadingIndicatorCard extends StatelessWidget {
  final String status;
  final VoidCallback onCancel;

  const LoadingIndicatorCard({
    super.key,
    required this.status,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Column(
      children: [
        const LinearProgressIndicator(),
        const SizedBox(height: 12),
        Text(status, style: const TextStyle(fontStyle: FontStyle.italic)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onCancel,
          icon: const Icon(Icons.stop),
          label: Text(l10n.btnCancel),
        ),
      ],
    );
  }
}
