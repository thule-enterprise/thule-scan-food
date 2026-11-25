import 'dart:convert';

class ScanItem {
  final int? id;
  final String? ean;
  final String title;
  final String? brand;
  final DateTime scannedAt;
  final Map<String, dynamic> jsonData; // Qui finiranno i bollini e i nutrienti
  final bool isSyncedHa;

  ScanItem({
    this.id,
    this.ean,
    required this.title,
    this.brand,
    required this.scannedAt,
    required this.jsonData,
    this.isSyncedHa = false,
  });

  // Per trasformare i dati per SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ean': ean,
      'title': title,
      'brand': brand,
      'scanned_at': scannedAt.toIso8601String(),
      'json_data': jsonEncode(jsonData), // Trasformiamo la mappa in stringa
      'is_synced_ha': isSyncedHa ? 1 : 0,
    };
  }
}
