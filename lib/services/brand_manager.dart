class BrandManager {
  static final BrandManager _instance = BrandManager._internal();
  factory BrandManager() => _instance;
  BrandManager._internal();

  // Mappa centralizzata della struttura V2.0 iniettata dal ConfigService
  Map<String, dynamic> _brandsMaster = {};

  // Lista lineare d'appoggio per preservare il vecchio getter statico richiesto dalla Refinery
  static List<dynamic> _legacyBrandsList = [];

  /// Riceve i dati già pronti dal ConfigService al boot, azzerando i doppi caricamenti
void injectBrands(Map<String, dynamic> rawBrandsMaster) {
    _brandsMaster = rawBrandsMaster;
    final List<dynamic> temporaryList = [];

    _brandsMaster.forEach((category, brandsList) {
      // MODIFICA: Ora sappiamo che è una List di brand!
      if (brandsList is List) {
        for (var brandItem in brandsList) {
          if (brandItem is Map) {
            // Preserviamo la struttura attesa dalla vecchia LabelRefinery dell'app
            temporaryList.add({
              'name': brandItem['name'],
              'aliases': brandItem['aliases'] ?? [],
              'base_food_boost': brandItem['base_food_boost'],
              'food_penalty': brandItem['food_penalty'],
              'category_domain': category,
            });
          }
        }
      }
    });

    _legacyBrandsList = temporaryList;

    print("--- [BRAND MANAGER V2.0] Iniezione completata. Categorie mappate: ${_brandsMaster.keys.join(', ')} ---");
    print("--- [BRAND MANAGER V2.0] Rigenerati ${_legacyBrandsList.length} brand per la retrocompatibilità statica ---");
  }

  // ====================================================================
  // PRESERVAZIONE LOGICHE ESISTENTI (RETROCOMPATIBILITÀ RIGIDA)
  // ====================================================================

  /// Ripristinato il Getter statico puro richiesto da label_refinery.dart alla riga 69
  static List<dynamic> get brands => _legacyBrandsList;

  /// Ripristinato il metodo statico puro richiesto da label_refinery.dart alla riga 83
  static Map<String, dynamic>? findBrandData(String name) {
    final String searchName = name.toLowerCase().trim();

    for (var brand in _legacyBrandsList) {
      if (brand['name'].toString().toLowerCase() == searchName) {
        return Map<String, dynamic>.from(brand);
      }

      List aliases = brand['aliases'] ?? [];
      if (aliases.any((a) => a.toString().toLowerCase() == searchName)) {
        return Map<String, dynamic>.from(brand);
      }
    }
    return null;
  }
}
