import '../models/purchase_doc.dart';
import '../services/purchases_api_service.dart';

class PurchasesRepository {
  final PurchasesApiService _apiService;

  PurchasesRepository({PurchasesApiService? apiService})
      : _apiService = apiService ?? PurchasesApiService();

  Future<List<PurchaseDoc>> getPurchases() async {
    final raw = await _apiService.fetchPurchasesRaw();
    return raw.map((json) => PurchaseDoc.fromJson(json)).toList();
  }

  Future<void> createPurchase(PurchaseDoc doc) async {
    await _apiService.createPurchase(doc.toJson());
  }
}
