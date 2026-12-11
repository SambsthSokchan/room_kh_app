import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

/// Manages JWT session persistence, login, registration, and role state.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider({required this._authService});

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = const {};

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated =>
      _token != null && _token!.isNotEmpty && _user != null;
  String? get errorMessage => _errorMessage;
  Map<String, String> get fieldErrors => _fieldErrors;

  void clearErrors() {
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();
  }

  /// Restores saved JWT from `SharedPreferences` and verifies it via `/api/users/me`.
  Future<bool> tryAutoLogin() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(AppConfig.tokenStorageKey);

      if (savedToken == null || savedToken.isEmpty) {
        _isInitialized = true;
        _setLoading(false);
        return false;
      }

      final fetchedUser = await _authService.fetchCurrentUser(savedToken);
      _token = savedToken;
      _user = fetchedUser;
      await prefs.setString(
        AppConfig.userStorageKey,
        jsonEncode(fetchedUser.toJson()),
      );

      _isInitialized = true;
      _setLoading(false);
      return true;
    } on ApiException {
      await _clearPersistedSession();
      _isInitialized = true;
      _setLoading(false);
      return false;
    } catch (_) {
      await _clearPersistedSession();
      _isInitialized = true;
      _setLoading(false);
      return false;
    }
  }

  /// Signs in with email & password and persists the JWT + user profile.
  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;
    _fieldErrors = const {};

    try {
      final result = await _authService.login(email: email, password: password);

      _token = result.accessToken;
      _user = result.user;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConfig.tokenStorageKey, result.accessToken);
      await prefs.setString(
        AppConfig.userStorageKey,
        jsonEncode(result.user.toJson()),
      );

      _isInitialized = true;
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _fieldErrors = e.fieldErrors;
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Unexpected error during login: $e';
      _setLoading(false);
      return false;
    }
  }

  /// Registers a new account (`STUDENT` or `WORKER`).
  Future<bool> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required UserSegment userSegment,
    String language = 'ENGLISH',
    String? university,
    String? faculty,
    String? studyYear,
    String? workplace,
    String? occupation,
    String? jobPosition,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _fieldErrors = const {};

    try {
      await _authService.register(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        confirmPassword: confirmPassword,
        userSegment: userSegment,
        language: language,
        university: university,
        faculty: faculty,
        studyYear: studyYear,
        workplace: workplace,
        occupation: occupation,
        jobPosition: jobPosition,
      );
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _fieldErrors = e.fieldErrors;
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Unexpected error during registration: $e';
      _setLoading(false);
      return false;
    }
  }

  /// Clears stored JWT and user session.
  Future<void> logout() async {
    await _clearPersistedSession();
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();
  }

  /// Requests a password reset code. Returns `null` on failure, `true` on live
  /// success, or `false` when the backend endpoint returns 404 fallback.
  Future<bool?> forgotPassword({required String email}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final live = await _authService.forgotPassword(email: email);
      _setLoading(false);
      return live;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return null;
    } catch (e) {
      _errorMessage = 'Unexpected error: $e';
      _setLoading(false);
      return null;
    }
  }

  /// Resets password using a reset code. Returns `null` on failure, `true` on
  /// live success, or `false` on 404 fallback.
  Future<bool?> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final live = await _authService.resetPassword(
        token: resetToken,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      _setLoading(false);
      return live;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return null;
    } catch (e) {
      _errorMessage = 'Unexpected error: $e';
      _setLoading(false);
      return null;
    }
  }

  /// Changes password for the logged-in user. Returns `null` on failure,
  /// `true` on live success, or `false` on 404 fallback.
  Future<bool?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final jwt = _token;
    if (jwt == null || jwt.isEmpty) {
      _errorMessage = 'Not authenticated';
      notifyListeners();
      return null;
    }

    _setLoading(true);
    _errorMessage = null;
    try {
      final live = await _authService.changePassword(
        bearerToken: jwt,
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      _setLoading(false);
      return live;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return null;
    } catch (e) {
      _errorMessage = 'Unexpected error: $e';
      _setLoading(false);
      return null;
    }
  }

  /// Updates the current user's name, phone, and language with 404 fallback.
  Future<bool?> updateProfile({
    required String fullName,
    required String phoneNumber,
    required String language,
  }) async {
    final jwt = _token;
    if (jwt == null || jwt.isEmpty || _user == null) {
      _errorMessage = 'Not authenticated';
      notifyListeners();
      return null;
    }

    _setLoading(true);
    _errorMessage = null;
    try {
      final updated = await _authService.updateProfile(
        bearerToken: jwt,
        fullName: fullName,
        phoneNumber: phoneNumber,
        language: language,
      );

      final nextUser = updated ??
          UserModel(
            userId: _user!.userId,
            fullName: fullName.trim(),
            email: _user!.email,
            phoneNumber: phoneNumber.trim(),
            role: _user!.role,
            userSegment: _user!.userSegment,
            language: language,
            status: _user!.status,
            createdAt: _user!.createdAt,
          );

      _user = nextUser;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConfig.userStorageKey,
        jsonEncode(nextUser.toJson()),
      );
      _setLoading(false);
      return updated != null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return null;
    } catch (e) {
      _errorMessage = 'Unexpected error: $e';
      _setLoading(false);
      return null;
    }
  }

  Future<void> _clearPersistedSession() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.tokenStorageKey);
    await prefs.remove(AppConfig.userStorageKey);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
