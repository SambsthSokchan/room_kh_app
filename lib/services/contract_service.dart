import '../config/api_config.dart';
import '../models/rental_contract_model.dart';
import 'api_service.dart';

/// Renter rental contracts API client (`/api/contracts/me`).
class ContractService {
  final ApiService _apiService;

  ContractService({required this._apiService});

  Future<List<RentalContractModel>> fetchMyContracts(String token) async {
    final data = await _apiService.get(ApiConfig.myContracts, token: token);
    final list = data is List
        ? data
        : (data is Map<String, dynamic> && data['content'] is List
            ? data['content'] as List
            : (data is Map<String, dynamic> ? [data] : const []));
    return list
        .whereType<Map<String, dynamic>>()
        .map(RentalContractModel.fromJson)
        .toList();
  }
}
