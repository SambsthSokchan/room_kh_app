import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

/// Role-scoped dashboard API calls for Slice 1.
class DashboardService {
  final ApiService _apiService;

  DashboardService({required this._apiService});

  Future<UserDashboardData> fetchUserDashboard(String token) async {
    final data = await _apiService.get(ApiConfig.userDashboard, token: token);
    return UserDashboardData.fromJson(
      (data as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<LandlordDashboardData> fetchLandlordDashboard(String token) async {
    final data = await _apiService.get(
      ApiConfig.landlordDashboard,
      token: token,
    );
    return LandlordDashboardData.fromJson(
      (data as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<AdminDashboardData> fetchAdminDashboard(String token) async {
    final data = await _apiService.get(ApiConfig.adminDashboard, token: token);
    return AdminDashboardData.fromJson(
      (data as Map<String, dynamic>?) ?? const {},
    );
  }
}
