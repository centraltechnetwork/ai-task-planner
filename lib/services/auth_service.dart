import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

/// Authentication service with offline/dummy mode.
/// When Firebase Auth is not configured, provides local-only auth.
class AuthService {
  UserModel? _currentUser;
  bool _isFirebaseAvailable = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isFirebaseAvailable => _isFirebaseAvailable;

  Future<void> init() async {
    try {
      // Check if Firebase is available
      _isFirebaseAvailable = false;
    } catch (_) {
      _isFirebaseAvailable = false;
    }
  }

  Future<UserModel?> signInWithEmail(String email, String password) async {
    if (_isFirebaseAvailable) {
      // Production Firebase Auth flow
      return null;
    }

    // Offline mode: create local user
    _currentUser = UserModel(
      uid: 'local_${email.hashCode}',
      email: email,
      displayName: email.split('@').first,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    );
    debugPrint('AuthService: Signed in locally as ${_currentUser!.email}');
    return _currentUser;
  }

  Future<UserModel?> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    if (_isFirebaseAvailable) {
      return null;
    }

    _currentUser = UserModel(
      uid: 'local_${email.hashCode}',
      email: email,
      displayName: displayName,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    );
    return _currentUser;
  }

  Future<UserModel?> signInWithGoogle() async {
    if (_isFirebaseAvailable) {
      // Production Google Sign-In flow
      return null;
    }

    // Offline mode
    _currentUser = UserModel(
      uid: 'local_google_user',
      email: 'user@gmail.com',
      displayName: 'Google User',
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    );
    return _currentUser;
  }

  Future<void> signOut() async {
    _currentUser = null;
    if (_isFirebaseAvailable) {
      // await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> resetPassword(String email) async {
    if (_isFirebaseAvailable) {
      // await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    }
  }
}
