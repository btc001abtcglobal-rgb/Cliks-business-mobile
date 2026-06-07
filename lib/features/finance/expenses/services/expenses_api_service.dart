import 'package:btc_business/core/services/api_service.dart';
import '../models/expense_voucher.dart';
import '../models/staff_claim.dart';

class ExpensesApiService {
  final ApiService _apiService = ApiService();

  Future<Map<String, List<Map<String, dynamic>>>> fetchExpensesDataRaw() async {
    List<Map<String, dynamic>> vouchers = [];
    List<Map<String, dynamic>> claims = [];

    // 1. Fetch live standard expense vouchers from /expenses
    try {
      final res = await _apiService.get('/expenses');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        vouchers = list.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (_) {
      // Empty list on exception
    }

    // 2. Fetch live employee claims from /expenses/reimbursements
    try {
      final res = await _apiService.get('/expenses/reimbursements');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        claims = list.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (_) {
      // Empty list on exception
    }

    return {
      "vouchers": vouchers,
      "claims": claims,
    };
  }

  Future<List<Map<String, dynamic>>> fetchBudgetsRaw() async {
    try {
      final res = await _apiService.get('/expenses/budgets');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchRecurringsRaw() async {
    try {
      final res = await _apiService.get('/expenses/recurring');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> addExpenseVoucher(ExpenseVoucher voucher) async {
    await _apiService.post(
      '/expenses',
      body: {
        'category_name': voucher.category,
        'subcategory': voucher.subcategory,
        'payee_name': voucher.merchant,
        'expense_amount': voucher.totalPaid,
        'gst_percentage': voucher.gstPercentage,
        'payment_mode': voucher.paymentMode,
        'transaction_reference': voucher.refUpi ?? '',
      },
    );
  }

  Future<void> addStaffClaim(StaffClaim claim) async {
    await _apiService.post(
      '/expenses/reimburse',
      body: {
        'employee_name': claim.employeeName,
        'travel_expense': claim.description,
        'claim_amount': claim.amount,
      },
    );
  }

  Future<void> approveStaffClaim(String claimId) async {
    await _apiService.post('/expenses/$claimId/approve');
  }
}
