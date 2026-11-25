import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:shared_core/models/scan_result.dart';

class OffService {
  Future<ScanResult<Map<String, dynamic>>> getProduct(String barcode) async {
    final cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) {
      return ScanResult(
          status: ScanStatus.failure, errorMessage: "error_empty_barcode");
    }

    try {
      final ProductQueryConfiguration config = ProductQueryConfiguration(
        cleanBarcode,
        version: ProductQueryVersion.v3,
        fields: [
          ProductField.NAME,
          ProductField.BRANDS,
          ProductField.INGREDIENTS_TEXT,
          ProductField.ALLERGENS,
          ProductField.NOVA_GROUP,
          ProductField.NUTRIMENTS,
        ],
        language: OpenFoodFactsLanguage.ITALIAN,
        country: OpenFoodFactsCountry.ITALY,
      );

      final ProductResultV3 result = await OpenFoodAPIClient.getProductV3(config);

      // Se il database restituisce un prodotto (anche parziale), lo prendiamo
      if (result.product != null) {
        final p = result.product!;

        // --- ESTRAZIONE DATI NUTRIZIONALI (Le variabili che mancavano) ---
        final double sugars = p.nutriments?.getValue(Nutrient.sugars, PerSize.oneHundredGrams) ?? 0.0;
        final double salt = p.nutriments?.getValue(Nutrient.salt, PerSize.oneHundredGrams) ?? 0.0;
        final double fat = p.nutriments?.getValue(Nutrient.fat, PerSize.oneHundredGrams) ?? 0.0;
        final int nova = p.novaGroup ?? 4;

        return ScanResult(
          status: ScanStatus.success, // Lo trattiamo come successo se il prodotto esiste
          barcode: cleanBarcode,
          data: {
            'prodotto': p.productName ?? 'Unknown',
            'marca': p.brands ?? '',
            'ingredienti': p.ingredientsText ?? '',
            'allergeni': p.allergens?.names.join(', ') ?? '',
            'nova': nova,
            'bollini': {
              'zuccheri_alti': sugars > 15,
              'sale_alto': salt > 1.3,
              'grassi_alti': fat > 20,
              'ultra_processato': nova == 4,
            },
            'fonte': 'OFF_OFFICIAL',
          },
        );
      }

      // Se il prodotto non è in archivio
      return ScanResult(
        status: ScanStatus.failure,
        barcode: cleanBarcode,
        errorMessage: "error_product_not_found",
      );
} catch (e) {
      String errorMessage = e.toString();

      // INTERCETTIAMO IL 429 PRIMA CHE DIVENTI LETAME
      if (errorMessage.contains("429") || errorMessage.contains("html found")) {
        errorMessage = "Il database è momentaneamente sovraccarico. Riprova tra un minuto.";
      } else if (errorMessage.contains("SocketException")) {
        errorMessage = "Nessuna connessione internet.";
      }

      print("⚠️ OffService SDK Error: $e");

      return ScanResult(
        status: ScanStatus.failure,
        barcode: cleanBarcode,
        errorMessage: errorMessage, // Passiamo il messaggio pulito
      );
    }
  }
}
