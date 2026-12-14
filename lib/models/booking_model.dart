/// Booking request model matching `/api/bookings`.
class BookingModel {
  final int bookingId;
  final int roomId;
  final String roomTitle;
  final String roomDistrict;
  final double monthlyRent;
  final String status;
  final DateTime? moveInDate;
  final DateTime? moveOutDate;
  final int occupantCount;
  final String contactPhone;
  final String note;
  final String rejectionOrCancelReason;
  final DateTime? createdAt;

  const BookingModel({
    required this.bookingId,
    required this.roomId,
    required this.roomTitle,
    required this.roomDistrict,
    required this.monthlyRent,
    required this.status,
    this.moveInDate,
    this.moveOutDate,
    this.occupantCount = 1,
    this.contactPhone = '',
    this.note = '',
    this.rejectionOrCancelReason = '',
    this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: _asInt(json['bookingId'] ?? json['id']),
      roomId: _asInt(json['roomId']),
      roomTitle: (json['roomTitle'] ?? json['roomName'] ?? 'Room') as String,
      roomDistrict: (json['roomDistrict'] ?? json['district'] ?? '') as String,
      monthlyRent: _asDouble(json['monthlyRent'] ?? json['rentAmount']),
      status: (json['status'] ?? json['bookingStatus'] ?? 'PENDING').toString(),
      moveInDate: json['moveInDate'] != null
          ? DateTime.tryParse(json['moveInDate'].toString())
          : null,
      moveOutDate: json['moveOutDate'] != null
          ? DateTime.tryParse(json['moveOutDate'].toString())
          : null,
      occupantCount: _asInt(
        json['tenantHeadcount'] ?? json['occupantCount'] ?? json['headcount'],
        1,
      ),
      contactPhone:
          (json['contactNumber'] ?? json['contactPhone'] ?? '') as String,
      note:
          (json['bookingNote'] ?? json['note'] ?? json['message'] ?? '') as String,
      rejectionOrCancelReason:
          (json['rejectionReason'] ?? json['cancelReason'] ?? '') as String,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  static int _asInt(dynamic v, [int fallback = 0]) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  static double _asDouble(dynamic v, [double fallback = 0.0]) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? fallback;
    return fallback;
  }
}
