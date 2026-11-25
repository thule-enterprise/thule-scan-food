import 'brand_manager.dart';
import 'package:string_similarity/string_similarity.dart';
import 'package:shared_core/services/config_service.dart';

class LabelRefinery {
  /// Controlla se il prodotto è alcolico attingendo dinamicamente dalle context_rules
/// Controlla se il prodotto è alcolico attingendo dalle context_rules di ConfigService
static bool _isAlcoholic(List<String> ocrLines) {
    print('🔍 [DEBUG ALCOL]: _isAlcoholic chiamato. Righe OCR ricevute: ${ocrLines.length}');

    if (ocrLines.isEmpty) {
      print('⚠️ [DEBUG ALCOL]: Abortito -> ocrLines è VUOTO.');
      return false;
    }

    final String rawText = ocrLines.join(" ");
    final Map<String, dynamic> config = ConfigService().contextRules;

    // Risoluzione flessibile dell'albero JSON (gestisce radice o sotto-chiave context_rules)
    final Map<String, dynamic> rulesMap = config.containsKey('context_rules')
        ? config['context_rules'] as Map<String, dynamic>
        : config;

    final Map<String, dynamic>? foodRules = rulesMap['food'] as Map<String, dynamic>?;
    final Map<String, dynamic>? alcoholicRule =
        (foodRules != null ? foodRules['bevanda_alcolica'] : rulesMap['bevanda_alcolica'])
        as Map<String, dynamic>?;

    if (alcoholicRule == null) {
      print('⚠️ [DEBUG ALCOL]: Abortito -> Regola "bevanda_alcolica" non trovata nella configurazione.');
      return false;
    }

    return _matchesContextRule(rawText, alcoholicRule);
  }

/// Valutatore generico per qualsiasi regola di contesto (primary, ancillaries_or, ignore_if)
  static bool _matchesContextRule(String rawText, Map<String, dynamic> rule) {
    String cleanText = rawText.toLowerCase();

    final List<dynamic> primaryList = rule['primary'] ?? [];
    final List<String> primaries = primaryList
        .map((e) => e.toString().trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<dynamic> ignoreIf = rule['ignore_if'] ?? [];

    // 1. SEPARAZIONE ECCEZIONI: Dirette vs Prefissi Contestuali
    final List<String> directExceptions = [];
    final List<String> contextualPrefixes = [];

    for (final item in ignoreIf) {
      final String term = item.toString().trim().toLowerCase();
      if (term.isEmpty) continue;

      // Se il termine di eccezione contiene già una parola primaria (es. "aceto di vino" contiene "vino"), è diretta
      final bool containsPrimary = primaries.any((p) => term.contains(p));
      if (containsPrimary) {
        directExceptions.add(term);
      } else {
        contextualPrefixes.add(term);
      }
    }

    // 2a. PULIZIA ECCEZIONI DIRETTE (es. "lievito di birra", "aceto di vino")
    for (final term in directExceptions) {
      cleanText = cleanText.replaceAll(term, " ");
    }

    // 2b. PULIZIA PREFISSI CONTESTUALI (es. "servite con del prosecco", "sfumare con vino")
    if (contextualPrefixes.isNotEmpty && primaries.isNotEmpty) {
      final String prefixGroup = contextualPrefixes.map(RegExp.escape).join('|');
      final String primaryGroup = primaries.map((p) {
        return p.length <= 4 ? r'\b' + RegExp.escape(p) + r'\b' : RegExp.escape(p);
      }).join('|');

      // Intercetta: [prefisso] + [articolo/preposizione opzionale] + [parola primaria]
      final RegExp contextualPattern = RegExp(
        r'\b(?:' + prefixGroup + r')\s+(?:da|del|dello|della|degli|delle|di|un|una|un|con|il|la|i|gli|le)?\s*(?:' + primaryGroup + r')\b',
        caseSensitive: false,
      );

      cleanText = cleanText.replaceAll(contextualPattern, " ");
    }

// 3. PRIMARI: Verifica la presenza delle parole chiave primarie rimaste
    bool primaryMatched = false;
    String matchedPrimaryTerm = "";
    for (final term in primaries) {
      final RegExp pattern = term.length <= 4
          ? RegExp(r'\b' + RegExp.escape(term) + r'\b')
          : RegExp(RegExp.escape(term));

      if (pattern.hasMatch(cleanText)) {
        primaryMatched = true;
        matchedPrimaryTerm = term;
        break;
      }
    }

    // 4. AUSILIARI: Verifica la presenza degli indicatori di gradazione (% vol, vol%, ecc.)
    final List<dynamic> ancillariesList = rule['ancillaries_or'] ?? [];
    bool ancillaryMatched = false;
    String matchedAncillaryTerm = "";

    for (final item in ancillariesList) {
      final String term = item.toString().trim().toLowerCase();
      if (term.isNotEmpty && cleanText.contains(term)) {
        ancillaryMatched = true;
        matchedAncillaryTerm = term;
        break;
      }
    }

    // Se la regola richiede ausiliari (es. % vol, gradazione), serve l'AND col primario.
    // Se non sono definiti ausiliari nella regola, basta il primario.
    if (ancillariesList.isNotEmpty) {
      return primaryMatched && ancillaryMatched;
    }

    return primaryMatched;


  // 5. VERDETTO FINALE E LOG DI DEBUG
    bool isMatch = false;
    if (ancillariesList.isNotEmpty) {
      isMatch = primaryMatched && ancillaryMatched;
    } else {
      isMatch = primaryMatched;
    }

    if (isMatch) {
      print('🍷 [DEBUG ALCOL]: Rilevata BEVANDA ALCOLICA! Primario: "$matchedPrimaryTerm" | Ausiliario: "$matchedAncillaryTerm"');
    } else if (primaryMatched) {
      print('💡 [DEBUG ALCOL]: Falso positivo evitato per "$matchedPrimaryTerm" (Manca indicatore gradazione % vol)');
    }

    return isMatch;

  }

static Map<String, dynamic> refine({
    String? barcode,
    required List<String> ocrLines,
    Map<String, dynamic>? aiJson,
  }) {
    if (aiJson == null) return {};

    Map<String, dynamic> refined = Map<String, dynamic>.from(aiJson);

    // 1. Brand Refining
    final String rawText = ocrLines.isNotEmpty ? ocrLines.join(" ") : "";
    refined['marca'] = _detectBrand(rawText, refined['marca']);

    // 2. Logica Alcolici dinamica (separata per garantire l'esecuzione di _isAlcoholic e dei relativi log)
    final bool isAlc = _isAlcoholic(ocrLines);

    if (isAlc && refined['punteggio'] != null) {
      int currentScore = int.tryParse(refined['punteggio'].toString()) ?? 10;
      if (currentScore > 4) {
        refined['punteggio'] = 4;
        refined['verdetto'] = (refined['verdetto'] ?? "") + " {{alcohol_note}}";
      }
    }

    return refined;
  }

  static String _detectBrand(String fullText, String? currentBrand) {
    if (currentBrand == null || currentBrand.trim().isEmpty) {
      return "brandLabelOcr";
    }

    final List<String> matchPool = [];
    for (var b in BrandManager.brands) {
      if (b['name'] != null) matchPool.add(b['name'].toString());
      if (b['aliases'] != null) {
        matchPool.addAll(List<String>.from(b['aliases'].map((a) => a.toString())));
      }
    }

    if (matchPool.isEmpty) return currentBrand;

    final bestMatch = StringSimilarity.findBestMatch(currentBrand, matchPool);

    if (bestMatch.bestMatch.rating! > 0.7) {
      final String matchedText = bestMatch.bestMatch.target!;
      final found = BrandManager.findBrandData(matchedText);
      return found?['name']?.toString() ?? matchedText;
    }

    return currentBrand;
  }
}
