import '../config/api_config.dart';
import '../models/payment_model.dart';
import 'api_service.dart';

/// Renter monthly bills & payment history API client (`/api/payments`).
class PaymentService {
  final ApiService _apiService;

  PaymentService({required this._apiService});

  Future<List<PaymentModel>> fetchMyPayments(String token) async {
    final data = await _apiService.get(ApiConfig.myPayments, token: token);
    return _parsePayments(data);
  }

  Future<List<PaymentModel>> fetchContractPayments(
    String token,
    int contractId,
  ) async {
    final data = await _apiService.get(
      ApiConfig.contractPayments(contractId),
      token: token,
    );
    return _parsePayments(data);
  }

  List<PaymentModel> _parsePayments(dynamic data) {
    final list = data is List
        ? data
        : (data is Map<String, dynamic> && data['content'] is List
            ? data['content'] as List
            : const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(PaymentModel.fromJson)
        .toList();
  }
}
