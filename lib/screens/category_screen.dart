import 'package:flashcards_inteligentes/screens/study_screen.dart';
import 'package:flashcards_inteligentes/utils/app_colors.dart';
import 'package:flashcards_inteligentes/utils/app_constants.dart';
import 'package:flashcards_inteligentes/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/deck_provider.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  void _showAddOrEditCategoryDialog(BuildContext context,
      {Category? category}) {
    showDialog(
      context: context,
      builder: (ctx) => AddOrEditCategoryDialog(category: category),
    );
  }

  Future<bool?> _showConfirmationDialog(
      BuildContext context, String categoryName) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text(
          'Tem certeza que deseja apagar a categoria "$categoryName"?\n\nTodos os flashcards dentro dela também serão apagados permanentemente.',
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text('Apagar'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciar Categorias'),
      ),
      body: Consumer<DeckProvider>(
        builder: (ctx, deckProvider, child) {
          if (deckProvider.categories.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.folder_off_outlined,
              title: 'Nenhuma Categoria',
              message:
                  'Clique no botão "+" para criar sua primeira categoria e organizar seus estudos.',
            );
          }
          return AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: deckProvider.categories.length,
              itemBuilder: (ctx, index) {
                final category = deckProvider.categories[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: Dismissible(
                        key: ValueKey(category.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) =>
                            _showConfirmationDialog(context, category.name),
                        onDismissed: (_) {
                          HapticFeedback.lightImpact();
                          deckProvider.deleteCategory(category.id);
                        },
                        background: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 8),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Color(category.colorValue),
                              child: Icon(
                                IconData(category.iconCodePoint,
                                    fontFamily: 'MaterialIcons'),
                                color: Colors.white,
                              ),
                            ),
                            title: Text(category.name),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.play_circle_outline),
                                  tooltip: 'Estudar esta categoria',
                                  onPressed: () {
                                    Navigator.of(context)
                                        .push(MaterialPageRoute(
                                      builder: (ctx) =>
                                          StudyScreen(categoryId: category.id),
                                    ));
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  tooltip: 'Editar categoria',
                                  onPressed: () => _showAddOrEditCategoryDialog(
                                      context,
                                      category: category),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditCategoryDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddOrEditCategoryDialog extends StatefulWidget {
  final Category? category;
  const AddOrEditCategoryDialog({super.key, this.category});

  @override
  State<AddOrEditCategoryDialog> createState() =>
      _AddOrEditCategoryDialogState();
}

class _AddOrEditCategoryDialogState extends State<AddOrEditCategoryDialog> {
  late TextEditingController _nameController;
  late Color _selectedColor;
  late IconData _selectedIcon;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController = TextEditingController(text: widget.category!.name);
      _selectedColor = Color(widget.category!.colorValue);
      _selectedIcon =
          IconData(widget.category!.iconCodePoint, fontFamily: 'MaterialIcons');
    } else {
      _nameController = TextEditingController();
      _selectedColor = AppColors.categoryColors.first;
      _selectedIcon = AppConstants.categoryIcons.first;
    }
  }

  void _saveCategory() {
    final name = _nameController.text;
    if (name.isEmpty) return;

    final provider = Provider.of<DeckProvider>(context, listen: false);

    if (_isEditing) {
      widget.category!.name = name;
      widget.category!.colorValue = _selectedColor.value;
      widget.category!.iconCodePoint = _selectedIcon.codePoint;
      provider.updateCategory(widget.category!);
    } else {
      final newCategory = Category(
        name: name,
        colorValue: _selectedColor.value,
        iconCodePoint: _selectedIcon.codePoint,
      );
      provider.addCategory(newCategory);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Editar Categoria' : 'Nova Categoria'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome da Categoria'),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            const Text('Cor', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppColors.categoryColors.map((color) {
                return InkWell(
                  onTap: () => setState(() => _selectedColor = color),
                  borderRadius: BorderRadius.circular(20),
                  child: CircleAvatar(
                    backgroundColor: color,
                    child: _selectedColor.value == color.value
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Ícone', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.categoryIcons.map((icon) {
                final isSelected = _selectedIcon.codePoint == icon.codePoint;
                return InkWell(
                  onTap: () => setState(() => _selectedIcon = icon),
                  borderRadius: BorderRadius.circular(20),
                  child: CircleAvatar(
                    backgroundColor:
                        isSelected ? _selectedColor : Colors.grey.shade200,
                    child: Icon(
                      icon,
                      color: isSelected ? Colors.white : Colors.grey.shade800,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: _saveCategory,
          child: const Text('Salvar'),
        )
      ],
    );
  }
}
