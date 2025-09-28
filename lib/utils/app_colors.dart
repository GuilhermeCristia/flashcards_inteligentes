import 'package:flutter/material.dart';

class AppColors {
  // --- TEMA CLARO ---
  static const Color primaryLight =
      Color(0xFF7E57C2); // Roxo principal vibrante
  static const Color backgroundLight =
      Color(0xFFF3E5F5); // Fundo lilás bem claro
  static const Color cardLight = Colors.white; // Cards brancos
  static const Color textLight = Color(0xFF333333); // Texto principal (escuro)

  // --- TEMA ESCURO ---
  static const Color primaryDark =
      Color(0xFF9575CD); // Roxo principal mais claro para contraste
  static const Color backgroundDark =
      Color(0xFF1A1A2E); // Fundo roxo bem escuro/azulado
  static const Color cardDark =
      Color(0xFF242444); // Cards com roxo um pouco mais claro
  static const Color textDark = Color(0xFFE0E0E0); // Texto principal (claro)

  // --- COR QUE FALTAVA ADICIONADA AQUI ---
  static const Color white = Colors.white;

  // Cores de Categoria
  static const List<Color> categoryColors = [
    Colors.deepPurple,
    Colors.blue,
    Colors.teal,
    Colors.green,
    Colors.orange,
    Colors.red,
    Colors.pink,
    Colors.brown,
  ];
}
