import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../core/constants.dart';

class ShieldResult {
  final bool isPassed;
  final double luminance;
  final String message;

  ShieldResult({
    required this.isPassed,
    required this.luminance,
    required this.message,
  });
}

class L1Shield {
  /// Analizza i bytes dell'immagine e restituisce un verdetto di qualità
  static ShieldResult analyzeImage(Uint8List bytes) {
    // Decodifica l'immagine dai bytes
    final image = img.decodeImage(bytes);

    if (image == null) {
      return ShieldResult(
        isPassed: false,
        luminance: 0,
        message: "Errore: Formato immagine non supportato."
      );
    }

    // Calcolo della luminanza media
    double totalLuminance = 0;

    // Iteriamo sui pixel (per efficienza su immagini grandi si potrebbe campionare)
    for (var pixel in image) {
      // Formula standard per la luminanza percepita (pesata per l'occhio umano)
      // R*0.299 + G*0.587 + B*0.114
      totalLuminance += (pixel.r * 0.299 + pixel.g * 0.587 + pixel.b * 0.114);
    }

    double avgLuminance = totalLuminance / (image.width * image.height);

    // Verifichiamo se supera la soglia definita nelle nostre costanti
    bool passed = avgLuminance >= AppConstants.minLuminance;

    return ShieldResult(
      isPassed: passed,
      luminance: avgLuminance,
      message: passed
          ? "Qualità sufficiente (${avgLuminance.toStringAsFixed(1)})"
          : "Immagine troppo buia (${avgLuminance.toStringAsFixed(1)}). Accendi la luce o usa il flash.",
    );
  }
}
