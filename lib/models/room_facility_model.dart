/// Facility/amenity item attached to a RoomKH room listing.
class RoomFacilityModel {
  final int facilityId;
  final String facilityName;
  final String? iconName;

  const RoomFacilityModel({
    required this.facilityId,
    required this.facilityName,
    this.iconName,
  });

  factory RoomFacilityModel.fromJson(dynamic raw) {
    if (raw is String) {
      return RoomFacilityModel(facilityId: 0, facilityName: raw);
    }
    final json = (raw as Map<String, dynamic>?) ?? const {};
    return RoomFacilityModel(
      facilityId: (json['facilityId'] ?? json['id'] ?? 0) is num
          ? ((json['facilityId'] ?? json['id']) as num).toInt()
          : 0,
      facilityName:
          (json['facilityName'] ?? json['name'] ?? '') as String,
      iconName: json['iconName'] as String?,
    );
  }
}
