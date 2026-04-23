import 'package:mobile/models/appointment_item.dart';
import 'package:mobile/services/api_client.dart';

class AppointmentsApiService {
  const AppointmentsApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<AppointmentsInbox> fetchInbox({required String token}) async {
    final json = await _apiClient.get('/appointments', token: token);
    final itemsJson = json['items'] as List<dynamic>? ?? <dynamic>[];
    final childrenJson = json['children'] as List<dynamic>? ?? <dynamic>[];

    return AppointmentsInbox(
      items: itemsJson
          .whereType<Map<String, dynamic>>()
          .map(AppointmentItem.fromJson)
          .toList(),
      children: childrenJson
          .whereType<Map<String, dynamic>>()
          .map(AppointmentChildOption.fromJson)
          .toList(),
    );
  }

  Future<AppointmentItem> createAppointment({
    required String token,
    required String title,
    required DateTime scheduledAt,
    String? message,
    String? parentPhone,
    int? studentId,
  }) async {
    final json = await _apiClient.post(
      '/appointments',
      token: token,
      body: <String, dynamic>{
        'title': title,
        'scheduled_at': scheduledAt.toIso8601String(),
        if (message != null && message.trim().isNotEmpty) 'message': message.trim(),
        if (parentPhone != null && parentPhone.trim().isNotEmpty) 'parent_phone': parentPhone.trim(),
        if (studentId != null && studentId > 0) 'student_id': studentId,
      },
    );

    final itemJson = json['item'];
    if (itemJson is! Map<String, dynamic>) {
      throw ApiException('Invalid appointment response.');
    }

    return AppointmentItem.fromJson(itemJson);
  }
}
