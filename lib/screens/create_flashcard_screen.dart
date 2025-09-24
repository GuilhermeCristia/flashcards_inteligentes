import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart' as p;
import '../models/category.dart';
import '../models/flashcard.dart';
import '../providers/deck_provider.dart';

class CreateFlashcardScreen extends StatefulWidget {
  final Flashcard? flashcardToEdit;

  const CreateFlashcardScreen({super.key, this.flashcardToEdit});

  @override
  State<CreateFlashcardScreen> createState() => _CreateFlashcardScreenState();
}

class _CreateFlashcardScreenState extends State<CreateFlashcardScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _questionController;
  late TextEditingController _answerController;
  late List<TextEditingController> _optionControllers;

  String? _selectedCategoryId;
  late FlashcardType _selectedType;
  int _correctOptionIndex = 0;
  File? _imageFile;
  bool get _isEditing => widget.flashcardToEdit != null;

  @override
  void initState() {
    super.initState();
    final card = widget.flashcardToEdit;

    _questionController = TextEditingController(text: card?.question ?? '');
    _answerController = TextEditingController(text: card?.answer ?? '');
    _selectedCategoryId = card?.categoryId;
    _selectedType = card?.type ?? FlashcardType.classic;

    if (card != null && card.imagePath != null) {
      _imageFile = File(card.imagePath!);
    }

    if (_selectedType == FlashcardType.multipleChoice &&
        card != null &&
        card.options.isNotEmpty) {
      _optionControllers =
          card.options.map((opt) => TextEditingController(text: opt)).toList();
      _correctOptionIndex = card.options.indexOf(card.answer);
      if (_correctOptionIndex == -1) _correctOptionIndex = 0;
    } else {
      _optionControllers = [TextEditingController(), TextEditingController()];
    }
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

  Future<void> _pickImage() async {
    final pickedImage = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedImage == null) return;

    final appDir = await getApplicationDocumentsDirectory();
    final fileName = p.basename(pickedImage.path);
    final savedImage =
        await File(pickedImage.path).copy('${appDir.path}/$fileName');

    setState(() {
      _imageFile = savedImage;
    });
  }

  void _saveFlashcard() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, selecione uma categoria.')));
      return;
    }

    final provider = Provider.of<DeckProvider>(context, listen: false);

    if (_isEditing) {
      final card = widget.flashcardToEdit!;
      card.question = _questionController.text;
      card.categoryId = _selectedCategoryId!;
      card.imagePath = _imageFile?.path;

      if (_selectedType == FlashcardType.classic) {
        card.answer = _answerController.text;
        card.options.clear();
      } else {
        card.options.clear();
        card.options.addAll(_optionControllers.map((c) => c.text).toList());
        card.answer = card.options[_correctOptionIndex];
      }
      provider.updateFlashcard(card);
    } else {
      Flashcard newFlashcard;
      if (_selectedType == FlashcardType.classic) {
        newFlashcard = Flashcard(
          question: _questionController.text,
          answer: _answerController.text,
          categoryId: _selectedCategoryId!,
          type: FlashcardType.classic,
          imagePath: _imageFile?.path,
        );
      } else {
        final options = _optionControllers.map((c) => c.text).toList();
        newFlashcard = Flashcard(
          question: _questionController.text,
          answer: options[_correctOptionIndex],
          categoryId: _selectedCategoryId!,
          type: FlashcardType.multipleChoice,
          options: options,
          imagePath: _imageFile?.path,
        );
      }
      provider.addFlashcard(newFlashcard);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_isEditing ? 'Editar Flashcard' : 'Criar Flashcard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (_isEditing) const SizedBox.shrink() else _buildTypeSelector(),
              const SizedBox(height: 20),
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Pergunta'),
                validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 10),
              _buildCategoryDropdown(),
              const SizedBox(height: 20),
              _buildImagePicker(),
              const SizedBox(height: 20),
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

  Widget _buildTypeSelector() {
    return SegmentedButton<FlashcardType>(
      segments: const [
        ButtonSegment(value: FlashcardType.classic, label: Text('Clássico')),
        ButtonSegment(
            value: FlashcardType.multipleChoice,
            label: Text('Múltipla Escolha')),
      ],
      selected: {_selectedType},
      onSelectionChanged: (newSelection) {
        setState(() => _selectedType = newSelection.first);
      },
    );
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        if (_imageFile != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              _imageFile!,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        TextButton.icon(
          icon:
              Icon(_imageFile != null ? Icons.edit : Icons.add_photo_alternate),
          label:
              Text(_imageFile != null ? 'Trocar Imagem' : 'Adicionar Imagem'),
          onPressed: _pickImage,
        ),
      ],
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
        validator: (value) => value == null ? 'Selecione uma categoria' : null,
      ),
    );
  }
}
