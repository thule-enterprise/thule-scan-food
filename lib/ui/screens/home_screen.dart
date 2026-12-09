import 'dart:typed_data';
import 'dart:io' show Platform, File;
import 'dart:async';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_core/services/secure_storage_service.dart';
import 'package:shared_core/services/app_preferences_service.dart';

// Servizi Core
import 'package:shared_core/services/sensor_service.dart';
import 'package:shared_core/services/vision/provider_factory.dart';
import 'package:shared_core/services/ocr/ocr_factory.dart';
import 'package:shared_core/services/ocr/ocr_service.dart';
import 'package:shared_core/services/ocr/ocr_smart_refiner.dart';
import 'package:shared_core/models/scan_result.dart';
import 'package:shared_core/services/ocr/logic/ocr_processor.dart';
import 'package:shared_core/services/config_service.dart';
import 'package:shared_core/services/vision/ai_cost_estimator.dart';

// Servizi Locali e Modelli
import 'api_settings_screen.dart';
import '../../services/off_service.dart';
import '../../l10n.dart';
import '../../services/nutrition_parser.dart';
import '../../models/product_model.dart';
import '../widgets/product_detail_view.dart';
import '../widgets/source_badge.dart';
import '../../services/label_refinery.dart';
import '../../data/database/database_helper.dart';
import 'help_screen.dart';

// Nuovi Widget Estratti
import '../widgets/health_badge.dart';
import '../widgets/image_preview_widget.dart';
import '../widgets/action_header_bar.dart';
import '../widgets/loading_indicator_card.dart';
import '../widgets/ai_prompt_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _lastOcrText;
  List<String> _lastOcrLines = [];
  int _activeOperationId = 0;
  bool _isCanceled = false;
  bool _globalSaveEnabled = true;
  bool _hasGeminiKey = false;
  Uint8List? _imageBytes;

  DataSourceType _currentSource = DataSourceType.off;
  bool _isAnalyzing = false;
  bool _showAiPrompt = false;
  String _status = "";
  String? _lastDetectedDomain;
  String? _lastAnalyzedModelConfig;
  Map<String, dynamic>? _analysisResult;

  String _activeModelId = 'gemini:gemini_default';
  String _appVersion = '';

  final SensorService _sensorService = SensorService();
  final OffService _offService = OffService();

  @override
  void initState() {
    super.initState();
    _initializeScreenState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _appVersion = info.version;
    });
  }

  Future<void> _initializeScreenState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() {
          _globalSaveEnabled = prefs.getBool('global_save_enabled') ?? true;
        });
      }
    } catch (e) {
      debugPrint("Error loading switch state from SharedPreferences: $e");
    }

    await _checkKeyPresence();
  }

  Future<void> _loadActiveModel() async {
    final modelId = await ProviderFactory.getActiveModelId();
    if (mounted) {
      setState(() {
        _activeModelId = modelId;
      });
    }
  }

  Future<void> _checkKeyPresence() async {
    try {
      final key = await SecureStorageService.getGeminiKey() ?? '';
      if (mounted) {
        setState(() {
          _hasGeminiKey = key.trim().isNotEmpty;
        });
      }
    } catch (e) {
      debugPrint("Error checking Gemini key presence: $e");
      if (mounted) {
        setState(() {
          _hasGeminiKey = false;
        });
      }
    }
  }

  Future<void> _toggleSaveEnabled(bool value) async {
    setState(() {
      _globalSaveEnabled = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('global_save_enabled', value);
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ApiSettingsScreen(),
      ),
    ).then((_) async {
      _checkKeyPresence();
      await _checkIfModelChanged();
    });
  }

  @override
  void dispose() {
    _sensorService.dispose();
    super.dispose();
  }

  void _resetToHome() {
    final l10n = L10n.of(context);
    setState(() {
      _activeOperationId++;
      _isCanceled = true;
      _imageBytes = null;
      _analysisResult = null;
      _isAnalyzing = false;
      _currentSource = DataSourceType.off;
      _status = l10n.statusReady;
    });
  }

  Future<void> _handleAcquisition(Uint8List bytes) async {
    final l10n = L10n.of(context);
    final int currentId = _activeOperationId;
    OCRService? ocrService;

    setState(() {
      _imageBytes = bytes;
      _analysisResult = null;
      _isCanceled = false;
      _isAnalyzing = true;
      _status = l10n.statusOcrRunning;
      _showAiPrompt = false;
    });

    try {
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/temp_scan_$currentId.jpg');
      await file.writeAsBytes(bytes, flush: true);

      if (_isCanceled || currentId != _activeOperationId) return;

      String? detectedBarcode;
      String? rawOcrText;

      try {
        final result = await _sensorService.performRawScan(file);
        detectedBarcode = result.barcode;
      } catch (e) {
        debugPrint("ML Kit skipped (Expected on Desktop): $e");
      }

      if (!_isCanceled) {
        ocrService = await OCRFactory.create();
        print('🔍 [DEBUG HomeScreen] ocrService ottenuto: ${ocrService?.runtimeType ?? "NULL"}');
        if (ocrService != null) {
          setState(() => _status = l10n.statusOcrDeep);

          final ocrResult = await ocrService.extractText(file);

          print('🔍 [DEBUG HomeScreen] ocrResult ottenuto: $ocrResult');

          if (_isCanceled || currentId != _activeOperationId) return;

          if (detectedBarcode == null && ocrResult.reconstructedBarcode != null) {
            detectedBarcode = ocrResult.reconstructedBarcode;
          }

          final refiner = OcrSmartRefiner();

          final refined = refiner.refine(List<Map<String, dynamic>>.from(
            ocrResult.blocks.map((b) => {
              'text': b.text,
              'x': b.x * 2000,
              'y': (b.y + (b.height / 2)) * 2000,
              'height': b.height * 2000
            })
          ));

          final processedData = OCRProcessor.process(ocrResult);

          if (refined.fullText.isNotEmpty) {
            rawOcrText = refined.fullText;
          } else {
            rawOcrText = processedData['fullText'] as String? ?? ocrResult.fullText;
          }

          print("🔍 HOME ASSIGNMENT: rawOcrText contiene µ? ${rawOcrText.contains('\u00B5')}");
          if (rawOcrText.contains('ug')) {
            print("⚠️ ATTENZIONE: rawOcrText ha già 'ug' subito dopo l'assegnazione!");
          }

          if ((rawOcrText ?? "").isNotEmpty) {
            rawOcrText = ConfigService().sanitize(rawOcrText!);
            rawOcrText = rawOcrText!.toLowerCase();

            final evaluation = ConfigService().evaluateContext(rawOcrText!, 'food');

            if (!evaluation.isPertinent) {
              print("[SHARED_CORE] ⚠️ CONTESTO NON PERTINENTE RILEVATO! Dominio: ${evaluation.detectedDomain} (Punteggio: ${evaluation.confidenceScore})");

              setState(() {
                _analysisResult = {
                  'barcode': detectedBarcode,
                  'raw_ocr': rawOcrText,
                  'fullText': rawOcrText,
                  'product_name': l10n.unknownProduct,
                  'is_partial': true,
                  'detectedDomain': evaluation.detectedDomain,
                };
              });
            }
          }

          if (detectedBarcode == null && (rawOcrText ?? "").isNotEmpty) {
            detectedBarcode = _searchBarcodeInText(rawOcrText!);
          }
        }
      }

      if (_isCanceled || currentId != _activeOperationId) return;

      if (rawOcrText != null) {
        _lastOcrLines = rawOcrText!
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }

      Map<String, dynamic>? offData;
      if (detectedBarcode != null && !_isCanceled) {
        setState(() => _status = l10n.statusSearchingOff);
        final scanResult = await _offService.getProduct(detectedBarcode.trim());

        if (_isCanceled || currentId != _activeOperationId) return;

        if (scanResult.status == ScanStatus.success) {
          offData = scanResult.data;
        }
      }

      if (_isCanceled || currentId != _activeOperationId) return;

      setState(() {
        _isAnalyzing = false;
        _showAiPrompt = true;
        _lastOcrText = rawOcrText;

        final localEvaluation = (rawOcrText ?? "").isNotEmpty
            ? ConfigService().evaluateContext(rawOcrText!, 'food')
            : null;
        final String? localDomain = localEvaluation?.detectedDomain;

        if (offData != null) {
          if (localDomain != null && localDomain != 'food' && localDomain != 'books') {
            debugPrint("--- [OFF_PROTECTION] 🛡️ Rilevato corpo estraneo forte dall'OCR ($localDomain). Ignoro il dominio OFF. ---");
            _lastDetectedDomain = localDomain;

            _analysisResult = {
              'source': 'off',
              'barcode': detectedBarcode,
              'raw_ocr': rawOcrText,
              'fullText': rawOcrText,
              'product_name': offData['product_name'] ?? l10n.statusDone,
              'marca': offData['marca'],
              'is_partial': true,
              'detectedDomain': localDomain,
              'dominio': localDomain,
              'domain': localDomain,
            };
          } else {
            final String fallbackDomain = localDomain ?? 'food';

            _analysisResult = Map<String, dynamic>.from(offData)..addAll({
              'source': 'off',
              'detectedDomain': fallbackDomain,
              'dominio': fallbackDomain,
              'domain': fallbackDomain,
              'verdetto': fallbackDomain,
            });

            _lastDetectedDomain = fallbackDomain;
          }
          _currentSource = DataSourceType.off;
          _status = l10n.officialData;
        } else if ((rawOcrText ?? "").trim().isNotEmpty) {
          // 🌟 Valutazione diretta del contesto tramite ConfigService
          final evaluation = ConfigService().evaluateContext(rawOcrText!, 'food');
          final bool hasRealFoodTriggers = evaluation.confidenceScore > 25;

          if (localDomain == 'food' && !hasRealFoodTriggers) {
            _status = l10n.unknownProduct;
            _lastDetectedDomain = null;
            _analysisResult = {
              'barcode': detectedBarcode,
              'raw_ocr': rawOcrText,
              'fullText': rawOcrText,
              'product_name': l10n.unknownProduct,
              'is_partial': true,
              'detectedDomain': null,
              'dominio': null,
              'domain': null,
            };
          } else {
            _lastDetectedDomain = localDomain;
            final String fallbackDomain = localDomain ?? 'food';

            _analysisResult = {
              'barcode': detectedBarcode,
              'raw_ocr': rawOcrText,
              'fullText': rawOcrText,
              'product_name': l10n.statusDone,
              'is_partial': true,
              'detectedDomain': fallbackDomain,
              'dominio': fallbackDomain,
              'domain': fallbackDomain,
              'verdetto': fallbackDomain,
            };
            _currentSource = DataSourceType.off;
            _status = l10n.statusDone;
          }
        } else {
          // OCR totalmente vuoto e nessuna corrispondenza trovata nel database
          _status = l10n.unknownProduct;
          _lastDetectedDomain = null;
          _analysisResult = null;
        }
      });
    } catch (e) {
      debugPrint("Critical acquisition error: $e");
      if (mounted && currentId == _activeOperationId && !_isCanceled) {
        setState(() {
          _isAnalyzing = false;
          _status = "Error: $e";
          _showAiPrompt = true;
        });
      }
    } finally {
      await ocrService?.dispose();
    }
  }

  String? _searchBarcodeInText(String text) {
    if (text.isEmpty) return null;

    String flatText = text.replaceAll('\n', ' ').trim();
    final RegExp barcodeRegex = RegExp(r'(?:\d\s*){8,13}');
    final matches = barcodeRegex.allMatches(flatText);

    List<String> validCandidates = [];

    for (var match in matches) {
      String clean = match.group(0)!.replaceAll(RegExp(r'\s+'), '');
      if (_isValidEan(clean)) {
        validCandidates.add(clean);
      }
    }

    if (validCandidates.isEmpty) return null;

    print("--- [DEBUG CHECKSUM] Candidati validi trovati: $validCandidates ---");
    return validCandidates.last;
  }

  bool _isValidEan(String code) {
    if (code.length != 8 && code.length != 12 && code.length != 13) return false;

    String fullCode = code.length == 12 ? '0$code' : code;

    int sum = 0;
    for (int i = 0; i < fullCode.length - 1; i++) {
      int digit = int.parse(fullCode[i]);
      if (fullCode.length == 13) {
        sum += (i % 2 == 0) ? digit : digit * 3;
      } else {
        sum += (i % 2 == 0) ? digit * 3 : digit;
      }
    }

    int checksum = (10 - (sum % 10)) % 10;
    int lastDigit = int.parse(fullCode[fullCode.length - 1]);

    return checksum == lastDigit;
  }

  Future<void> _callGeminiAnalysis(Uint8List bytes) async {
    final l10n = L10n.of(context);
    final int currentId = ++_activeOperationId;

    setState(() {
      _isAnalyzing = true;
      _status = l10n.statusAiRunning;
    });

    try {
      final provider = await ProviderFactory.createActiveProvider();
      final dynamic response = await provider.analyze(bytes, l10n.aiPrompt);

      if (currentId != _activeOperationId || !mounted) return;

      if (response == null) {
        final activeProviderName = await AppPreferencesService.getActiveProvider();
        final String activeKey = (activeProviderName == 'openRouter')
            ? (await SecureStorageService.getOpenRouterKey() ?? '')
            : (await SecureStorageService.getGeminiKey() ?? '');

        final hasKey = activeKey.trim().isNotEmpty;

        setState(() {
          _isAnalyzing = false;
          if (!hasKey) {
            _status = l10n.statusLlmoffline;
            _showAiPrompt = false;
          } else {
            _status = l10n.errorNetwork;
            _showAiPrompt = true;
          }
        });

        if (!hasKey && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.statusLlmoffline),
              backgroundColor: Colors.orange[800],
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      Map<String, dynamic> parsedData = (response is String)
          ? NutritionParser.analyze(response)
          : Map<String, dynamic>.from(response);

      final String? effectiveBarcode =
          _analysisResult?['barcode'] ?? parsedData['barcode'];

      final refinedData = LabelRefinery.refine(
        barcode: effectiveBarcode ?? "",
        ocrLines: _lastOcrLines ?? [],
        aiJson: parsedData,
      );

      if (refinedData['verdetto'] != null) {
        refinedData['verdetto'] = refinedData['verdetto'].toString().replaceAll(
              "{{alcohol_note}}",
              l10n.alcoholScoreNote,
            );
      }

      final String? aiDomain = parsedData['domain'] ?? parsedData['dominio_rilevato'];

      String finalDomain = _lastDetectedDomain ?? 'food';

      if (aiDomain != null && aiDomain.isNotEmpty) {
        if (_lastDetectedDomain != aiDomain) {
          debugPrint("--- [UI_ALIGNMENT] 🔄 Override dominio applicato: da '$_lastDetectedDomain' a '$aiDomain' ---");
          finalDomain = aiDomain;
        }
      }

      refinedData['detectedDomain'] = finalDomain;
      refinedData['dominio'] = finalDomain;
      refinedData['domain'] = finalDomain;

      _lastDetectedDomain = finalDomain;

      if (_globalSaveEnabled) {
        try {
          if (!_isCanceled && currentId == _activeOperationId) {
            final nutritionalData = {
              'energy_kcal': _asDouble(parsedData['energia']),
              'fat': _asDouble(parsedData['grassi']),
              'saturated_fat': _asDouble(parsedData['grassi_saturi']),
              'carbohydrates': _asDouble(parsedData['carboidrati']),
              'sugars': _asDouble(parsedData['zuccheri']),
              'proteins': _asDouble(parsedData['proteine']),
              'salt': _asDouble(parsedData['sale']),
            };

            await DatabaseHelper().saveFullAnalysis(
              productMap: refinedData,
              nutritionalMap: nutritionalData,
              userNotes: refinedData['verdetto'],
            );
            debugPrint("--- [DATABASE] Salvataggio ok per ID: $currentId ---");
          } else {
            debugPrint("--- [DATABASE] Scrittura saltata: operazione non più attiva ---");
          }
        } catch (e) {
          debugPrint("--- [DATABASE ERROR] $e ---");
        }
      }

      if (mounted && currentId == _activeOperationId) {
        final activeProvider = await AppPreferencesService.getActiveProvider();
        final activeModel = await AppPreferencesService.getSelectedModelForProvider(activeProvider);

        setState(() {
          _isAnalyzing = false;
          _status = l10n.statusDone;
          _analysisResult = refinedData;
          _showAiPrompt = false;
          _currentSource = DataSourceType.ai;
          _lastAnalyzedModelConfig = "$activeProvider:$activeModel";
        });
        debugPrint("--- [UI] Analisi terminata con successo per ID: $currentId (Config: $_lastAnalyzedModelConfig) ---");
      }
    } on Exception catch (e) {
      if (mounted && currentId == _activeOperationId) {
        final errorString = e.toString();
        final bool isOverloaded = errorString.contains('503') ||
                                  errorString.contains('UNAVAILABLE') ||
                                  errorString.contains('demand');

        setState(() {
          _isAnalyzing = false;
          _status = isOverloaded ? l10n.errorAiOverloaded : "${l10n.errorAi}: $e";
          _showAiPrompt = true;
        });
        debugPrint("--- [EXCEPTIONAL_FALLBACK] Rilevato problema API. Sovraccarico: $isOverloaded. Errore: $e ---");
      }
    } catch (e) {
      if (mounted && currentId == _activeOperationId) {
        setState(() {
          _isAnalyzing = false;
          _status = "${l10n.errorAi}: $e";
          _showAiPrompt = true;
        });
      }
    }
  }

  Future<void> _checkIfModelChanged() async {
    if (_imageBytes == null) return;

    final activeProvider = await AppPreferencesService.getActiveProvider();
    final activeModel = await AppPreferencesService.getSelectedModelForProvider(activeProvider);
    final currentConfig = "$activeProvider:$activeModel";

    if (_lastAnalyzedModelConfig != null && currentConfig != _lastAnalyzedModelConfig) {
      setState(() {
        _showAiPrompt = true;
      });
      debugPrint("--- [UI_UPDATE] Cambio modello rilevato ($currentConfig != $_lastAnalyzedModelConfig). Tasto AI riattivato. ---");
    }
  }

void _openHelp() {
    final l10n = L10n.of(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HelpScreen(
          title: l10n.helpTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _appVersion.isEmpty ? l10n.appTitle : '${l10n.appTitle} v$_appVersion',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.helpTitle,
            onPressed: _openHelp,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.settingsTitle,
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ActionHeaderBar(
              isAnalyzing: _isAnalyzing,
              globalSaveEnabled: _globalSaveEnabled,
              onPickFile: _pickFile,
              onTakePhoto: _takePhoto,
              onToggleSave: _toggleSaveEnabled,
            ),
            const SizedBox(height: 24),
            if (_imageBytes != null) ...[
              ImagePreviewWidget(
                imageBytes: _imageBytes!,
                isAnalyzing: _isAnalyzing,
                onRemovePhoto: _resetToHome,
              ),
              const SizedBox(height: 16),
              _buildMainAnalysisFlow(l10n),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMainAnalysisFlow(L10n l10n) {
    if (_isAnalyzing) {
      return LoadingIndicatorCard(
        status: _status,
        onCancel: () => setState(() {
          _isCanceled = true;
          _activeOperationId++;
          _isAnalyzing = false;
          _status = l10n.statusCanceled ?? "Annullato";
        }),
      );
    }


    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2. SUBITO SOTTO: La card del prompt AI / avviso chiave mancante (intatta e invariata)
        if (_showAiPrompt || _analysisResult == null) ...[
          AiPromptCard(
            status: _status,
            hasGeminiKey: _hasGeminiKey,
            onStartAi: () => _callGeminiAnalysis(_imageBytes!),
            onOpenSettings: _openSettings,
          ),
          const SizedBox(height: 16),
        ],
      // 1. PRIMA DI TUTTO: Se la Fase 1 ha prodotto dei risultati, li mostriamo in cima!
        if (_analysisResult != null) ...[
          _buildResultContent(l10n),
          const SizedBox(height: 24),
        ] else if (_status.isNotEmpty) ...[
          // Eventuale messaggio di stato intermedio se non ci sono ancora risultati
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              _status,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: _currentSource == DataSourceType.off ? Colors.green[700] : null,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
        ],


      ],
    );
  }

  Widget _buildResultContent(L10n l10n) {
    if (_analysisResult == null) {
      print('===> [DEBUG UI] _analysisResult è NULL. Rendering SizedBox.shrink()');
      return const SizedBox.shrink();
    }

    final Map<String, dynamic> displayData = Map<String, dynamic>.from(_analysisResult!);
    final String ocrText = (displayData['fullText'] ?? _lastOcrText ?? "").toString();

    print('==================================================');
    print('===> [DEBUG UI] MAPPA COMPLETA CHIAVI _analysisResult: ${displayData.keys.toList()}');
    print('===> [DEBUG UI] valore "dominio": ${displayData['dominio']}');
    print('===> [DEBUG UI] valore "detectedDomain": ${displayData['detectedDomain']}');
    print('===> [DEBUG UI] valore "domain": ${displayData['domain']}');
    print('===> [DEBUG UI] valore "verdetto": ${displayData['verdetto']}');
    print('==================================================');

    final String? finalDomain = displayData['domain'] ?? displayData['dominio'] ?? displayData['detectedDomain'];

    displayData['product_name'] ??= l10n.unknownProduct;
    displayData['ingredienti'] ??= l10n.noIngredientsFound;

    if (displayData['verdetto'] == null || displayData['verdetto'] == finalDomain) {
      switch (finalDomain?.toLowerCase()) {
        case 'electronics':
          displayData['verdetto'] = l10n.scanResultElectronics;
          break;
        case 'home_objects':
          displayData['verdetto'] = l10n.scanResultNonFoodProduct;
          break;
        case 'personal_care':
          displayData['verdetto'] = l10n.scanResultCosmetics;
          break;
        case 'medicine':
          displayData['verdetto'] = l10n.scanResultMedicine;
          break;
        case 'books':
          displayData['verdetto'] = l10n.scanResultBooks;
          break;
        case 'media':
          displayData['verdetto'] = l10n.scanResultMedia;
          break;
        case 'apparel':
          displayData['verdetto'] = l10n.scanResultApparel;
          break;
        case 'others':
          displayData['verdetto'] = l10n.scanResultOthers;
          break;
        default:
          displayData['verdetto'] = l10n.promptScanBackSide;
      }

      debugPrint('DEBUG VERDETTO FASE 1: Dominio: $finalDomain -> Assegnato in displayData: ${displayData['verdetto']}');
    }

    displayData['domain'] = finalDomain;
    displayData['dominio'] = finalDomain;
    displayData['detectedDomain'] = finalDomain;

    return Column(
      children: [
        _buildSourceBadge(l10n),
        const SizedBox(height: 16),
        HealthBadgesWrap(bollini: displayData['bollini']),
        const SizedBox(height: 24),
        ProductDetailView(
          product: ProductModel.fromMap(displayData, rawOcr: ocrText),
          rawOcr: ocrText,
        ),
      ],
    );
  }


  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform
        .pickFiles(type: FileType.image, withData: true);

    if (result != null && result.files.single.bytes != null) {
      Uint8List bytes = result.files.single.bytes!;

      if (Platform.isWindows) {
        print("🏎️ [WINDOWS] Bypass totale resize. Invio byte originali: ${bytes.lengthInBytes}");
        setState(() {
          _activeOperationId++;
          _isCanceled = false;
          _isAnalyzing = true;
        });
        await _handleAcquisition(bytes);
        return;
      }

      final decodedImage = img.decodeImage(bytes);

      if (decodedImage != null) {
        img.Image processedImage = decodedImage;

        if (decodedImage.width > 2560) {
          print("LOG: Resize ottimizzato da ${decodedImage.width}px a 2560px...");
          processedImage = img.copyResize(decodedImage, width: 2560);
        }

        bytes = Uint8List.fromList(img.encodeJpg(processedImage, quality: 90));

        if (bytes.lengthInBytes > 3800000) {
          print("LOG: Immagine pesante, aumento compressione...");
          bytes = Uint8List.fromList(img.encodeJpg(processedImage, quality: 80));
        }

        print("--- [KUBUNTU OPTIMIZED] Peso Finale: ${(bytes.lengthInBytes / 1024 / 1024).toStringAsFixed(2)} MB ---");
      }

      setState(() {
        _activeOperationId++;
        _isCanceled = false;
        _isAnalyzing = true;
      });
      await _handleAcquisition(bytes);
    }
  }

  Future<void> _takePhoto() async {
    print("DEBUG: Entrato in _takePhoto");
    try {
      final XFile? p = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        imageQuality: 90,
      );

      if (p == null) {
        print("DEBUG: ImagePicker ha restituito NULL (utente ha annullato o errore)");
        return;
      }

      final bytes = await p.readAsBytes();
      final double sizeMb = bytes.lengthInBytes / (1024 * 1024);

      print("LOG: [RISCALATURA] File: ${p.name} | Peso: ${sizeMb.toStringAsFixed(2)} MB");

      if (sizeMb > 4.0) {
        print("ATTENZIONE: Il file è ${sizeMb.toStringAsFixed(2)} MB. Azure lo rifiuterà!");
      }
      setState(() {
        _activeOperationId++;
        _isCanceled = false;
        _isAnalyzing = true;
      });
      await _handleAcquisition(bytes);
    } catch (e) {
      print("❌ ERRORE IN _takePhoto: $e");
    }
  }

  String _getRefinedLabel(L10n l10n, String? getter, String friendlyName) {
    if (getter == "sourceAiAnalysis") return l10n.sourceAiAnalysis;
    if (getter == "sourceFreshScan") return l10n.sourceFreshScan;
    return l10n.sourceAi.replaceAll('{modelName}', friendlyName);
  }

Widget _buildSourceBadge(L10n l10n) {
  return FutureBuilder<String>(
    future: ProviderFactory.getActiveModelId(),
    builder: (context, snapshot) {
      final activeModelId = snapshot.data ?? 'gemini:gemini_default';
      final sourceModelId = _lastAnalyzedModelConfig ?? activeModelId;
      final friendlyName = AICostEstimator.getFriendlyModelName(sourceModelId);

      return SourceBadge(
        type: _currentSource,
        label: (_currentSource == DataSourceType.ai)
            ? _getRefinedLabel(l10n, _analysisResult?['source_getter'], friendlyName)
            : (_analysisResult?['source'] == 'off' ? l10n.sourceOff : l10n.sourceLive),
      );
    },
  );
}

  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
