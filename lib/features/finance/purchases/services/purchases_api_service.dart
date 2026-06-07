import 'package:flutter/foundation.dart';
import '../../../../core/services/api_service.dart';

class PurchasesApiService {
  Future<List<Map<String, dynamic>>> fetchPurchasesRaw() async {
    try {
      final res = await ApiService().get('/purchases');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching purchases: $e");
      return [];
    }
  }

  Future<void> createPurchase(Map<String, dynamic> data) async {
    await ApiService().post('/purchases', body: data);
  }
}
