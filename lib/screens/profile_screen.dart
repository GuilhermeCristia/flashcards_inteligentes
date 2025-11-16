import 'package:flashcards_inteligentes/providers/local_auth_provider.dart';
import 'package:flashcards_inteligentes/providers/theme_provider.dart';
import 'package:flashcards_inteligentes/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _extractNameFromEmail(String email) {
    if (!email.contains('@')) {
      return email;
    }
    final namePart = email.split('@').first;
    if (namePart.isEmpty) return 'Usuário';
    return namePart[0].toUpperCase() + namePart.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<LocalAuthProvider>(context);
    final isDarkMode = themeProvider.themeMode == ThemeMode.dark;

    final userEmail = authProvider.userEmail ?? 'local@usuario.com';
    final userName = _extractNameFromEmail(userEmail);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                    style: const TextStyle(fontSize: 40),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  userName,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  userEmail,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Modo Escuro'),
                  secondary: Icon(isDarkMode
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined),
                  value: isDarkMode,
                  onChanged: (value) {
                    themeProvider.toggleTheme(value);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notificações'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Funcionalidade a ser implementada!')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(Icons.logout, color: Colors.red.shade400),
              title: Text(
                'Sair',
                style: TextStyle(color: Colors.red.shade400),
              ),
              onTap: () {
                Provider.of<LocalAuthProvider>(context, listen: false)
                    .signOut();

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (ctx) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
