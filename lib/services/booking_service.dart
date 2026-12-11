import '../config/api_config.dart';
import '../models/booking_model.dart';
import 'api_service.dart';

/// Renter booking API client (`/api/bookings`).
class BookingService {
  final ApiService _apiService;

  BookingService({required this._apiService});

  Future<BookingModel> createBooking({
    required String token,
    required int roomId,
    required DateTime moveInDate,
    DateTime? moveOutDate,
    required int occupantCount,
    required String contactPhone,
    String? note,
  }) async {
    final body = <String, dynamic>{
      'roomId': roomId,
      'moveInDate': _formatIsoDate(moveInDate),
      if (moveOutDate != null) 'moveOutDate': _formatIsoDate(moveOutDate),
      'occupantCount': occupantCount,
      'headcount': occupantCount,
      'contactPhone': contactPhone.trim(),
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    };
    final data = await _apiService.post(
      ApiConfig.bookings,
      token: token,
      body: body,
    );
    return BookingModel.fromJson(
      (data as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<List<BookingModel>> fetchMyBookings(String token) async {
    dynamic data;
    try {
      data = await _apiService.get(ApiConfig.myBookings, token: token);
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404) {
        data = await _apiService.get('/api/bookings/me', token: token);
      } else {
        rethrow;
      }
    }
    final list = _unwrapList(data);
    return list
        .whereType<Map<String, dynamic>>()
        .map(BookingModel.fromJson)
        .toList();
  }

  Future<void> cancelBooking({
    required String token,
    required int bookingId,
    required String reason,
    String? note,
  }) async {
    await _apiService.patch(
      ApiConfig.cancelBooking(bookingId),
      token: token,
      body: {
        'reason': reason,
        'cancelReason': reason,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
  }

  String _formatIsoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  List<dynamic> _unwrapList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['content'] is List) {
      return data['content'] as List;
    }
    return const [];
  }
}
