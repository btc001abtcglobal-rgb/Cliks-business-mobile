import '../../../../core/services/api_service.dart';

class SegregationApiService {
  final ApiService _apiService;

  SegregationApiService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<Map<String, dynamic>>> fetchStrategiesRaw() async {
    final res = await _apiService.get('/business-segregation');
    if (res is Map && res.containsKey('data')) {
      final List list = res['data'] ?? [];
      return list.map((item) => Map<String, dynamic>.from(item)).toList();
    }
    return [];
  }

  Future<void> deleteStrategyRaw(dynamic id) async {
    await _apiService.delete('/business-segregation/$id');
  }

  Future<void> createStrategyRaw(Map<String, dynamic> body) async {
    await _apiService.post('/business-segregation', body: body);
  }
}
