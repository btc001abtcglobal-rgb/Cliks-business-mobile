import '../../../../core/services/api_service.dart';

class SalesApiService {
  final ApiService _apiService = ApiService();

  Future<List<Map<String, dynamic>>> fetchSalesInvoicesRaw() async {
    try {
      final res = await _apiService.get('/billing/invoices');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createSalesInvoice(Map<String, dynamic> data) async {
    try {
      final res = await _apiService.post('/billing/invoices', body: data);
      if (res is Map && res.containsKey('data')) {
        return Map<String, dynamic>.from(res['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteSalesInvoice(int id) async {
    try {
      final res = await _apiService.delete('/billing/invoices/$id');
      if (res is Map && res.containsKey('success')) {
        return res['success'] == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
