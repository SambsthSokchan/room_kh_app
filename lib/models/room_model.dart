import 'room_facility_model.dart';
import 'room_photo_model.dart';

/// Public / detailed room model matching Spring Boot `RoomResponseDTO`.
class RoomModel {
  final int roomId;
  final String title;
  final String description;
  final String roomType;
  final double monthlyRent;
  final String city;
  final String district;
  final String address;
  final String nearbyUniversity;
  final String status;
  final String moderationStatus;
  final double averageRating;
  final int ratingCount;
  final int landlordId;
  final String landlordName;
  final String landlordBusinessName;
  final String landlordPhone;
  final List<RoomPhotoModel> photos;
  final List<RoomFacilityModel> facilities;

  const RoomModel({
    required this.roomId,
    required this.title,
    required this.description,
    required this.roomType,
    required this.monthlyRent,
    required this.city,
    required this.district,
    required this.address,
    required this.nearbyUniversity,
    required this.status,
    required this.moderationStatus,
    required this.averageRating,
    required this.ratingCount,
    required this.landlordId,
    required this.landlordName,
    required this.landlordBusinessName,
    required this.landlordPhone,
    this.photos = const [],
    this.facilities = const [],
  });

  String? get primaryPhotoUrl {
    if (photos.isEmpty) return null;
    for (final photo in photos) {
      if (photo.isPrimary && photo.photoUrl.isNotEmpty) {
        return photo.photoUrl;
      }
    }
    return photos.first.photoUrl.isNotEmpty ? photos.first.photoUrl : null;
  }

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    final rawPhotos =
        (json['photos'] as List?) ?? (json['photoUrls'] as List?) ?? const [];
    final rawFacilities = (json['facilities'] as List?) ?? const [];

    final parsedPhotos = rawPhotos
        .map((item) {
          if (item is Map<String, dynamic>) {
            return RoomPhotoModel.fromJson(item);
          }
          if (item is String && item.trim().isNotEmpty) {
            return RoomPhotoModel(photoId: 0, photoUrl: item.trim());
          }
          return null;
        })
        .whereType<RoomPhotoModel>()
        .toList();

    final parsedFacilities =
        rawFacilities.map(RoomFacilityModel.fromJson).toList();

    return RoomModel(
      roomId: _asInt(json['roomId'] ?? json['id']),
      title: (json['roomTitle'] ?? json['title'] ?? 'Room') as String,
      description: (json['description'] ?? '') as String,
      roomType: (json['roomType'] ?? 'SINGLE_ROOM') as String,
      monthlyRent: _asDouble(json['monthlyRent'] ?? json['price']),
      city: (json['city'] ?? '') as String,
      district: (json['district'] ?? '') as String,
      address: (json['roomAddress'] ?? json['address'] ?? '') as String,
      nearbyUniversity: (json['nearbyUniversity'] ?? '') as String,
      status: (json['status'] ?? json['occupancyStatus'] ?? 'VACANT') as String,
      moderationStatus: (json['moderationStatus'] ?? 'APPROVED') as String,
      averageRating: _asDouble(json['averageRating']),
      ratingCount: _asInt(json['ratingCount'] ?? json['totalRatings']),
      landlordId: _asInt(json['landlordId'] ?? json['landlordProfileId']),
      landlordName: (json['landlordName'] ?? '') as String,
      landlordBusinessName:
          (json['landlordBusinessName'] ?? json['businessName'] ?? '') as String,
      landlordPhone: (json['landlordPhone'] ?? '') as String,
      photos: parsedPhotos,
      facilities: parsedFacilities,
    );
  }

  static int _asInt(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static double _asDouble(dynamic value, [double fallback = 0.0]) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }
}

/// Paginated wrapper for `GET /api/rooms/public`.
class RoomPageResult {
  final List<RoomModel> rooms;
  final int page;
  final int totalPages;
  final bool last;

  const RoomPageResult({
    required this.rooms,
    required this.page,
    required this.totalPages,
    required this.last,
  });
}
