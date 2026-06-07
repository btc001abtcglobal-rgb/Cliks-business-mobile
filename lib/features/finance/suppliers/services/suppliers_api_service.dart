import 'package:flutter/foundation.dart';
import '../../../../core/services/api_service.dart';

class SuppliersApiService {
  Future<List<Map<String, dynamic>>> fetchSuppliersRaw() async {
    try {
      final res = await ApiService().get('/suppliers');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching suppliers: $e");
      return [];
    }
  }

  Future<void> createSupplier(Map<String, dynamic> data) async {
    await ApiService().post('/suppliers', body: data);
  }
}
