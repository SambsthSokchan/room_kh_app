import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../models/landlord_upgrade_request_model.dart';
import '../models/payment_model.dart';
import '../models/room_model.dart';
import '../models/user_model.dart';
import '../services/admin_service.dart';
import '../services/api_service.dart';
import '../services/dashboard_service.dart';

/// Manages Admin dashboard, moderation queues, user management, and comms state.
class AdminProvider extends ChangeNotifier {
  final DashboardService _dashboardService;
  final AdminService _adminService;

  AdminProvider({
    required this._dashboardService,
    required this._adminService,
  });

  AdminDashboardData? _dashboard;
  List<RoomModel> _pendingRooms = [];
  List<LandlordUpgradeRequestModel> _pendingUpgrades = [];
  List<UserModel> _users = [];
  List<Map<String, dynamic>> _broadcasts = [];
  List<Map<String, dynamic>> _roomReports = [];
  List<Map<String, dynamic>> _disputeReports = [];
  List<Map<String, dynamic>> _supportRequests = [];
  List<RoomModel> _allRooms = [];
  List<PaymentModel> _allPayments = [];
  List<Map<String, dynamic>> _activityLogs = [];

  bool _isLoading = false;
  String? _error;

  AdminDashboardData? get dashboard => _dashboard;
  List<RoomModel> get pendingRooms => _pendingRooms;
  List<LandlordUpgradeRequestModel> get pendingUpgrades => _pendingUpgrades;
  List<UserModel> get users => _users;
  List<Map<String, dynamic>> get broadcasts => _broadcasts;
  List<Map<String, dynamic>> get roomReports => _roomReports;
  List<Map<String, dynamic>> get disputeReports => _disputeReports;
  List<Map<String, dynamic>> get supportRequests => _supportRequests;
  List<RoomModel> get allRooms => _allRooms;
  List<PaymentModel> get allPayments => _allPayments;
  List<Map<String, dynamic>> get activityLogs => _activityLogs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboard(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _dashboard = await _dashboardService.fetchAdminDashboard(token);
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadModerationQueues(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _adminService.fetchPendingRooms(token),
        _adminService.fetchPendingUpgrades(token),
      ]);
      _pendingRooms = results[0] as List<RoomModel>;
      _pendingUpgrades = results[1] as List<LandlordUpgradeRequestModel>;
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUsers(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _users = await _adminService.fetchUsers(token);
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCommsAndQueues(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _adminService.fetchBroadcasts(token),
        _adminService.fetchPendingQueue(token, ApiConfig.pendingRoomReports),
        _adminService.fetchPendingQueue(token, ApiConfig.pendingDisputeReports),
        _adminService.fetchPendingQueue(token, ApiConfig.pendingSupportRequests),
      ]);
      _broadcasts = results[0];
      _roomReports = results[1];
      _disputeReports = results[2];
      _supportRequests = results[3];
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOversight(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _adminService.fetchAllRooms(token),
        _adminService.fetchAllPayments(token),
        _adminService.fetchActivityLogs(token),
      ]);
      _allRooms = results[0] as List<RoomModel>;
      _allPayments = results[1] as List<PaymentModel>;
      _activityLogs = results[2] as List<Map<String, dynamic>>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
}
