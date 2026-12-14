/// Active or past rental contract model matching `/api/contracts/me`.
class RentalContractModel {
  final int contractId;
  final int roomId;
  final int landlordId;
  final String roomTitle;
  final String landlordName;
  final String landlordPhone;
  final String renterName;
  final DateTime? startDate;
  final DateTime? endDate;
  final double monthlyRent;
  final double depositAmount;
  final int paymentDueDay;
  final String status;
  final String terms;

  const RentalContractModel({
    required this.contractId,
    required this.roomId,
    this.landlordId = 0,
    required this.roomTitle,
    required this.landlordName,
    required this.landlordPhone,
    required this.renterName,
    this.startDate,
    this.endDate,
    required this.monthlyRent,
    required this.depositAmount,
    required this.paymentDueDay,
    required this.status,
    required this.terms,
  });

  factory RentalContractModel.fromJson(Map<String, dynamic> json) {
    return RentalContractModel(
      contractId: _asInt(json['contractId'] ?? json['id']),
      roomId: _asInt(json['roomId']),
      landlordId: _asInt(
        json['landlordId'] ??
            json['landlordProfileId'] ??
            json['landlordUserId'],
      ),
      roomTitle: (json['roomTitle'] ?? 'Room') as String,
      landlordName:
          (json['landlordName'] ?? json['landlordBusinessName'] ?? '') as String,
      landlordPhone: (json['landlordPhone'] ?? '') as String,
      renterName: (json['renterName'] ?? '') as String,
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'].toString())
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'].toString())
          : null,
      monthlyRent: _asDouble(json['monthlyRent']),
      depositAmount: _asDouble(json['depositAmount'] ?? json['securityDeposit']),
      paymentDueDay: _asInt(json['paymentDueDay'], 1),
      status: (json['status'] ?? 'ACTIVE') as String,
      terms: (json['terms'] ?? json['houseRules'] ?? '') as String,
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
