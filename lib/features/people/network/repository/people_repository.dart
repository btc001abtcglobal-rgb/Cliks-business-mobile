import '../../../../core/services/api_service.dart';

class PeopleRepository {
  final ApiService _apiService;

  PeopleRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // GET /people
  Future<List<Map<String, dynamic>>> getPeople() async {
    final response = await _apiService.get('/people');
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      return List<Map<String, dynamic>>.from(data);
    }
    throw Exception(response?['message'] ?? 'Failed to retrieve people directory');
  }

  // POST /people
  Future<Map<String, dynamic>> createPerson({
    required String name,
    required String roleType,
    String? company,
    String? phone,
    String? email,
  }) async {
    final response = await _apiService.post('/people', body: {
      'name': name,
      'role_type': roleType.toLowerCase(),
      'company': company ?? '',
      'phone': phone ?? '',
      'email': email ?? '',
    });
    if (response != null && response['success'] == true) {
      return Map<String, dynamic>.from(response['data']);
    }
    throw Exception(response?['message'] ?? 'Failed to enroll contact');
  }

  // DELETE /people/:id
  Future<void> deletePerson(int id) async {
    await _apiService.delete('/people/$id');
  }

  // GET /people/transactions (Global Ledger)
  Future<List<Map<String, dynamic>>> getGlobalTransactions() async {
    final response = await _apiService.get('/people/transactions');
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      return List<Map<String, dynamic>>.from(data);
    }
    return [];
  }

  // GET /people/reminders (Global Reminders)
  Future<List<Map<String, dynamic>>> getGlobalReminders() async {
    final response = await _apiService.get('/people/reminders');
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      return List<Map<String, dynamic>>.from(data);
    }
    return [];
  }

  // POST /people/:personId/transactions
  Future<void> createTransaction({
    required int personId,
    required String type, // lent, borrowed, settled
    required double amount,
    required String date, // yyyy-MM-dd
    required String description,
  }) async {
    final response = await _apiService.post('/people/$personId/transactions', body: {
      'type': type.toLowerCase(),
      'amount': amount,
      'date': date,
      'description': description,
    });
    if (response == null || response['success'] != true) {
      throw Exception(response?['message'] ?? 'Failed to log peer transaction');
    }
  }

  // DELETE /people/:personId/transactions/:id
  Future<void> deleteTransaction(int personId, int transactionId) async {
    await _apiService.delete('/people/$personId/transactions/$transactionId');
  }

  // POST /people/:personId/reminders
  Future<void> createReminder({
    required int personId,
    required String title,
    required double amount,
    required String dueDate,
  }) async {
    final response = await _apiService.post('/people/$personId/reminders', body: {
      'title': title,
      'due_date': dueDate,
      'message': 'Friendly loan payment alert of amount: ₹$amount',
    });
    if (response == null || response['success'] != true) {
      throw Exception(response?['message'] ?? 'Failed to dispatch alert');
    }
  }

  // DELETE /people/:personId/reminders/:id
  Future<void> deleteReminder(int personId, int reminderId) async {
    await _apiService.delete('/people/$personId/reminders/$reminderId');
  }
}
