import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  static Stream<User?> getAuthState() {
    return _auth.authStateChanges();
  }

  static Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Сталася несподівана помилка: ${e.toString()}';
    }
  }

  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Сталася несподівана помилка: ${e.toString()}';
    }
  }

  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      if (kDebugMode) {
        print('Error signing out: $e');
      }
      rethrow;
    }
  }

  static String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Пароль занадто слабкий. Використайте мінімум 6 символів.';
      case 'email-already-in-use':
        return 'Цей email вже використовується іншим акаунтом.';
      case 'invalid-email':
        return 'Невірний формат email адреси.';
      case 'user-disabled':
        return 'Цей акаунт було відключено.';
      case 'user-not-found':
        return 'Користувача з таким email не знайдено.';
      case 'wrong-password':
        return 'Невірний пароль. Спробуйте ще раз.';
      case 'invalid-credential':
        return 'Невірні облікові дані. Перевірте email та пароль.';
      case 'operation-not-allowed':
        return 'Ця операція не дозволена.';
      case 'too-many-requests':
        return 'Занадто багато запитів. Спробуйте пізніше.';
      case 'network-request-failed':
        return 'Помилка мережі. Перевірте інтернет-з\'єднання.';
      default:
        return 'Помилка автентифікації: ${e.message ?? "Невідома помилка"}';
    }
  }

  static Future<void> updateDisplayName(String name) async {
    try {
      await _auth.currentUser?.updateDisplayName(name);
      await _auth.currentUser?.reload();
    } catch (e) {
      if (kDebugMode) {
        print('Error updating display name: $e');
      }
      rethrow;
    }
  }
}
