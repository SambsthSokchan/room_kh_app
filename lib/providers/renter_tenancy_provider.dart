import 'package:flutter/foundation.dart';

import '../models/booking_model.dart';
import '../models/landlord_upgrade_request_model.dart';
import '../models/notification_model.dart';
import '../models/payment_model.dart';
import '../models/rental_contract_model.dart';
import '../services/api_service.dart';
import '../services/booking_service.dart';
import '../services/contract_service.dart';
import '../services/landlord_upgrade_service.dart';
import '../services/notification_service.dart';
import '../services/payment_service.dart';
import '../services/report_service.dart';

/// Manages Renter bookings, contracts, monthly bills, notifications,
/// support tickets, and landlord upgrade applications.
class RenterTenancyProvider extends ChangeNotifier {
  final BookingService _bookingService;
  final ContractService _contractService;
  final PaymentService _paymentService;
  final NotificationService _notificationService;
  final ReportService _reportService;
  final LandlordUpgradeService _upgradeService;

  RenterTenancyProvider({
    required this._bookingService,
    required this._contractService,
    required this._paymentService,
    required this._notificationService,
    required this._reportService,
    required this._upgradeService,
  });

  List<BookingModel> _bookings = [];
  List<RentalContractModel> _contracts = [];
  List<PaymentModel> _payments = [];
  List<NotificationModel> _notifications = [];
  List<Map<String, dynamic>> _supportRequests = [];
  List<LandlordUpgradeRequestModel> _upgradeRequests = [];

  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<BookingModel> get bookings => _bookings;
  List<RentalContractModel> get contracts => _contracts;
  List<PaymentModel> get payments => _payments;
  List<NotificationModel> get notifications => _notifications;
  List<Map<String, dynamic>> get supportRequests => _supportRequests;
  List<LandlordUpgradeRequestModel> get upgradeRequests => _upgradeRequests;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBookingsAndPayments(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    String? firstError;
    try {
      _bookings = await _bookingService.fetchMyBookings(token);
    } on ApiException catch (e) {
      firstError = e.message;
    } catch (e) {
      firstError = 'Unexpected error: $e';
    }

    try {
      _payments = await _paymentService.fetchMyPayments(token);
    } on ApiException catch (e) {
      firstError ??= e.message;
    } catch (e) {
      firstError ??= 'Unexpected error: $e';
    }

    if (_bookings.isEmpty && _payments.isEmpty && firstError != null) {
      _error = firstError;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadContracts(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _contracts = await _contractService.fetchMyContracts(token);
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

  Future<void> loadNotifications(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _notificationService.fetchMyNotifications(token),
        _notificationService.fetchUnreadCount(token),
      ]);
      _notifications = results[0] as List<NotificationModel>;
      _unreadCount = results[1] as int;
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

  Future<void> markNotificationRead(String token, int notificationId) async {
    final idx =
        _notifications.indexWhere((n) => n.notificationId == notificationId);
    if (idx >= 0 && !_notifications[idx].isRead) {
      _notifications = List.of(_notifications)
        ..[idx] = _notifications[idx].copyWith(isRead: true);
      if (_unreadCount > 0) _unreadCount--;
      notifyListeners();
    }
    try {
      await _notificationService.markAsRead(token, notificationId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('markNotificationRead($notificationId) failed: $e');
      }
    }
  }

  Future<void> loadSupportRequests(String token) async {
    try {
      _supportRequests = await _reportService.fetchMySupportRequests(token);
      notifyListeners();
    } catch (_) {
      // Ignore optional history load failure.
    }
  }

  Future<void> loadUpgradeRequests(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _upgradeRequests = await _upgradeService.fetchMyRequests(token);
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
}
