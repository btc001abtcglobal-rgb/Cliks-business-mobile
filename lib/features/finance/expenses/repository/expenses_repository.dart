import '../models/expense_voucher.dart';
import '../models/staff_claim.dart';
import '../services/expenses_api_service.dart';

class ExpensesRepository {
  final ExpensesApiService _apiService;

  ExpensesRepository({ExpensesApiService? apiService})
      : _apiService = apiService ?? ExpensesApiService();

  Future<Map<String, dynamic>> getExpensesData() async {
    final raw = await _apiService.fetchExpensesDataRaw();
    
    final vouchers = (raw['vouchers'] as List)
        .map((json) => ExpenseVoucher.fromJson(json))
        .toList();
        
    final claims = (raw['claims'] as List)
        .map((json) => StaffClaim.fromJson(json))
        .toList();

    return {
      "vouchers": vouchers,
      "claims": claims,
    };
  }

  Future<List<Map<String, dynamic>>> getBudgets() async {
    return await _apiService.fetchBudgetsRaw();
  }

  Future<List<Map<String, dynamic>>> getRecurrings() async {
    return await _apiService.fetchRecurringsRaw();
  }

  Future<void> addExpenseVoucher(ExpenseVoucher voucher) async {
    await _apiService.addExpenseVoucher(voucher);
  }

  Future<void> addStaffClaim(StaffClaim claim) async {
    await _apiService.addStaffClaim(claim);
  }

  Future<void> approveStaffClaim(String claimId) async {
    await _apiService.approveStaffClaim(claimId);
  }
}
