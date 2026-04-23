import 'package:mobile/models/homework_item.dart';
import 'package:mobile/models/teacher_homework_compose.dart';
import 'package:mobile/services/api_client.dart';

class TeacherHomeworkApiService {
  const TeacherHomeworkApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<TeacherHomeworkComposeMeta> fetchMeta({required String token}) async {
    final json = await _apiClient.get('/mobile/teacher/homeworks/meta', token: token);
    return TeacherHomeworkComposeMeta.fromJson(json);
  }

  Future<HomeworkItem> createHomework({
    required String token,
    required int classroomId,
    int? subjectId,
    required String title,
    required String description,
    DateTime? dueAt,
  }) async {
    final json = await _apiClient.post(
      '/mobile/teacher/homeworks',
      token: token,
      body: <String, dynamic>{
        'classroom_id': classroomId,
        'subject_id': subjectId,
        'title': title,
        'description': description,
        'due_at': dueAt?.toIso8601String(),
      },
    );

    return HomeworkItem.fromJson(
      (json['item'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
    );
  }
}
