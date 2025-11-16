import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class LocalAuthProvider with ChangeNotifier {
  // Caixa para armazenar pares de 'email: senha'
  final Box _userBox = Hive.box('users');
  // Caixa para armazenar a sessão do usuário logado
  final Box _sessionBox = Hive.box('session');

  String? _currentUserEmail;

  String? get userEmail => _currentUserEmail;

  LocalAuthProvider() {
    // Ao iniciar o provider, verifica se já existe uma sessão salva
    _loadUserSession();
  }

  void _loadUserSession() {
    _currentUserEmail = _sessionBox.get('loggedInUserEmail');
    notifyListeners();
  }

  // Tenta cadastrar um novo usuário
  Future<String?> signUp(String email, String password) async {
    if (_userBox.containsKey(email)) {
      return 'Este e-mail já está cadastrado.';
    }
    // Salva o novo usuário
    await _userBox.put(email, password);

    // Tenta fazer o login automaticamente após o cadastro
    await signIn(email, password);
    return null; // Sucesso
  }

  // Tenta fazer login
  Future<String?> signIn(String email, String password) async {
    if (!_userBox.containsKey(email)) {
      return 'Usuário não encontrado.';
    }

    final storedPassword = _userBox.get(email);
    if (storedPassword != password) {
      return 'Senha incorreta.';
    }

    // Sucesso! Salva a sessão
    await _sessionBox.put('loggedInUserEmail', email);
    _currentUserEmail = email;
    notifyListeners();
    return null; // Sucesso
  }

  // Faz logout
  Future<void> signOut() async {
    await _sessionBox.delete('loggedInUserEmail');
    _currentUserEmail = null;
    notifyListeners();
  }
}
