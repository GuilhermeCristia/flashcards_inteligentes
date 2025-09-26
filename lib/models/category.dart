import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'category.g.dart';

@HiveType(typeId: 0)
class Category extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int colorValue;

  @HiveField(3)
  int iconCodePoint;

  Category({
    required this.name,
    required this.colorValue,
    required this.iconCodePoint,
  }) {
    id = const Uuid().v4();
  }
}
