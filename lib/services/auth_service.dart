import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

/// Authentication and current-user API calls.
class AuthService {
  final ApiService _apiService;

  AuthService({required this._apiService});

  /// Logs in a user via `POST /api/auth/login`.
  Future<AuthLoginResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _apiService.post(
      ApiConfig.login,
      body: {'email': email.trim(), 'password': password},
    );
    return AuthLoginResponse.fromJson(
      (data as Map<String, dynamic>?) ?? const {},
    );
  }

  /// Registers a renter account via `POST /api/auth/register`.
  Future<void> register({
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
    final body = <String, dynamic>{
      'fullName': fullName.trim(),
      'email': email.trim(),
      'phoneNumber': phoneNumber.trim(),
      'password': password,
      'confirmPassword': confirmPassword,
      'userSegment': userSegment.apiValue,
      'language': language,
    };

    if (userSegment == UserSegment.student) {
      if (university != null && university.trim().isNotEmpty) {
        body['university'] = university.trim();
      }
      if (faculty != null && faculty.trim().isNotEmpty) {
        body['faculty'] = faculty.trim();
      }
      if (studyYear != null && studyYear.trim().isNotEmpty) {
        body['studyYear'] = int.tryParse(studyYear.trim()) ?? studyYear.trim();
      }
    } else if (userSegment == UserSegment.worker) {
      if (workplace != null && workplace.trim().isNotEmpty) {
        body['workplace'] = workplace.trim();
      }
      if (occupation != null && occupation.trim().isNotEmpty) {
        body['occupation'] = occupation.trim();
      }
      if (jobPosition != null && jobPosition.trim().isNotEmpty) {
        body['jobPosition'] = jobPosition.trim();
      }
    }

    await _apiService.post(ApiConfig.register, body: body);
  }

  /// Fetches the authenticated user's profile via `GET /api/users/me`.
  Future<UserModel> fetchCurrentUser(String token) async {
    final data = await _apiService.get(ApiConfig.currentUser, token: token);
    return UserModel.fromJson((data as Map<String, dynamic>?) ?? const {});
  }

  /// Requests a password reset code via `POST /api/auth/forgot-password`.
  ///
  /// Returns `true` if handled live, or `false` if the endpoint returns 404.
  Future<bool> forgotPassword({required String email}) async {
    try {
      await _apiService.post(
        ApiConfig.forgotPassword,
        body: {'email': email.trim()},
      );
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return false;
      rethrow;
    }
  }

  /// Resets password with a verification code via `POST /api/auth/reset-password`.
  Future<bool> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _apiService.post(
        ApiConfig.resetPassword,
        body: {
          'token': token.trim(),
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
      );
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return false;
      rethrow;
    }
  }

  /// Changes the authenticated user's password via `POST /api/auth/change-password`.
  Future<bool> changePassword({
    required String bearerToken,
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _apiService.post(
        ApiConfig.changePassword,
        token: bearerToken,
        body: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
      );
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return false;
      rethrow;
    }
  }

  /// Updates the authenticated user's profile via `PUT /api/users/me`.
  ///
  /// Returns the updated [UserModel], or `null` when the backend returns 404.
  Future<UserModel?> updateProfile({
    required String bearerToken,
    required String fullName,
    required String phoneNumber,
    required String language,
  }) async {
    try {
      final data = await _apiService.put(
        ApiConfig.currentUser,
        token: bearerToken,
        body: {
          'fullName': fullName.trim(),
          'phoneNumber': phoneNumber.trim(),
          'language': language,
        },
      );
      return UserModel.fromJson((data as Map<String, dynamic>?) ?? const {});
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return null;
      }
      rethrow;
    }
  }
}
