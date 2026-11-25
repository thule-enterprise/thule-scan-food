import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../l10n.dart';

class ImagePreviewWidget extends StatelessWidget {
  final Uint8List imageBytes;
  final bool isAnalyzing;
  final VoidCallback onRemovePhoto;

  const ImagePreviewWidget({
    super.key,
    required this.imageBytes,
    required this.isAnalyzing,
    required this.onRemovePhoto,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(
            imageBytes,
            height: 220,
            fit: BoxFit.contain,
          ),
        ),
        if (!isAnalyzing)
          TextButton.icon(
            onPressed: onRemovePhoto,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: Text(
              l10n.btnRemovePhoto,
              style: const TextStyle(color: Colors.red),
            ),
          ),
      ],
    );
  }
}
