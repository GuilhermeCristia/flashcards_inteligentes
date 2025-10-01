// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flashcard.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FlashcardAdapter extends TypeAdapter<Flashcard> {
  @override
  final int typeId = 1;

  @override
  Flashcard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Flashcard(
      question: fields[1] as String,
      answer: fields[2] as String,
      categoryId: fields[3] as String,
      imagePath: fields[6] as String?,
      type: fields[7] as FlashcardType,
      options: (fields[8] as List?)?.cast<String>(),
    )
      ..id = fields[0] as String
      ..difficultyLevel = fields[4] as int
      ..lastReviewed = fields[5] as DateTime
      ..timesCorrect = fields[9] as int
      ..timesIncorrect = fields[10] as int;
  }

  @override
  void write(BinaryWriter writer, Flashcard obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.question)
      ..writeByte(2)
      ..write(obj.answer)
      ..writeByte(3)
      ..write(obj.categoryId)
      ..writeByte(4)
      ..write(obj.difficultyLevel)
      ..writeByte(5)
      ..write(obj.lastReviewed)
      ..writeByte(6)
      ..write(obj.imagePath)
      ..writeByte(7)
      ..write(obj.type)
      ..writeByte(8)
      ..write(obj.options)
      ..writeByte(9)
      ..write(obj.timesCorrect)
      ..writeByte(10)
      ..write(obj.timesIncorrect);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlashcardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FlashcardTypeAdapter extends TypeAdapter<FlashcardType> {
  @override
  final int typeId = 2;

  @override
  FlashcardType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FlashcardType.classic;
      case 1:
        return FlashcardType.multipleChoice;
      default:
        return FlashcardType.classic;
    }
  }

  @override
  void write(BinaryWriter writer, FlashcardType obj) {
    switch (obj) {
      case FlashcardType.classic:
        writer.writeByte(0);
        break;
      case FlashcardType.multipleChoice:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlashcardTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
