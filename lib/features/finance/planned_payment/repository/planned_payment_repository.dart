import '../../../../core/services/api_service.dart';
import '../models/planned_payment.dart';

class PlannedPaymentRepository {
  final ApiService _apiService;

  PlannedPaymentRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<PlannedPayment>> getPayments() async {
    final response = await _apiService.get('/planned-payments');
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      return data.map((json) => PlannedPayment.fromJson(json)).toList();
    }
    throw Exception(response?['message'] ?? 'Failed to retrieve scheduled payments');
  }

  Future<PlannedPayment> createPayment({
    required String name,
    required double amount,
    required String dueDate,
    required String type, // SEND, RECEIVE
    required String category,
    int? personId,
    String? description,
  }) async {
    final response = await _apiService.post('/planned-payments', body: {
      'name': name,
      'amount': amount,
      'due_date': dueDate,
      'type': type,
      'category': category,
      'person_id': personId,
      'frequency': null,
      'account_id': null,
      'status': 'pending',
    });
    if (response != null && response['success'] == true) {
      return PlannedPayment.fromJson(response['data']);
    }
    throw Exception(response?['message'] ?? 'Failed to schedule payment');
  }

  Future<void> markPaid(int id) async {
    final response = await _apiService.patch('/planned-payments/$id/mark-paid');
    if (response == null || response['success'] != true) {
      throw Exception(response?['message'] ?? 'Failed to mark payment as paid');
    }
  }

  Future<void> deletePayment(int id) async {
    await _apiService.delete('/planned-payments/$id');
  }

  Future<List<Map<String, dynamic>>> getPeopleList() async {
    final response = await _apiService.get('/people');
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      return data.map((json) => {
        'id': json['id'] is int ? json['id'] : (int.tryParse(json['id'].toString()) ?? 0),
        'name': json['name'] ?? '',
      }).toList();
    }
    return [];
  }
}
