import '../models/customer_model.dart';
import '../services/customer_api_service.dart';

class CustomerRepository {
  final CustomerApiService _apiService;

  CustomerRepository({CustomerApiService? apiService})
      : _apiService = apiService ?? CustomerApiService();

  Future<List<CustomerModel>> getCustomers() async {
    final rawData = await _apiService.fetchCustomersRaw();
    return rawData.map((json) => CustomerModel.fromJson(json)).toList();
  }

  Future<bool> createCustomer(CustomerModel customer) async {
    return await _apiService.createCustomer(customer);
  }
}
