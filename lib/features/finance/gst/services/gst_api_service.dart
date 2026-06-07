import 'package:btc_business/core/services/api_service.dart';

class GstApiService {
  final ApiService _apiService = ApiService();

  Future<List<Map<String, dynamic>>> fetchFinancialEntriesRaw() async {
    try {
      final res = await _apiService.get('/accounting/journal-entries');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (_) {
      // Fallback safely to empty list on network or database exceptions
    }
    return [];
  }
}
