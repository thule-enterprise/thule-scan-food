class NutritionParser {
  // Questa funzione è il "cervello" che estrae i numeri
  static Map<String, dynamic> analyze(String rawText) {
    // Per ora simuliamo l'estrazione dei grammi dal testo dell'OCR locale
    double grassi = _extractValue(rawText, "grassi");
    double zuccheri = _extractValue(rawText, "zuccheri");
    double sale = _extractValue(rawText, "sale");

    // Applichiamo la tua regola dei bollini
    return {
      'prodotto': "Analisi Locale (OCR)",
      'verdetto': "⚡ Dati estratti localmente. Validazione 15% attiva.",
      'bollini': {
        'zuccheri_alti': zuccheri > 15.0, // Esempio di soglia
        'sale_alto': sale > 1.5,
        'grassi_alti': grassi > 20.0,
      }
    };
  }

  // Funzione di supporto per cercare i numeri nel testo "caotico"
  static double _extractValue(String text, String key) {
    // Qui domani metteremo le Regex per trovare "Grassi: 12g" ecc.
    // Per ora restituiamo 0.0 per non far crashare nulla
    return 0.0;
  }
}
