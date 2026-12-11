import 'package:flutter/foundation.dart';

import '../models/booking_model.dart';
import '../models/payment_model.dart';
import '../models/rental_contract_model.dart';
import '../models/room_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/dashboard_service.dart';
import '../services/landlord_service.dart';

/// Manages Landlord dashboard, rooms, bookings, contracts, and billing state.
class LandlordProvider extends ChangeNotifier {
  final DashboardService _dashboardService;
  final LandlordService _landlordService;

  LandlordProvider({
    required this._dashboardService,
    required this._landlordService,
  });

  LandlordDashboardData? _dashboard;
  List<RoomModel> _myRooms = [];
  List<BookingModel> _bookings = [];
  List<RentalContractModel> _contracts = [];
  List<PaymentModel> _payments = [];

  bool _isLoading = false;
  String? _error;

  LandlordDashboardData? get dashboard => _dashboard;
  List<RoomModel> get myRooms => _myRooms;
  List<BookingModel> get bookings => _bookings;
  List<RentalContractModel> get contracts => _contracts;
  List<PaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboard(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _dashboard = await _dashboardService.fetchLandlordDashboard(token);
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

  Future<void> loadMyRooms(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _myRooms = await _landlordService.fetchMyRooms(token);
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

  Future<void> loadBookingsAndContracts(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _landlordService.fetchLandlordBookings(token),
        _landlordService.fetchLandlordContracts(token),
      ]);
      _bookings = results[0] as List<BookingModel>;
      _contracts = results[1] as List<RentalContractModel>;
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

  Future<void> loadPayments(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _payments = await _landlordService.fetchLandlordPayments(token);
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
