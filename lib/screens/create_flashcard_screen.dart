import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/flashcard.dart';
import '../providers/deck_provider.dart';

class CreateFlashcardScreen extends StatefulWidget {
  const CreateFlashcardScreen({super.key});

  @override
  State<CreateFlashcardScreen> createState() => _CreateFlashcardScreenState();
}

class _CreateFlashcardScreenState extends State<CreateFlashcardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController()
  ];

  String? _selectedCategoryId;
  FlashcardType _selectedType = FlashcardType.classic;
  int _correctOptionIndex = 0;

  void _saveFlashcard() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione uma categoria.')),
      );
      return;
    }

    Flashcard newFlashcard;

    if (_selectedType == FlashcardType.classic) {
      newFlashcard = Flashcard(
        question: _questionController.text,
        answer: _answerController.text,
        categoryId: _selectedCategoryId!,
        type: FlashcardType.classic,
      );
    } else {
      final options = _optionControllers.map((c) => c.text).toList();
      if (options.any((o) => o.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preencha todas as opções.')),
        );
        return;
      }
      newFlashcard = Flashcard(
        question: _questionController.text,
        answer: options[_correctOptionIndex],
        categoryId: _selectedCategoryId!,
        type: FlashcardType.multipleChoice,
        options: options,
      );
    }

    Provider.of<DeckProvider>(context, listen: false)
        .addFlashcard(newFlashcard);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar Flashcard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Seletor de Tipo de Pergunta
              SegmentedButton<FlashcardType>(
                segments: const [
                  ButtonSegment(
                      value: FlashcardType.classic, label: Text('Clássico')),
                  ButtonSegment(
                      value: FlashcardType.multipleChoice,
                      label: Text('Múltipla Escolha')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (newSelection) {
                  setState(() => _selectedType = newSelection.first);
                },
              ),
              const SizedBox(height: 20),

              // Campos de Pergunta e Categoria (comuns a ambos)
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Pergunta'),
                validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 10),
              _buildCategoryDropdown(), // Dropdown de Categoria

              const SizedBox(height: 20),

              // Campos específicos para cada tipo
              if (_selectedType == FlashcardType.classic)
                _buildClassicFields()
              else
                _buildMultipleChoiceFields(),

              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _saveFlashcard,
                child: const Text('Salvar Flashcard'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassicFields() {
    return TextFormField(
      controller: _answerController,
      decoration: const InputDecoration(labelText: 'Resposta'),
      validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
    );
  }

  Widget _buildMultipleChoiceFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Opções (marque a correta):',
            style: TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _optionControllers.length,
          itemBuilder: (ctx, index) {
            return Row(
              children: [
                Radio<int>(
                  value: index,
                  groupValue: _correctOptionIndex,
                  onChanged: (value) {
                    setState(() {
                      _correctOptionIndex = value!;
                    });
                  },
                ),
                Expanded(
                  child: TextFormField(
                    controller: _optionControllers[index],
                    decoration:
                        InputDecoration(labelText: 'Opção ${index + 1}'),
                    validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
                  ),
                ),
              ],
            );
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle),
              onPressed: _optionControllers.length > 2
                  ? () => setState(() {
                        _optionControllers.removeLast();
                        // Garante que o índice selecionado não seja inválido
                        if (_correctOptionIndex >= _optionControllers.length) {
                          _correctOptionIndex = _optionControllers.length - 1;
                        }
                      })
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.add_circle),
              onPressed: _optionControllers.length < 5
                  ? () => setState(
                      () => _optionControllers.add(TextEditingController()))
                  : null,
            ),
          ],
        )
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Consumer<DeckProvider>(
      builder: (ctx, deckProvider, _) => DropdownButtonFormField<String>(
        value: _selectedCategoryId,
        hint: const Text('Selecione uma categoria'),
        items: deckProvider.categories.map((Category category) {
          return DropdownMenuItem(
            value: category.id,
            child: Text(category.name),
          );
        }).toList(),
        onChanged: (value) => setState(() => _selectedCategoryId = value),
        validator: (value) => value == null ? 'Selecone uma categoria' : null,
      ),
    );
  }
}
