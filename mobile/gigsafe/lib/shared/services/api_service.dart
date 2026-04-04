import 'package:dio/dio.dart';
import '../../shared/models/models.dart';

class ApiService {
  late final Dio _dio;
  static const String _baseUrl = 'https://gigsafe-backend.onrender.com'; // Target Render URL

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ));
  }

  Future<Map<String, dynamic>> calculatePremium(String workerUid, String pincode, String platform, String coverageTier) async {
    final response = await _dio.post('/premium/calculate', data: {
      "worker_uid": workerUid,
      "pincode": pincode,
      "platform": platform,
      "coverage_tier": coverageTier,
      "week_start_date": DateTime.now().toIso8601String().split('T')[0],
      "claims_history_weeks": 4, // Mock constant
    });
    return response.data;
  }

  Future<Map<String, dynamic>> checkTriggers(String pincode) async {
    final response = await _dio.post('/triggers/check', data: {
      "pincode": pincode,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> processClaim(String workerUid, String policyId, String eventId) async {
    final response = await _dio.post('/claims/process', data: {
      "worker_uid": workerUid,
      "policy_id": policyId,
      "event_id": eventId,
    });
    return response.data;
  }
}

final apiService = ApiService();
