import 'package:flashcards_inteligentes/screens/study_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/deck_provider.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  void _showAddOrEditCategoryDialog(BuildContext context,
      {Category? category}) {
    final isEditing = category != null;
    final categoryController =
        TextEditingController(text: isEditing ? category.name : '');

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEditing ? 'Editar Categoria' : 'Nova Categoria'),
          content: TextField(
            controller: categoryController,
            decoration: const InputDecoration(labelText: 'Nome da Categoria'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            TextButton(
              child: const Text('Salvar'),
              onPressed: () {
                final newName = categoryController.text;
                if (newName.isNotEmpty) {
                  final provider =
                      Provider.of<DeckProvider>(context, listen: false);
                  if (isEditing) {
                    category.name = newName;
                    provider.updateCategory(category);
                  } else {
                    provider.addCategory(newName);
                  }
                  Navigator.of(ctx).pop();
                }
              },
            ),
          ],
        );
      },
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
            return const Center(
              child: Text('Nenhuma categoria criada. Adicione uma no botão +'),
            );
          }
          return ListView.builder(
            itemCount: deckProvider.categories.length,
            itemBuilder: (ctx, index) {
              final category = deckProvider.categories[index];

              return Dismissible(
                key: ValueKey(category.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) =>
                    _showConfirmationDialog(context, category.name),
                onDismissed: (_) {
                  deckProvider.deleteCategory(category.id);
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: ListTile(
                  title: Text(category.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.play_circle_outline),
                        tooltip: 'Estudar esta categoria',
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (ctx) =>
                                StudyScreen(categoryId: category.id),
                          ));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Editar categoria',
                        onPressed: () => _showAddOrEditCategoryDialog(context,
                            category: category),
                      ),
                    ],
                  ),
                ),
              );
            },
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
