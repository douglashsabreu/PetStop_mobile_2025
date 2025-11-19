import 'dart:convert';
import '../models/user.dart' as app_user;
import '../services/local_storage.dart';

class AuthController {
  static const String _currentUserKey = 'current_user';
  static const String _usersKey = 'users';

  Future<app_user.User?> signIn(String email, String password) async {
    final usersJson = LocalStorage.getString(_usersKey);
    if (usersJson == null) return null;

    final List<dynamic> usersList = jsonDecode(usersJson);
    for (var userMap in usersList) {
      final user = app_user.User.fromMap(userMap);
      if (user.email == email) {
        final userData = LocalStorage.getString('user_${user.id}');
        if (userData != null) {
          final userMapData = jsonDecode(userData);
          if (userMapData['password'] == password) {
            await LocalStorage.saveString(_currentUserKey, jsonEncode(user.toMap()));
            return user;
          }
        }
      }
    }
    throw Exception('Email ou senha inválidos');
  }

  Future<app_user.User?> signUp(String email, String password, String name) async {
    final usersJson = LocalStorage.getString(_usersKey);
    List<dynamic> usersList = usersJson != null ? jsonDecode(usersJson) : [];

    for (var userMap in usersList) {
      final user = app_user.User.fromMap(userMap);
      if (user.email == email) {
        throw Exception('Email já cadastrado');
      }
    }

    final user = app_user.User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
    );

    usersList.add(user.toMap());
    await LocalStorage.saveString(_usersKey, jsonEncode(usersList));
    await LocalStorage.saveString('user_${user.id}', jsonEncode({
      'password': password,
      ...user.toMap(),
    }));
    await LocalStorage.saveString(_currentUserKey, jsonEncode(user.toMap()));

    return user;
  }

  Future<void> signOut() async {
    await LocalStorage.remove(_currentUserKey);
  }

  Future<app_user.User?> getCurrentUser() async {
    final userJson = LocalStorage.getString(_currentUserKey);
    if (userJson == null) return null;
    return app_user.User.fromMap(jsonDecode(userJson));
  }
}
