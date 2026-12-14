/// Monthly rent & utility bill model matching `/api/payments/me`.
class PaymentModel {
  final int paymentId;
  final int contractId;
  final String roomTitle;
  final DateTime? billingMonth;
  final double baseRent;
  final double waterFee;
  final double electricityFee;
  final double otherFee;
  final double totalAmount;
  final String status;
  final String paymentMethod;
  final DateTime? paidAt;
  final String landlordPhone;

  const PaymentModel({
    required this.paymentId,
    required this.contractId,
    required this.roomTitle,
    this.billingMonth,
    required this.baseRent,
    required this.waterFee,
    required this.electricityFee,
    required this.otherFee,
    required this.totalAmount,
    required this.status,
    this.paymentMethod = '',
    this.paidAt,
    this.landlordPhone = '',
  });

  bool get isPaid => status.toUpperCase() == 'PAID';

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final base = _asDouble(json['baseRent'] ?? json['rentAmount']);
    final water = _asDouble(json['waterFee']);
    final electric = _asDouble(json['electricityFee']);
    final other = _asDouble(json['otherFee'] ?? json['otherFees']);
    final rawTotal = _asDouble(json['totalAmount'] ?? json['amount']);
    final computedTotal =
        rawTotal > 0 ? rawTotal : (base + water + electric + other);

    return PaymentModel(
      paymentId: _asInt(json['paymentId'] ?? json['id']),
      contractId: _asInt(json['contractId']),
      roomTitle: (json['roomTitle'] ?? 'Monthly Rent') as String,
      billingMonth: (json['paymentMonth'] ?? json['billingMonth']) != null
          ? DateTime.tryParse(
              (json['paymentMonth'] ?? json['billingMonth']).toString(),
            )
          : null,
      baseRent: base,
      waterFee: water,
      electricityFee: electric,
      otherFee: other,
      totalAmount: computedTotal,
      status: (json['status'] ?? json['paymentStatus'] ?? 'UNPAID').toString(),
      paymentMethod: (json['paymentMethod'] ?? '') as String,
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'].toString())
          : null,
      landlordPhone: (json['landlordPhone'] ?? '') as String,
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
