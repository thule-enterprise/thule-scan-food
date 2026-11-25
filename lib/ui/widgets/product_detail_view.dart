import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../l10n.dart';
import 'score_gauge.dart';

class ProductDetailView extends StatelessWidget {
  final ProductModel product;
  final String? rawOcr; // Parametro per i dati grezzi

  const ProductDetailView({
    super.key,
    required this.product,
    this.rawOcr,
  });

  // --- HELPER COLORI NOVA ---
  Color _getNovaColor(int level) {
    switch (level) {
      case 1: return Colors.green;
      case 2: return Colors.yellow.shade800;
      case 3: return Colors.orange;
      case 4: return Colors.red;
      default: return Colors.grey;
    }
  }

  // --- HELPER COLORI ECO-SCORE ---
  Color _getEcoColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A': return Colors.green.shade800;
      case 'B': return Colors.green;
      case 'C': return Colors.yellow.shade800;
      case 'D': return Colors.orange;
      case 'E': return Colors.red;
      default: return Colors.grey;
    }
  }

  // --- HELPER INTERNAZIONALIZZAZIONE DOMINI ESTRANEI ---
  String _getDomainMessage(BuildContext context, String? domain) {
    final l10n = L10n.of(context);
    if (domain == null || domain.isEmpty) {
      return l10n.scanResultUnrecognized;
    }

    switch (domain.toLowerCase()) {
      case 'electronics':
      case 'tech':
        return l10n.scanResultElectronics;
      case 'home_objects':
      case 'home':
      case 'kitchenware':
        return l10n.scanResultNonFoodProduct;
      case 'personal_care':
      case 'cosmetics':
      case 'hygiene':
        return l10n.scanResultCosmetics;
      case 'medicine':
      case 'drug':
        return l10n.scanResultMedicine;
      default:
        return l10n.scanResultUnrecognized;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    // Identifichiamo se il modello espone un dominio catalogato come corpo estraneo non alimentare
    final bool isForeignBody = product.detectedDomain != null && product.isForeignBody;

    // Identifichiamo in modo esplicito se si tratta di un prodotto alimentare confermato
    final bool isFoodDomain = product.detectedDomain?.toLowerCase() == 'food';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.brand.trim().isNotEmpty &&
                      product.brand.toLowerCase() != 'null' &&
                      product.brand.toLowerCase() != 'n/a' &&
                      product.brand.trim().toUpperCase() != 'BRANDLABELOCR')
                    Text(
                      product.brand.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade400,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  Text(
                    product.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.1)
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      // Mostriamo NOVA ed EcoScore SOLO se è confermato il dominio alimentare
                      if (isFoodDomain && product.nova > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getNovaColor(product.nova),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text("NOVA ${product.nova}",
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      if (isFoodDomain && product.ecoScore != '?' && product.ecoScore.toLowerCase() != 'null')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getEcoColor(product.ecoScore),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "ECO-SCORE ${product.ecoScore.toUpperCase()}",
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Il gauge del punteggio nutrizionale viene mostrato esclusivamente per i prodotti alimentari
            if (isFoodDomain) ScoreGauge(score: product.score),
          ],
        ),

        const SizedBox(height: 20),

        // VERDETTO
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.blueGrey.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: Colors.blueGrey.shade200, width: 4)),
          ),
          child: Text(
            (product.verdict.isNotEmpty && product.verdict.toLowerCase() != 'null')
                ? product.verdict
                : _getDomainMessage(context, product.detectedDomain),
            style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic, height: 1.4),
          ),
        ),
        const SizedBox(height: 16),

        // SCADENZA
        if (product.expiry != null && product.expiry!.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.event_available, color: Colors.blue),
            title: Text(l10n.labelExpiry, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            subtitle: Text(product.expiry!, style: const TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.bold)),
            tileColor: Colors.blue.withOpacity(0.05),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            dense: true,
          ),

        // INGREDIENTI (Mostrato solo se alimentare o se sono stati effettivamente estratti ingredienti)
        if (isFoodDomain || product.ingredients.isNotEmpty)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l10n.labelIngredients, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(product.ingredients.isEmpty ? l10n.noIngredientsFound : product.ingredients,
                    style: TextStyle(color: Colors.grey.shade800, height: 1.5)),
                ),
              ],
            ),
          ),

        // CASSETTO OCR GREZZO
        if (rawOcr != null && rawOcr!.isNotEmpty)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              leading: const Icon(Icons.code, size: 20, color: Colors.blueGrey),
              title: Text(
                l10n.labelRawOcrData,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.blueGrey.shade700
                )
              ),
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 8, bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    rawOcr!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.blueGrey,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
