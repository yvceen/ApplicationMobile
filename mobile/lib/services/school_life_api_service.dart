import 'package:flutter/foundation.dart';
import 'package:mobile/models/school_life_overview.dart';
import 'package:mobile/services/api_client.dart';

class SchoolLifeApiService {
  const SchoolLifeApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<SchoolLifeOverview> fetchOverview({required String token}) async {
    final json = await _apiClient.get('/school-life/overview', token: token);
    return SchoolLifeOverview.fromJson(json);
  }

  Future<AttendanceScanResult> submitScan({
    required String token,
    required String code,
  }) async {
    if (kDebugMode) {
      debugPrint('SchoolLifeApiService.submitScan token present: ${token.isNotEmpty}');
      debugPrint('SchoolLifeApiService.submitScan code: $code');
    }

    final json = await _apiClient.post(
      '/mobile/attendance/scan',
      token: token,
      body: <String, dynamic>{'code': code},
    );
    return AttendanceScanResult.fromJson(json);
  }

  Future<void> transitionPickup({
    required String token,
    required int pickupRequestId,
    required String action,
    String? decisionNote,
  }) async {
    await _apiClient.post(
      '/school-life/pickup-requests/$pickupRequestId/transition',
      token: token,
      body: <String, dynamic>{
        'action': action,
        if (decisionNote != null && decisionNote.trim().isNotEmpty) 'decision_note': decisionNote.trim(),
      },
    );
  }
}
