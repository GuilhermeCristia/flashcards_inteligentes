import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIResponse {
  final List<Map<String, String>>? flashcards;
  final String? errorMessage;

  AIResponse({this.flashcards, this.errorMessage});

  bool get hasError => errorMessage != null;
}

class AIService {
  final GenerativeModel _model = GenerativeModel(
    model: 'gemini-pro',
    apiKey: dotenv.env['GEMINI_API_KEY']!,
  );

  Future<AIResponse> generateFlashcardsFromText(String text) async {
    final prompt = '''
      Aja como um assistente de estudos. Com base no texto fornecido abaixo, gere uma lista de 5 a 10 flashcards no formato pergunta e resposta.
      As perguntas devem ser claras e concisas. As respostas devem ser curtas e diretas, baseadas exclusivamente no texto.
      Retorne a resposta EXATAMENTE no seguinte formato JSON, sem nenhuma formatação adicional ou texto extra:
      [
        {"pergunta": "Qual a primeira pergunta?", "resposta": "Esta é a primeira resposta."},
        {"pergunta": "Qual a segunda pergunta?", "resposta": "Esta é a segunda resposta."}
      ]

      TEXTO PARA ANÁLISE:
      "$text"
    ''';

    try {
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        return AIResponse(
            errorMessage:
                "A IA retornou uma resposta vazia. O conteúdo pode ter sido bloqueado por segurança.");
      }

      final cleanJson =
          response.text!.replaceAll('```json', '').replaceAll('```', '').trim();

      final List<dynamic> jsonList = jsonDecode(cleanJson);

      final flashcards =
          jsonList.map((item) => Map<String, String>.from(item)).toList();
      return AIResponse(flashcards: flashcards);
    } catch (e) {
      print('Erro ao gerar flashcards: $e');
      return AIResponse(
          errorMessage: 'Falha ao se comunicar com a IA: ${e.toString()}');
    }
  }
}
