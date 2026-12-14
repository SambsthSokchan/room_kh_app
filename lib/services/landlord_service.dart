import '../config/api_config.dart';
import '../models/booking_model.dart';
import '../models/payment_model.dart';
import '../models/rental_contract_model.dart';
import '../models/room_model.dart';
import 'api_service.dart';

/// Landlord operations API client (Rooms, Bookings, Contracts, Billing).
class LandlordService {
  final ApiService _apiService;

  LandlordService({required this._apiService});

  Future<List<RoomModel>> fetchMyRooms(String token) async {
    final data = await _apiService.get(ApiConfig.myRooms, token: token);
    return _unwrapList(data)
        .whereType<Map<String, dynamic>>()
        .map(RoomModel.fromJson)
        .toList();
  }

  Future<RoomModel> createRoom({
    required String token,
    required String title,
    required String description,
    required String roomType,
    required double monthlyRent,
    required String city,
    required String district,
    required String address,
    String? nearbyUniversity,
    List<String> facilities = const [],
    List<String> photoUrls = const [],
  }) async {
    final body = <String, dynamic>{
      'roomTitle': title.trim(),
      'description': description.trim(),
      'roomType': roomType,
      'monthlyRent': monthlyRent,
      'city': city.trim(),
      'district': district.trim(),
      'roomAddress': address.trim(),
      if (nearbyUniversity != null && nearbyUniversity.trim().isNotEmpty)
        'nearbyUniversity': nearbyUniversity.trim(),
      if (facilities.isNotEmpty) 'facilities': facilities,
      if (photoUrls.isNotEmpty) 'photoUrls': photoUrls,
    };
    final data = await _apiService.post(
      ApiConfig.rooms,
      token: token,
      body: body,
    );
    return RoomModel.fromJson((data as Map<String, dynamic>?) ?? const {});
  }

  Future<bool> updateRoom({
    required String token,
    required int roomId,
    required String title,
    required String description,
    required String roomType,
    required double monthlyRent,
    required String city,
    required String district,
    required String address,
    String? nearbyUniversity,
  }) async {
    try {
      await _apiService.put(
        ApiConfig.updateRoom(roomId),
        token: token,
        body: {
          'roomTitle': title.trim(),
          'description': description.trim(),
          'roomType': roomType,
          'monthlyRent': monthlyRent,
          'city': city.trim(),
          'district': district.trim(),
          'roomAddress': address.trim(),
          if (nearbyUniversity != null && nearbyUniversity.trim().isNotEmpty)
            'nearbyUniversity': nearbyUniversity.trim(),
        },
      );
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return false;
      }
      rethrow;
    }
  }

  Future<void> updateRoomStatus({
    required String token,
    required int roomId,
    required String status,
  }) async {
    await _apiService.patch(
      ApiConfig.updateRoomStatus(roomId),
      token: token,
      body: {'status': status},
    );
  }

  Future<List<BookingModel>> fetchLandlordBookings(String token) async {
    final data =
        await _apiService.get(ApiConfig.landlordBookings, token: token);
    return _unwrapList(data)
        .whereType<Map<String, dynamic>>()
        .map(BookingModel.fromJson)
        .toList();
  }

  Future<void> rejectBooking({
    required String token,
    required int bookingId,
    required String reason,
  }) async {
    await _apiService.patch(
      ApiConfig.rejectBooking(bookingId),
      token: token,
      body: {
        'reason': reason.trim(),
        'rejectionReason': reason.trim(),
      },
    );
  }

  Future<RentalContractModel> createContract({
    required String token,
    required int bookingId,
    required DateTime startDate,
    required DateTime endDate,
    required double depositAmount,
    required int paymentDueDay,
    String? terms,
  }) async {
    final data = await _apiService.post(
      ApiConfig.contracts,
      token: token,
      body: {
        'bookingId': bookingId,
        'startDate': _isoDate(startDate),
        'endDate': _isoDate(endDate),
        'depositAmount': depositAmount,
        'securityDeposit': depositAmount,
        'paymentDueDay': paymentDueDay,
        if (terms != null && terms.trim().isNotEmpty) 'terms': terms.trim(),
      },
    );
    return RentalContractModel.fromJson(
      (data as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<List<RentalContractModel>> fetchLandlordContracts(String token) async {
    final data =
        await _apiService.get(ApiConfig.landlordContracts, token: token);
    return _unwrapList(data)
        .whereType<Map<String, dynamic>>()
        .map(RentalContractModel.fromJson)
        .toList();
  }

  Future<void> renewContract({
    required String token,
    required int contractId,
    required DateTime newEndDate,
  }) async {
    await _apiService.patch(
      ApiConfig.renewContract(contractId),
      token: token,
      body: {'newEndDate': _isoDate(newEndDate), 'endDate': _isoDate(newEndDate)},
    );
  }

  Future<void> closeContract({
    required String token,
    required int contractId,
  }) async {
    await _apiService.patch(ApiConfig.closeContract(contractId), token: token);
  }

  Future<List<PaymentModel>> fetchLandlordPayments(String token) async {
    final data =
        await _apiService.get(ApiConfig.landlordPayments, token: token);
    return _unwrapList(data)
        .whereType<Map<String, dynamic>>()
        .map(PaymentModel.fromJson)
        .toList();
  }

  Future<PaymentModel> recordBill({
    required String token,
    required int contractId,
    required DateTime billingMonth,
    required double baseRent,
    required double waterFee,
    required double electricityFee,
    required double otherFee,
  }) async {
    final normalizedMonth = DateTime(billingMonth.year, billingMonth.month, 1);
    final data = await _apiService.post(
      ApiConfig.payments,
      token: token,
      body: {
        'contractId': contractId,
        'paymentMonth': _isoDate(normalizedMonth),
        'billingMonth': _isoDate(normalizedMonth),
        'baseRent': baseRent,
        'waterFee': waterFee,
        'electricityFee': electricityFee,
        'otherFee': otherFee,
      },
    );
    return PaymentModel.fromJson((data as Map<String, dynamic>?) ?? const {});
  }

  Future<void> markPaymentPaid({
    required String token,
    required int paymentId,
    required String paymentMethod,
    String? receiptUrl,
  }) async {
    await _apiService.patch(
      ApiConfig.markPaymentPaid(paymentId),
      token: token,
      body: {
        'paymentMethod': paymentMethod,
        if (receiptUrl != null && receiptUrl.trim().isNotEmpty)
          'receiptUrl': receiptUrl.trim(),
      },
    );
  }

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  List<dynamic> _unwrapList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['content'] is List) {
      return data['content'] as List;
    }
    return const [];
  }
}
