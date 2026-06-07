import '../../../../core/services/api_service.dart';
import '../models/business_plan.dart';
import '../models/business_plan_item.dart';

class FinancialPlanRepository {
  final ApiService _apiService;

  FinancialPlanRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<BusinessPlan>> getPlans() async {
    final response = await _apiService.get('/business-plans');
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      return data.map((json) => BusinessPlan.fromJson(json)).toList();
    }
    throw Exception(response?['message'] ?? 'Failed to retrieve strategic plans');
  }

  Future<BusinessPlan> createPlan({
    required String name,
    required String description,
    required String startDate,
    required String endDate,
    required double totalBudget,
    required String status,
  }) async {
    final response = await _apiService.post('/business-plans', body: {
      'name': name,
      'description': description,
      'start_date': startDate,
      'end_date': endDate,
      'total_budget': totalBudget,
      'status': status,
    });
    if (response != null && response['success'] == true) {
      // Endpoint responds with new record attributes in data key
      final Map<String, dynamic> data = response['data'];
      // The API may omit description/start_date/end_date in its response body,
      // so populate them from parameters for safe model initialization
      final populated = {
        'id': data['id'],
        'user_id': data['user_id'] ?? 1,
        'name': data['name'] ?? name,
        'description': description,
        'start_date': startDate,
        'end_date': endDate,
        'total_budget': data['total_budget'] ?? totalBudget,
        'status': data['status'] ?? status,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      return BusinessPlan.fromJson(populated);
    }
    throw Exception(response?['message'] ?? 'Failed to create strategic plan initiative');
  }

  Future<void> deletePlan(int id) async {
    final response = await _apiService.delete('/business-plans/$id');
    if (response == null || response['success'] != true) {
      throw Exception(response?['message'] ?? 'Failed to remove strategic plan');
    }
  }

  Future<List<BusinessPlanItem>> getPlanItems(int planId) async {
    final response = await _apiService.get('/business-plans/$planId/items');
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      return data.map((json) => BusinessPlanItem.fromJson(json)).toList();
    }
    throw Exception(response?['message'] ?? 'Failed to retrieve strategic items');
  }

  Future<void> addPlanItem({
    required int planId,
    required String type,
    required String category,
    required String description,
    required double amount,
    required String date,
  }) async {
    final response = await _apiService.post('/business-plans/$planId/items', body: {
      'type': type,
      'category': category,
      'description': description,
      'amount': amount,
      'date': date,
    });
    if (response == null || response['success'] != true) {
      throw Exception(response?['message'] ?? 'Failed to append strategic item');
    }
  }
}
