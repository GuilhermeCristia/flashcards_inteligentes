import 'dart:async';
import 'package:flashcards_inteligentes/providers/local_auth_provider.dart';
import 'package:flashcards_inteligentes/screens/auth/login_screen.dart';
import 'package:flashcards_inteligentes/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Espera um pouco para a tela de splash aparecer e então verifica o login
    Timer(const Duration(seconds: 2), _checkAuth);
  }

  void _checkAuth() {
    if (!mounted) return;

    // Acessa o provider. Como o provider já carregou a sessão no construtor,
    // podemos apenas ler o valor de userEmail.
    final authProvider = Provider.of<LocalAuthProvider>(context, listen: false);

    if (authProvider.userEmail != null) {
      // Se houver um usuário, vai para a Home
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (ctx) => const HomeScreen()),
      );
    } else {
      // Se não, vai para o Login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (ctx) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Flashcards Inteligentes',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
