import '../models/supplier_item.dart';
import '../services/suppliers_api_service.dart';

class SuppliersRepository {
  final SuppliersApiService _apiService;

  SuppliersRepository({SuppliersApiService? apiService})
      : _apiService = apiService ?? SuppliersApiService();

  Future<List<SupplierItem>> getSuppliers() async {
    final raw = await _apiService.fetchSuppliersRaw();
    return raw.map((json) => SupplierItem.fromJson(json)).toList();
  }

  Future<void> createSupplier(SupplierItem supplier) async {
    await _apiService.createSupplier(supplier.toJson());
  }
}
