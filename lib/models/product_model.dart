import 'package:flutter/material.dart';

class ProductModel {
  final String name;
  final String brand;
  final String ingredients;
  final String verdict;
  final int score;
  final int nova;
  final String ecoScore;
  final Map<String, bool?> alerts;
  final String? expiry;
  final String allergens; // Aggiungiamo questo per non perderlo!
  final String? rawOcr;
  final String? detectedDomain; // 🌟 Aggiunto per correggere l'errore della View

  ProductModel({
    required this.name,
    required this.brand,
    required this.ingredients,
    required this.verdict,
    required this.score,
    required this.nova,
    required this.ecoScore,
    required this.alerts,
    this.expiry,
    this.allergens = '', // Default vuoto
    this.rawOcr,
    this.detectedDomain, // 🌟 Campo opzionale per lo sbroglio dei corpi estranei
  });

  // 🌟 Getter per identificare istantaneamente se l'oggetto è un corpo estraneo
  bool get isForeignBody {
    if (detectedDomain == null) return false;
    final domain = detectedDomain!.toLowerCase();
    return domain == 'home_objects' ||
           domain == 'home' ||
           domain == 'kitchenware' ||
           domain == 'personal_care' ||
           domain == 'cosmetics' ||
           domain == 'hygiene' ||
           domain == 'medicine' ||
           domain == 'drug' ||
           domain == 'electronics' ||
           domain == 'tech';
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? rawOcr}) {
    // Funzione interna per forzare l'int in modo sicuro
    int _toInt(dynamic value, int defaultValue) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      return int.tryParse(value.toString()) ?? defaultValue;
    }

    String? extractedExpiry = map['scadenza'];
    if (extractedExpiry == null && rawOcr != null) {
      // 1. REGEX CONTESTUALE "A LUNGO RAGGIO"
      final contextRegex = RegExp(
        r'(?:entro|scadenza|scad|cons\.)[\s\S]{0,20}(\d{2}[/\.-]\d{2}[/\.-]?\d{2,5})',
        caseSensitive: false
      );

      final match = contextRegex.firstMatch(rawOcr);
      String? rawDateCandidate;

      if (match != null) {
        rawDateCandidate = match.group(1);
      } else {
        // 2. FALLBACK GLOBALE (Il "Cacciatore di Date Orfane")
        final globalDateRegex = RegExp(r'\b(\d{2})[\./-](\d{2})[\./-](\d{2,4})\b');
        Iterable<Match> allDates = globalDateRegex.allMatches(rawOcr);
        if (allDates.isNotEmpty) {
          rawDateCandidate = allDates.last.group(0);
        }
      }

      // 3. MOTORE DI RIPARAZIONE (Unificato)
      if (rawDateCandidate != null) {
        final cleanDate = rawDateCandidate.replaceAll(' ', '');
        final parts = RegExp(r'(\d{2})[/\.-](\d{2})[/\.-]?(\d{2,5})').firstMatch(cleanDate);

        if (parts != null) {
          int? day = int.tryParse(parts.group(1)!);
          int? month = int.tryParse(parts.group(2)!);
          String yPart = parts.group(3)!;
          String yStr = yPart.length >= 2 ? yPart.substring(yPart.length - 2) : yPart;
          int? year = int.tryParse("20$yStr");

          if (day != null && month != null && year != null) {
            // 🌟 BARRIERA DIFENSIVA: Validazione rigorosa del Calendario Gregoriano
            bool isValidDate = true;

            if (month < 1 || month > 12) isValidDate = false;
            if (day < 1 || day > 31) isValidDate = false;

            if (isValidDate) {
              final List<int> daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
              // Controllo anno bisestile
              if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
                daysInMonth[1] = 29;
              }

              if (day > daysInMonth[month - 1]) {
                isValidDate = false;
              }
            }

            // Filtro aggiuntivo sulla plausibilità della finestra temporale commerciale
            if (year < 2020 || year > 2045) isValidDate = false;

            // Assegniamo solo se la data è matematicamente reale, altrimenti ignoriamo il falso positivo
            if (isValidDate) {
              String dStr = day.toString().padLeft(2, '0');
              String mStr = month.toString().padLeft(2, '0');
              extractedExpiry = "$dStr/$mStr/$year";
            } else {
              print("⚠️ [PRODUCT_MODEL REJECTED]: Scartata stringa spuria non conforme al calendario gregoriano: $rawDateCandidate");
            }
          }
        }
      }
    }

    // Estraiamo il dominio fornito dal JSON della risposta (sia Gemini o classificazione locale)
    final String? domainCandidate = map['dominio'] ?? map['detectedDomain'];

    return ProductModel(
      name: map['prodotto'] ?? 'N/A',
      brand: map['marca'] ?? 'N/A',
      ingredients: map['ingredienti'] ?? '',
      verdict: map['verdetto'] ?? '',
      score: _toInt(map['punteggio'], 0),
      nova: _toInt(map['nova'], 0),
      ecoScore: (map['eco_score'] == null || map['eco_score'].toString().toLowerCase() == 'null')
          ? '?'
          : map['eco_score'].toString(),
      alerts: Map<String, bool?>.from(map['bollini'] ?? {}),
      expiry: extractedExpiry,
      allergens: map['allergeni'] ?? '',
      rawOcr: rawOcr ?? map['raw_ocr'],
      detectedDomain: domainCandidate, // 🌟 Mappatura del campo strutturato
    );
  }
}
