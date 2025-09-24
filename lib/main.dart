import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/category.dart';
import 'models/flashcard.dart'; // Importe o flashcard.dart
import 'providers/deck_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(FlashcardAdapter());

  Hive.registerAdapter(FlashcardTypeAdapter());

  await Hive.openBox<Category>('categories');
  await Hive.openBox<Flashcard>('flashcards');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => DeckProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flashcards Inteligentes',
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
