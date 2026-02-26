import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/user.dart' as app_user;
import '../services/supabase_service.dart';
import '../services/java_backend_service.dart';

class AuthProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final JavaBackendService _javaBackendService = JavaBackendService();

  app_user.User? _currentUser;
  bool _isLoading = false;

  app_user.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _supabaseService.authStateChanges.listen((data) async {
      final session = data.session;
      if (session != null) {
        await _loadUserProfile();
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserProfile() async {
    try {
      _currentUser = await _supabaseService.getUserProfile();
      if (_currentUser != null) {
        final user = _supabaseService.currentUser;
        if (user != null) {
          _javaBackendService.setAuthToken(user.id);
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabaseService.signUp(email, password);

      if (response.user != null) {
        // Update user profile with name
        final user = app_user.User(
          id: response.user!.id,
          email: email,
          name: name,
          createdAt: DateTime.now(),
        );

        await _supabaseService.updateUserProfile(user);

        // Sync with Java backend
        try {
          await _javaBackendService.syncUserData(user);
        } catch (e) {
          debugPrint('Warning: Could not sync with backend: $e');
        }

        _currentUser = user;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabaseService.signIn(email, password);
      await _loadUserProfile();

      // Проверка блокировки
      if (_currentUser?.isBlocked == true) {
        await signOut();
        throw Exception('Ваш аккаунт заблокирован');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabaseService.signOut();
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(app_user.User updatedUser) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabaseService.updateUserProfile(updatedUser);

      // Sync with Java backend
      try {
        await _javaBackendService.syncUserData(updatedUser);
      } catch (e) {
        debugPrint('Warning: Could not sync with backend: $e');
      }

      _currentUser = updatedUser;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword(String email) async {
    await _supabaseService.resetPassword(email);
  }
}