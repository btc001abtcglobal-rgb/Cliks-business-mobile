import 'env.dart';

class ApiConfig {
  static String get baseEndpoint => Env.baseUrl;
  
  // API Timeouts
  static const int connectTimeoutMs = 15000;
  static const int receiveTimeoutMs = 15000;
  
  // Common Endpoints
  static String get walletBalance => '$baseEndpoint/wallet/balance';
  static String get walletTransactions => '$baseEndpoint/wallet/transactions';
  static String get customerDirectory => '$baseEndpoint/customers';
  static String get supplierDirectory => '$baseEndpoint/suppliers';
  static String get productsInventory => '$baseEndpoint/inventory/products';
}
