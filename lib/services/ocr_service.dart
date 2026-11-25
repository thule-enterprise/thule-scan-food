import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  // Modificato: restituisce una List<String> invece di una String singola
  Future<List<String>> extractLines(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

    // Trasformiamo i blocchi di testo in una lista di righe pulite
    return recognizedText.blocks
        .expand((block) => block.lines)
        .map((line) => line.text)
        .toList();
  }

  void dispose() {
    _textRecognizer.close();
  }
}
