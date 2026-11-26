import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'ui/screens/home_screen.dart';
import 'data/database/database_helper.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'services/brand_manager.dart';
import 'package:shared_core/services/config_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String systemLanguage = 'it';

// --- 1. BOOT CUMULATIVO MULTILINGUA (FASE 1) ---
  final Map<String, Map<String, int>> cumulativeDomainLogic = {};

  final Map<String, Map<String, dynamic>> globalConditionalLogic = {};
  final Map<String, Map<String, dynamic>> globalContextRules = {};

  // Mappa cumulativa per il Sanitizer (replacements e patterns)
  final Map<String, dynamic> cumulativeSanitizer = {
    'replacements': <String, String>{},
    'patterns': <Map<String, dynamic>>[],
  };

  try {
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final List<String> assetPaths = manifest.listAssets();
    const String targetPath = 'assets/data/';

    for (final String path in assetPaths) {
      if ((path.startsWith(targetPath) || path.startsWith('packages/shared_core/assets/data/'))
          && path.endsWith('.json')) {

        final String fileName = path.split('/').last.replaceAll('.json', '');

        if (fileName == 'brands_master') continue;

        final String jsonString = await rootBundle.loadString(path);
        print('[DEBUG_BOOT_SPY] Sto provando a leggere il file: $path');
        final Map<String, dynamic> localData = jsonDecode(jsonString);

        // 🌟 0. ESTRAZIONE DEL SANITIZER (se presente in qualunque JSON)
        if (localData.containsKey('global_sanitizer') && localData['global_sanitizer'] is Map) {
          final Map<String, dynamic> sanitizerData = localData['global_sanitizer'];

          if (sanitizerData['replacements'] is Map) {
            (sanitizerData['replacements'] as Map).forEach((k, v) {
              (cumulativeSanitizer['replacements'] as Map<String, String>)[k.toString()] = v.toString();
            });
          }

          if (sanitizerData['patterns'] is List) {
            for (var p in sanitizerData['patterns']) {
              if (p is Map) {
                (cumulativeSanitizer['patterns'] as List<Map<String, dynamic>>).add({
                  'find': p['find'].toString(),
                  'replace': p['replace'].toString(),
                  'caseSensitive': p['caseSensitive'] ?? true,
                });
              }
            }
          }
          print('[MULTILINGUAL_BOOT] Estratte regole sanitizer da $fileName');
        }

        // Estrazione dinamica basata sulle chiavi REALI del JSON
        if (localData.containsKey('domain_logic') && localData['domain_logic'] is Map) {
          final Map<String, dynamic> domainLogicMap = localData['domain_logic'];

          domainLogicMap.forEach((realDomainKey, domainValue) {
            if (domainValue is Map) {
              // 1. Estrazione TRIGGER STANDARD
              if (domainValue['triggers'] != null) {
                final Map<dynamic, dynamic> triggers = domainValue['triggers'];
                cumulativeDomainLogic.putIfAbsent(realDomainKey, () => {});

                triggers.forEach((key, value) {
                  if (value is int) {
                    final String stringKey = key.toString();
                    if (cumulativeDomainLogic[realDomainKey]!.containsKey(stringKey)) {
                      if (value > cumulativeDomainLogic[realDomainKey]![stringKey]!) {
                        cumulativeDomainLogic[realDomainKey]![stringKey] = value;
                      }
                    } else {
                      cumulativeDomainLogic[realDomainKey]![stringKey] = value;
                    }
                  }
                });
              }

              // 2. Estrazione CONDITIONAL TRIGGERS
              if (domainValue.containsKey('conditional_triggers') && domainValue['conditional_triggers'] is Map) {
                final Map<dynamic, dynamic> condTriggers = domainValue['conditional_triggers'];

                globalConditionalLogic.putIfAbsent(realDomainKey, () => {});

                condTriggers.forEach((key, value) {
                  globalConditionalLogic[realDomainKey]![key.toString()] = value;
                });

                print('[MULTILINGUAL_BOOT] Estratti ${condTriggers.length} condizionali per $realDomainKey');
              }

              // 3. Estrazione CONTEXT RULES
              if (domainValue.containsKey('context_rules') && domainValue['context_rules'] is Map) {
                final Map<dynamic, dynamic> contextRulesMap = domainValue['context_rules'];

                globalContextRules.putIfAbsent(realDomainKey, () => {});

                contextRulesMap.forEach((key, value) {
                  globalContextRules[realDomainKey]![key.toString()] = value;
                });

                print('[MULTILINGUAL_BOOT] Estratte ${contextRulesMap.length} context rules per $realDomainKey');
              }
            }
          });

          int totalTriggersInFile = 0;
          domainLogicMap.forEach((_, v) {
            if (v is Map && v['triggers'] is Map) {
              totalTriggersInFile += (v['triggers'] as Map).length;
            }
          });

          print('[MULTILINGUAL_BOOT] Caricato asset: $fileName [Domini estratti: ${domainLogicMap.keys.join(', ')}, Trigger totali: $totalTriggersInFile]');

        } else if (localData.containsKey('triggers') && localData['triggers'] is Map) {
          // Fallback protetto solo per file con chiave 'triggers' esplicita
          final int lastUnderscore = fileName.lastIndexOf('_');
          final String domain = lastUnderscore != -1 ? fileName.substring(0, lastUnderscore) : fileName;

          final Map<String, dynamic> extractedTriggers = localData['triggers'];

          cumulativeDomainLogic.putIfAbsent(domain, () => {});
          extractedTriggers.forEach((key, value) {
            if (value is int) {
              if (cumulativeDomainLogic[domain]!.containsKey(key)) {
                if (value > cumulativeDomainLogic[domain]![key]!) {
                  cumulativeDomainLogic[domain]![key] = value;
                }
              } else {
                cumulativeDomainLogic[domain]![key] = value;
              }
            }
          });
          print('[MULTILINGUAL_BOOT] Caricato asset standard: $fileName [Dominio: $domain, Trigger trovati: ${extractedTriggers.length}]');
        }
      }
    }
  } catch (e) {
    print('[MULTILINGUAL_BOOT] CRITICAL_ERROR durante la scansione del manifest: $e');
  }

  // Inject delle mappe accumulate nel ConfigService
  ConfigService().injectDomainLogic(cumulativeDomainLogic);
  ConfigService().injectConditionalLogic(globalConditionalLogic);
  ConfigService().injectContextRules(globalContextRules);
  ConfigService().injectSanitizer(cumulativeSanitizer);

  // --- 2. PRESERVAZIONE LOGICA BRAND & CONFIGURAZIONE ---
  final List<String> coreAssets = [
    'assets/data/brands_master.json',
  ];

  await ConfigService().initialize(
    appAssets: coreAssets,
  );

  BrandManager().injectBrands(ConfigService().brandsMaster);

  // --- GESTIONE DATABASE DESKTOP ---
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    debugPrint("--- [DATABASE] Motore FFI caricato per Desktop ---");
  }

  await Future.wait([
    _initDatabase(),
  ]);

OpenFoodAPIConfiguration.userAgent = UserAgent(
  name: 'Thule Scan: Food',
  version: '0.1.0',
  system: Platform.isWindows
      ? 'Windows'
      : Platform.isAndroid
          ? 'Android'
          : 'Linux',
  comment: 'Open-source food label analyzer (GNU GPLv3) - https://github.com/thule-enterprise/thule-scan-food',
);

  OpenFoodAPIConfiguration.globalCountry = OpenFoodFactsCountry.ITALY;
  OpenFoodAPIConfiguration.globalLanguages = [OpenFoodFactsLanguage.ITALIAN];

  runApp(const FoodAssistantApp());
}

Future<void> _initDatabase() async {
  try {
    await DatabaseHelper().database;
    debugPrint("--- [DATABASE] Pronto e inizializzato ---");
  } catch (e) {
    debugPrint("--- [DATABASE] Errore in avvio: $e ---");
  }
}

class FoodAssistantApp extends StatelessWidget {
  const FoodAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thule Scan: Food',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      supportedLocales: const [
        Locale('it', 'IT'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(),
    );
  }
}
