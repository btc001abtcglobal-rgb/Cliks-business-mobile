import 'package:flutter/foundation.dart';
import '../../../../core/services/api_service.dart';
import '../models/customer_model.dart';

class CustomerApiService {
  final ApiService _apiService = ApiService();

  Future<List<Map<String, dynamic>>> fetchCustomersRaw() async {
    final String endpoint = '/customers';
    debugPrint("Fetching customer data from $endpoint");

    try {
      final res = await _apiService.get(endpoint);
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching customers: $e");
      return [];
    }
  }

  Future<bool> createCustomer(CustomerModel customer) async {
    try {
      final res = await _apiService.post('/customers', body: {
        'name': customer.name,
        'phone': customer.phone,
        'email': customer.email,
        'gstin': customer.gstin,
        'billing_address': customer.billingAddress,
        'shipping_address': customer.shippingAddress,
        'outstanding_balance': customer.outstandingBalance,
        'loyalty_points': customer.loyaltyPoints,
        'status': customer.status.toLowerCase(),
      });
      return res is Map && res['success'] == true;
    } catch (e) {
      debugPrint("Error creating customer: $e");
      return false;
    }
  }
}
