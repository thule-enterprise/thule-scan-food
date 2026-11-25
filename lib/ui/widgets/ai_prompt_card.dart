import 'package:flutter/material.dart';
import 'package:shared_core/services/vision/provider_factory.dart';
import 'package:shared_core/services/vision/ai_cost_estimator.dart';
import '../../l10n.dart';

class AiPromptCard extends StatelessWidget {
  final String status;
  final bool hasGeminiKey;
  final VoidCallback onStartAi;
  final VoidCallback onOpenSettings;

  const AiPromptCard({
    super.key,
    required this.status,
    required this.hasGeminiKey,
    required this.onStartAi,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    if (!hasGeminiKey) {
      return _buildAiDisabledBox(context, l10n);
    }

    return FutureBuilder<String>(
      future: ProviderFactory.getActiveModelId(),
      builder: (context, snapshot) {
        final currentModelId = snapshot.data ?? 'gemini:gemini_default';
        final friendlyName = AICostEstimator.getFriendlyModelName(currentModelId);
        final estimatedCost = AICostEstimator.estimateCallCost(modelId: currentModelId);

        final disclaimerText = l10n.aiDisclaimerWithModel
            .replaceAll('{modelName}', friendlyName);

        final costText = l10n.aiEstimatedCost
            .replaceAll('{cost}', estimatedCost);

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(
                status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: onStartAi,
                icon: const Icon(Icons.auto_awesome),
                label: Text(l10n.btnStartAi),
              ),
              const SizedBox(height: 8),
              Text(
                disclaimerText,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                costText,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.amber.shade900,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAiDisabledBox(BuildContext context, L10n l10n) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orangeAccent.withOpacity(0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.orange),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.statusLlmoffline,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.settingsDesc,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                ),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.vpn_key),
              label: Text(l10n.settingsTitle),
              onPressed: onOpenSettings,
            ),
          ),
        ],
      ),
    );
  }
}
