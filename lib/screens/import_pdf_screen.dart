import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flashcards_inteligentes/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';
// --- IMPORT ATUALIZADO ---
import 'package:syncfusion_flutter_pdf/pdf.dart';

class ImportPdfScreen extends StatefulWidget {
  const ImportPdfScreen({super.key});

  @override
  State<ImportPdfScreen> createState() => _ImportPdfScreenState();
}

class _ImportPdfScreenState extends State<ImportPdfScreen> {
  bool _isLoading = false;
  String? _extractedText;
  String? _fileName;

  Future<void> _pickAndProcessPdf() async {
    setState(() {
      _isLoading = true;
      _extractedText = null;
      _fileName = null;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);

        // --- LÓGICA DE EXTRAÇÃO ATUALIZADA ---
        // Carrega o documento PDF usando os bytes do arquivo
        final PdfDocument document =
            PdfDocument(inputBytes: file.readAsBytesSync());

        // Extrai o texto de todas as páginas
        String text = PdfTextExtractor(document).extractText();

        // Libera os recursos usados pelo documento
        document.dispose();

        setState(() {
          _extractedText = text;
          _fileName = result.files.single.name;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao processar o PDF: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerar Cards de PDF'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_extractedText == null && !_isLoading)
              const Expanded(
                child: EmptyStateWidget(
                  icon: Icons.upload_file_outlined,
                  title: 'Importar de PDF',
                  message:
                      'Selecione um arquivo PDF para que a inteligência artificial gere flashcards automaticamente a partir do conteúdo.',
                ),
              ),
            if (_isLoading)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Processando PDF...'),
                    ],
                  ),
                ),
              ),
            if (_extractedText != null && !_isLoading)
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
            if (!_isLoading && _extractedText == null)
              ElevatedButton.icon(
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('Escolher Arquivo'),
                onPressed: _pickAndProcessPdf,
              ),
            if (!_isLoading && _extractedText != null)
              ElevatedButton.icon(
                icon: const Icon(Icons.smart_toy_outlined),
                label: const Text('Gerar Flashcards (Próximo Passo)'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'A conexão com a IA será implementada a seguir!')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
