// Esempio logico del tasto di caricamento
Future<void> _pickFile() async {
  FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);

  if (result != null) {
    File file = File(result.files.single.path!);

    // Passiamo il file allo SCUDO
    final check = L1Shield.analyze(file);

    if (check.isPassed) {
      // Procediamo al DOGANIERE (L2)
      print("Immagine valida: ${check.message}");
    } else {
      // Feedback immediato: perché la vecchia foto non va bene?
      print("Errore Qualità: ${check.message}");
    }
  }
}
