// lib/core/constants.dart

class AppConstants {
  // --- CONFIGURAZIONE L1 (LO SCUDO) ---
  static const double minLuminance = 45.0;     // Evita foto troppo scure
  static const double blurThreshold = 10.0;    // Evita foto mosse (Varianza Laplaciana)

  // --- SOGLIE NUTRIZIONALI (BOLLINI) ---
  // Soglie standard per 100g di prodotto (personalizzabili)
  static const double highSugarLimit = 22.5;   // g
  static const double highSaltLimit = 1.5;     // g
  static const double highFatLimit = 17.5;     // g
  static const double highSaturatedFatLimit = 5.0; // g

  // --- HOME ASSISTANT ---
  static const String haWebhookEndpoint = ""; // Lo riempiremo in seguito

  // --- TIMEOUT & RETE ---
  static const int apiTimeoutSeconds = 30;
}
