import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import 'package:flashcards_inteligentes/screens/review_generated_cards_screen.dart';
import 'package:flashcards_inteligentes/services/ai_service.dart';
import 'package:flashcards_inteligentes/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:typed_data';

class ImportPdfScreen extends StatefulWidget {
  const ImportPdfScreen({super.key});

  @override
  State<ImportPdfScreen> createState() => _ImportPdfScreenState();
}

class _ImportPdfScreenState extends State<ImportPdfScreen> {
  bool _isProcessingPdf = false;
  bool _isGeneratingCards = false;
  String? _extractedText;
  String? _fileName;

  Future<void> _pickAndProcessPdf() async {
    setState(() {
      _isProcessingPdf = true;
      _extractedText = null;
      _fileName = null;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null) {
        final platformFile = result.files.single;
        _fileName = platformFile.name;
        final fileBytes = platformFile.bytes;

        if (fileBytes != null) {
          final PdfDocument document = PdfDocument(inputBytes: fileBytes);
          String text = PdfTextExtractor(document).extractText();
          document.dispose();

          setState(() {
            _extractedText = text;
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao processar o PDF: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessingPdf = false);
      }
    }
  }

  Future<void> _generateFlashcards() async {
    if (_extractedText == null) return;
    setState(() => _isGeneratingCards = true);
    final aiService = AIService();
    final response =
        await aiService.generateFlashcardsFromText(_extractedText!);

    if (mounted) setState(() => _isGeneratingCards = false);

    if (!response.hasError && response.flashcards!.isNotEmpty && mounted) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (ctx) =>
            ReviewGeneratedCardsScreen(generatedPairs: response.flashcards!),
      ));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(response.errorMessage ?? 'Ocorreu um erro desconhecido.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = _isProcessingPdf || _isGeneratingCards;

    return Scaffold(
      appBar: AppBar(title: const Text('Gerar Cards de PDF')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_extractedText == null && !isLoading)
              const Expanded(
                child: EmptyStateWidget(
                  icon: Icons.upload_file_outlined,
                  title: 'Importar de PDF',
                  message:
                      'Selecione um arquivo PDF para que a inteligência artificial gere flashcards automaticamente a partir do conteúdo.',
                ),
              ),
            if (isLoading)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(_isProcessingPdf
                          ? 'Processando PDF...'
                          : 'Gerando flashcards com IA...'),
                    ],
                  ),
                ),
              ),
            if (_extractedText != null && !isLoading)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Texto extraído de "$_fileName":',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.cardColor.withOpacity(0.5),
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Scrollbar(
                          child: SingleChildScrollView(
                            child: Text(_extractedText!),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            if (!isLoading && _extractedText == null)
              ElevatedButton.icon(
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('Escolher Arquivo'),
                onPressed: _pickAndProcessPdf,
              ),
            if (!isLoading && _extractedText != null)
              ElevatedButton.icon(
                icon: const Icon(Icons.smart_toy_outlined),
                label: const Text('Gerar Flashcards com IA'),
                onPressed: _generateFlashcards,
              ),
          ],
        ),
      ),
    );
  }
}
