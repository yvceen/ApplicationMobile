import 'package:mobile/models/dashboard_data.dart';
import 'package:mobile/services/api_client.dart';

class DashboardApiService {
  const DashboardApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<DashboardData> fetchDashboard({required String token}) async {
    final json = await _apiClient.get('/dashboard', token: token);
    return DashboardData.fromJson(json);
  }
}
