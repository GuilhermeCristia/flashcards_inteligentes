import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'flashcard.g.dart';

@HiveType(typeId: 2)
enum FlashcardType {
  @HiveField(0)
  classic,

  @HiveField(1)
  multipleChoice,
}

@HiveType(typeId: 1)
class Flashcard extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  String question;

  @HiveField(2)
  String answer;

  @HiveField(3)
  String categoryId;

  @HiveField(4)
  int difficultyLevel;

  @HiveField(5)
  DateTime lastReviewed;

  @HiveField(6)
  String? imagePath;

  @HiveField(7)
  final FlashcardType type;

  // Lista de opções para perguntas de múltipla escolha.
  @HiveField(8)
  final List<String> options;

  Flashcard({
    required this.question,
    required this.answer,
    required this.categoryId,
    this.imagePath,
    this.type = FlashcardType.classic, // Valor padrão
    this.options = const [], // Valor padrão
  })  : difficultyLevel = 3,
        lastReviewed = DateTime.now() {
    id = const Uuid().v4();
  }
}
