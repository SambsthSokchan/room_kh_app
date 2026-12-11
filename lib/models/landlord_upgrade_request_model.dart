/// Landlord upgrade application model matching `/api/landlord-upgrade-requests`.
class LandlordUpgradeRequestModel {
  final int requestId;
  final String businessName;
  final String businessType;
  final String city;
  final String district;
  final String address;
  final String idType;
  final String idNumber;
  final String status;
  final String reviewNote;
  final DateTime? createdAt;

  const LandlordUpgradeRequestModel({
    required this.requestId,
    required this.businessName,
    required this.businessType,
    required this.city,
    required this.district,
    required this.address,
    required this.idType,
    required this.idNumber,
    required this.status,
    this.reviewNote = '',
    this.createdAt,
  });

  factory LandlordUpgradeRequestModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['requestId'] ?? json['id'];
    return LandlordUpgradeRequestModel(
      requestId: rawId is num ? rawId.toInt() : 0,
      businessName: (json['businessName'] ?? '') as String,
      businessType: (json['businessType'] ?? 'INDIVIDUAL') as String,
      city: (json['city'] ?? '') as String,
      district: (json['district'] ?? '') as String,
      address: (json['address'] ?? '') as String,
      idType: (json['idType'] ?? 'NATIONAL_ID') as String,
      idNumber: (json['idNumber'] ?? '') as String,
      status: (json['status'] ?? 'PENDING') as String,
      reviewNote: (json['reviewNote'] ?? json['adminNote'] ?? '') as String,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
