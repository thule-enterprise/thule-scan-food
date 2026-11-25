import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpScreen extends StatelessWidget {
  final String title;

  const HelpScreen({
    super.key,
    this.title = 'Guida e Supporto',
  });

  /// Carica il file Markdown localizzato in base al Locale del contesto.
  /// Se il file specifico (es. help_en.md) non esiste, fa il fallback su help_it.md.
  Future<String> _loadHelpMarkdown(BuildContext context) async {
    final locale = Localizations.localeOf(context).languageCode;
    final primaryPath = 'assets/help/help_$locale.md';
    const fallbackPath = 'assets/help/help_it.md';

    try {
      return await rootBundle.loadString(primaryPath);
    } catch (_) {
      try {
        return await rootBundle.loadString(fallbackPath);
      } catch (e) {
        throw Exception('Impossibile caricare i file di guida dagli asset: $e');
      }
    }
  }

  /// Gestisce il tap sui link esterni contenuti nel file Markdown
  Future<void> _handleLinkTap(String text, String? href, String title) async {
    if (href == null || href.isEmpty) return;

    final Uri uri = Uri.parse(href);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        elevation: 1,
      ),
      body: FutureBuilder<String>(
        future: _loadHelpMarkdown(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Errore nel caricamento della guida.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          final markdownData = snapshot.data ?? '';

          return Markdown(
            data: markdownData,
            selectable: true,
            onTapLink: _handleLinkTap,
            styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
              p: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
              h1: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              h2: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
              blockquoteDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                    color: Theme.of(context).primaryColor,
                    width: 4,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
