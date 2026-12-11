import '../config/api_config.dart';
import 'api_service.dart';

/// Room reports, dispute reports, and support requests API client.
class ReportService {
  final ApiService _apiService;

  ReportService({required this._apiService});

  Future<void> submitRoomReport({
    required String token,
    required int roomId,
    required String reason,
    required String description,
    String? evidenceImagePath,
  }) async {
    final body = <String, dynamic>{
      'roomId': roomId,
      'reason': reason,
      'description': description.trim(),
    };
    if (evidenceImagePath != null && evidenceImagePath.isNotEmpty) {
      body['evidenceUrl'] = evidenceImagePath;
    }

    await _apiService.post(
      ApiConfig.roomReports,
      token: token,
      body: body,
    );
  }

  Future<void> submitDisputeReport({
    required String token,
    int? contractId,
    required String subject,
    required String description,
  }) async {
    await _apiService.post(
      ApiConfig.disputeReports,
      token: token,
      body: {
        'contractId': ?contractId,
        'subject': subject.trim(),
        'title': subject.trim(),
        'description': description.trim(),
      },
    );
  }

  Future<void> submitSupportRequest({
    required String token,
    required String category,
    required String subject,
    required String message,
  }) async {
    await _apiService.post(
      ApiConfig.supportRequests,
      token: token,
      body: {
        'category': category,
        'subject': subject.trim(),
        'message': message.trim(),
        'description': message.trim(),
      },
    );
  }

  Future<List<Map<String, dynamic>>> fetchMySupportRequests(
    String token,
  ) async {
    final data =
        await _apiService.get(ApiConfig.mySupportRequests, token: token);
    final list = data is List
        ? data
        : (data is Map<String, dynamic> && data['content'] is List
            ? data['content'] as List
            : const []);
    return list.whereType<Map<String, dynamic>>().toList();
  }
}
