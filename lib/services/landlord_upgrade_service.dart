import '../config/api_config.dart';
import '../models/landlord_upgrade_request_model.dart';
import 'api_service.dart';

/// Landlord upgrade application API client (`/api/landlord-upgrade-requests`).
class LandlordUpgradeService {
  final ApiService _apiService;

  LandlordUpgradeService({required this._apiService});

  Future<List<LandlordUpgradeRequestModel>> fetchMyRequests(
    String token,
  ) async {
    try {
      final data = await _apiService.get(
        ApiConfig.myLandlordUpgradeRequests,
        token: token,
      );
      final list = data is List
          ? data
          : (data is Map<String, dynamic> && data['content'] is List
              ? data['content'] as List
              : (data is Map<String, dynamic> ? [data] : const []));
      return list
          .whereType<Map<String, dynamic>>()
          .map(LandlordUpgradeRequestModel.fromJson)
          .toList();
    } on ApiException catch (e) {
      if (e.statusCode == 404) return const [];
      rethrow;
    }
  }

  Future<LandlordUpgradeRequestModel> submitRequest({
    required String token,
    required String businessName,
    required String businessType,
    required String contactNumber,
    required String city,
    required String district,
    required String address,
    required String idType,
    required String idNumber,
    String? idDocumentPath,
    String? businessPhotoPath,
  }) async {
    final body = <String, dynamic>{
      'businessName': businessName.trim(),
      'businessType': businessType,
      'contactNumber': contactNumber.trim(),
      'city': city.trim(),
      'district': district.trim(),
      'businessAddress': address.trim(),
      'idType': idType,
      'idNumber': idNumber.trim(),
      if (idDocumentPath != null && idDocumentPath.isNotEmpty)
        'idPhotoUrl': idDocumentPath,
      if (businessPhotoPath != null && businessPhotoPath.isNotEmpty)
        'businessPhotoUrl': businessPhotoPath,
    };

    final data = await _apiService.post(
      ApiConfig.landlordUpgradeRequests,
      token: token,
      body: body,
    );
    return LandlordUpgradeRequestModel.fromJson(
      (data as Map<String, dynamic>?) ?? body,
    );
  }
}
