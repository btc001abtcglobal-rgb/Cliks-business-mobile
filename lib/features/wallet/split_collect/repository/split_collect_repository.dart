import 'package:btc_business/core/services/api_service.dart';
import '../models/split_partner.dart';
import '../models/split_expense.dart';

class SplitCollectRepository {
  final ApiService _apiService = ApiService();

  Future<List<SplitPartner>> getSplitSummary() async {
    final res = await _apiService.get('/split-expenses/summary');
    if (res is Map && res.containsKey('data')) {
      final List list = res['data'] ?? [];
      return list.map((item) => SplitPartner.fromJson(Map<String, dynamic>.from(item))).toList();
    } else if (res is List) {
      return res.map((item) => SplitPartner.fromJson(Map<String, dynamic>.from(item))).toList();
    }
    return [];
  }

  Future<List<SplitExpense>> getSplitExpenses() async {
    final res = await _apiService.get('/split-expenses');
    if (res is Map && res.containsKey('data')) {
      final List list = res['data'] ?? [];
      return list.map((item) => SplitExpense.fromJson(Map<String, dynamic>.from(item))).toList();
    } else if (res is List) {
      return res.map((item) => SplitExpense.fromJson(Map<String, dynamic>.from(item))).toList();
    }
    return [];
  }

  Future<SplitExpense> getSplitExpense(int id) async {
    final res = await _apiService.get('/split-expenses/$id');
    if (res is Map && res.containsKey('data')) {
      return SplitExpense.fromJson(Map<String, dynamic>.from(res['data']));
    }
    return SplitExpense.fromJson(Map<String, dynamic>.from(res));
  }

  Future<void> createSplitExpense({
    required String title,
    required double totalAmount,
    required String date,
    required String splitType,
    required String paidBy,
    required List<Map<String, dynamic>> participants,
  }) async {
    await _apiService.post(
      '/split-expenses',
      body: {
        'title': title,
        'total_amount': totalAmount,
        'date': date,
        'split_type': splitType,
        'paid_by': paidBy,
        'participants': participants,
      },
    );
  }

  Future<void> settleFriend(String name) async {
    await _apiService.patch(
      '/split-expenses/settle-friend',
      body: {
        'name': name,
      },
    );
  }

  Future<void> deleteSplitExpense(int id) async {
    await _apiService.delete('/split-expenses/$id');
  }
}
