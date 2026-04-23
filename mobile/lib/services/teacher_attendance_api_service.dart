import 'package:mobile/models/teacher_attendance.dart';
import 'package:mobile/services/api_client.dart';

class TeacherAttendanceApiService {
  const TeacherAttendanceApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<TeacherAttendanceMeta> fetchMeta({required String token}) async {
    final json = await _apiClient.get('/mobile/teacher/attendance/meta', token: token);
    return TeacherAttendanceMeta.fromJson(json);
  }

  Future<TeacherAttendanceRegister> fetchRegister({
    required String token,
    required int classroomId,
    required DateTime date,
  }) async {
    final String dateValue = _dateOnly(date);
    final json = await _apiClient.get(
      '/mobile/teacher/attendance/register?classroom_id=$classroomId&date=$dateValue',
      token: token,
    );
    return TeacherAttendanceRegister.fromJson(json);
  }

  Future<TeacherAttendanceSummary> saveRegister({
    required String token,
    required int classroomId,
    required DateTime date,
    required Map<int, Map<String, String>> attendance,
  }) async {
    final json = await _apiClient.post(
      '/mobile/teacher/attendance/register',
      token: token,
      body: <String, dynamic>{
        'classroom_id': classroomId,
        'date': _dateOnly(date),
        'attendance': attendance.map(
          (int key, Map<String, String> value) => MapEntry<String, Map<String, String>>(
            '$key',
            value,
          ),
        ),
      },
    );

    return TeacherAttendanceSummary.fromJson(
      (json['summary'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
    );
  }

  String _dateOnly(DateTime value) {
    final String mm = value.month.toString().padLeft(2, '0');
    final String dd = value.day.toString().padLeft(2, '0');
    return '${value.year}-$mm-$dd';
  }
}
