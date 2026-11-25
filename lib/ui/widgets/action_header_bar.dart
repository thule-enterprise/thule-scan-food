import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import '../../l10n.dart';

class ActionHeaderBar extends StatelessWidget {
  final bool isAnalyzing;
  final bool globalSaveEnabled;
  final VoidCallback onPickFile;
  final VoidCallback onTakePhoto;
  final ValueChanged<bool> onToggleSave;

  const ActionHeaderBar({
    super.key,
    required this.isAnalyzing,
    required this.globalSaveEnabled,
    required this.onPickFile,
    required this.onTakePhoto,
    required this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isAnalyzing ? null : onPickFile,
            icon: const Icon(Icons.file_open),
            label: Text(l10n.btnFile),
          ),
        ),
        if (Platform.isAndroid || Platform.isIOS) ...[
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isAnalyzing ? null : onTakePhoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(l10n.btnCamera),
            ),
          ),
        ],
        const SizedBox(width: 12),
        _SaveToggle(
          globalSaveEnabled: globalSaveEnabled,
          onToggleSave: onToggleSave,
        ),
      ],
    );
  }
}

class _SaveToggle extends StatelessWidget {
  final bool globalSaveEnabled;
  final ValueChanged<bool> onToggleSave;

  const _SaveToggle({
    required this.globalSaveEnabled,
    required this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 30,
          child: Switch(
            value: globalSaveEnabled,
            onChanged: onToggleSave,
            activeColor: Colors.green,
          ),
        ),
        Text(
          globalSaveEnabled ? "SAVE ON" : "SAVE OFF",
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: globalSaveEnabled ? Colors.green : Colors.grey,
          ),
        ),
      ],
    );
  }
}
