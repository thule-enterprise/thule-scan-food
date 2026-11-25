import 'package:flutter/material.dart';
import 'package:shared_core/services/secure_storage_service.dart';
import 'package:shared_core/services/app_preferences_service.dart';
import 'package:shared_core/services/vision/open_router_service.dart';
import '../../l10n.dart';

class ApiSettingsScreen extends StatefulWidget {
  const ApiSettingsScreen({Key? key}) : super(key: key);

  @override
  _ApiSettingsScreenState createState() => _ApiSettingsScreenState();
}

class _ApiSettingsScreenState extends State<ApiSettingsScreen> {
  final TextEditingController _geminiController = TextEditingController();
  final TextEditingController _azureController = TextEditingController();
  final TextEditingController _azureEndpointController = TextEditingController();
  final TextEditingController _openRouterController = TextEditingController();

  bool _isLoading = true;
  bool _isLoadingModels = false;
  List<OpenRouterModelInfo> _openRouterModels = [];
  String? _selectedOpenRouterModel;

  @override
  void initState() {
    super.initState();
    _loadSavedKeys();
  }

  @override
  void dispose() {
    _geminiController.dispose();
    _azureController.dispose();
    _azureEndpointController.dispose();
    _openRouterController.dispose();
    super.dispose();
  }

  // 1. Aggiungi la variabile di stato dentro _ApiSettingsScreenState:
  String _activeProvider = 'gemini';

  // 2. Aggiorna _loadSavedKeys() per recuperare il provider attivo:
  Future<void> _loadSavedKeys() async {
    try {
      final geminiKey = await SecureStorageService.getGeminiKey() ?? '';
      final azureKey = await SecureStorageService.getAzureKey() ?? '';
      final azureEndpoint = await SecureStorageService.getAzureEndpoint() ?? '';
      final openRouterKey = await SecureStorageService.getOpenRouterKey() ?? '';
      final activeProvider = await AppPreferencesService.getActiveProvider();

      if (mounted) {
        setState(() {
          _geminiController.text = geminiKey;
          _azureController.text = azureKey;
          _azureEndpointController.text = azureEndpoint;
          _openRouterController.text = openRouterKey;
          _activeProvider = activeProvider;
          _isLoading = false;
        });
      }

      await _fetchOpenRouterModels();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchOpenRouterModels() async {
    if (!mounted) return;
    setState(() => _isLoadingModels = true);

    final models = await OpenRouterService.fetchVisionModels();
    final savedModel = await AppPreferencesService.getOpenRouterModel();

    if (mounted) {
      setState(() {
        _openRouterModels = models;
        _isLoadingModels = false;

        if (models.isNotEmpty) {
          final bool isSavedModelStillValid = models.any((m) => m.id == savedModel);

          if (savedModel != null && isSavedModelStillValid) {
            _selectedOpenRouterModel = savedModel;
          } else {
            _selectedOpenRouterModel = models.first.id;
            AppPreferencesService.saveOpenRouterModel(_selectedOpenRouterModel!);
          }
        } else {
          _selectedOpenRouterModel = null;
        }
      });
    }
  }

  Future<void> _saveKey(String keyType, String value, String successMessage, String emptyMessage) async {
    if (value.trim().isEmpty) {
      _showSnackBar(emptyMessage, isError: true);
      return;
    }
    setState(() => _isLoading = true);

    if (keyType == 'gemini') {
      await SecureStorageService.saveGeminiKey(value);
    } else if (keyType == 'azure') {
      await SecureStorageService.saveAzureKey(value);
    } else if (keyType == 'azure_endpoint') {
      await SecureStorageService.saveAzureEndpoint(value);
    } else if (keyType == 'openrouter') {
      await SecureStorageService.saveOpenRouterKey(value);
    }

    await _loadSavedKeys();
    _showSnackBar(successMessage);
  }

  Future<void> _deleteKey(String keyType, TextEditingController controller, String deleteMessage) async {
    setState(() => _isLoading = true);

    if (keyType == 'gemini') {
      await SecureStorageService.deleteGeminiKey();
    } else if (keyType == 'azure') {
      await SecureStorageService.deleteAzureKey();
    } else if (keyType == 'azure_endpoint') {
      await SecureStorageService.deleteAzureEndpoint();
    } else if (keyType == 'openrouter') {
      await SecureStorageService.deleteOpenRouterKey();
    }

    controller.clear();
    await _loadSavedKeys();
    _showSnackBar(deleteMessage);
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : Colors.green[700]
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text(l10n.settingsDesc, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // --- SELEZIONE PROVIDER ATTIVO ---
                Text(
                  l10n.labelActiveProvider,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment<String>(
                      value: 'gemini',
                      label: Text(l10n.providerGemini),
                      icon: const Icon(Icons.auto_awesome),
                    ),
                    ButtonSegment<String>(
                      value: 'openRouter',
                      label: Text(l10n.providerOpenRouter),
                      icon: const Icon(Icons.alt_route),
                    ),
                  ],
                  selected: {_activeProvider},
                  onSelectionChanged: (Set<String> newSelection) async {
                    final selected = newSelection.first;
                    setState(() => _activeProvider = selected);
                    await AppPreferencesService.saveActiveProvider(selected);
                  },
                ),

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // --- GEMINI ---
                _buildKeyInputField(
                  title: l10n.labelGeminiKey,
                  controller: _geminiController,
                  hint: l10n.hintEnterKey,
                  obscure: true,
                  saveLabel: l10n.btnSave,
                  deleteLabel: l10n.btnDelete,
                  onSave: () => _saveKey('gemini', _geminiController.text, l10n.msgKeySaved, l10n.msgKeyEmpty),
                  onDelete: () => _deleteKey('gemini', _geminiController, l10n.msgKeyDeleted),
                ),

                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),

                // --- OPENROUTER ---
                _buildKeyInputField(
                  title: l10n.labelOpenRouterKey,
                  controller: _openRouterController,
                  hint: l10n.hintEnterKey,
                  obscure: true,
                  saveLabel: l10n.btnSave,
                  deleteLabel: l10n.btnDelete,
                  onSave: () => _saveKey('openrouter', _openRouterController.text, l10n.msgKeySaved, l10n.msgKeyEmpty),
                  onDelete: () => _deleteKey('openrouter', _openRouterController, l10n.msgKeyDeleted),
                ),

                const SizedBox(height: 16),

                // --- DROPDOWN SELEZIONE MODELLO OPENROUTER ---
                Text(
                  l10n.labelOpenRouterModel,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _isLoadingModels
                    ? Row(
                        children: [
                          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                          const SizedBox(width: 12),
                          Text(l10n.msgLoadingModels, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      )
                    : _openRouterModels.isEmpty
                        ? Text(l10n.msgNoModelsFound, style: const TextStyle(color: Colors.orange))
                        : DropdownButtonFormField<String>(
                            value: _selectedOpenRouterModel,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                            hint: Text(l10n.hintSelectModel),
                            items: _openRouterModels.map((model) {
                              return DropdownMenuItem<String>(
                                value: model.id,
                                child: Text(
                                  model.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (String? newSlug) async {
                              if (newSlug != null) {
                                setState(() => _selectedOpenRouterModel = newSlug);
                                await AppPreferencesService.saveOpenRouterModel(newSlug);
                              }
                            },
                          ),

                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),

                // --- AZURE ENDPOINT ---
                _buildKeyInputField(
                  title: l10n.labelAzureEndpoint,
                  controller: _azureEndpointController,
                  hint: l10n.hintEnterEndpoint,
                  obscure: false,
                  saveLabel: l10n.btnSaveEndpoint,
                  deleteLabel: l10n.btnDelete,
                  onSave: () => _saveKey('azure_endpoint', _azureEndpointController.text, l10n.msgKeySaved, l10n.msgKeyEmpty),
                  onDelete: () => _deleteKey('azure_endpoint', _azureEndpointController, l10n.msgKeyDeleted),
                ),

                const SizedBox(height: 24),

                // --- AZURE KEY ---
                _buildKeyInputField(
                  title: l10n.labelAzureKey,
                  controller: _azureController,
                  hint: l10n.hintEnterKey,
                  obscure: true,
                  saveLabel: l10n.btnSave,
                  deleteLabel: l10n.btnDelete,
                  onSave: () => _saveKey('azure', _azureController.text, l10n.msgKeySaved, l10n.msgKeyEmpty),
                  onDelete: () => _deleteKey('azure', _azureController, l10n.msgKeyDeleted),
                ),
              ],
            ),
    );
  }

  Widget _buildKeyInputField({
    required String title,
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required String saveLabel,
    required String deleteLabel,
    required VoidCallback onSave,
    required VoidCallback onDelete,
  }) {
    final hasValue = controller.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (hasValue) ...[
              TextButton.icon(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: Text(deleteLabel, style: const TextStyle(color: Colors.red)),
                onPressed: onDelete,
              ),
              const SizedBox(width: 8),
            ],
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: Text(saveLabel),
              onPressed: onSave,
            ),
          ],
        ),
      ],
    );
  }
}
