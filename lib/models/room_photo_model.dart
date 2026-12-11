/// Photo item attached to a RoomKH room listing.
class RoomPhotoModel {
  final int photoId;
  final String photoUrl;
  final bool isPrimary;
  final int displayOrder;

  const RoomPhotoModel({
    required this.photoId,
    required this.photoUrl,
    this.isPrimary = false,
    this.displayOrder = 0,
  });

  factory RoomPhotoModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['photoId'] ?? json['id'];
    final rawOrder = json['displayOrder'];
    return RoomPhotoModel(
      photoId: rawId is num ? rawId.toInt() : 0,
      photoUrl: (json['photoUrl'] ?? json['url'] ?? '') as String,
      isPrimary: (json['isPrimary'] ?? json['primary'] ?? false) as bool,
      displayOrder: rawOrder is num ? rawOrder.toInt() : 0,
    );
  }
}
