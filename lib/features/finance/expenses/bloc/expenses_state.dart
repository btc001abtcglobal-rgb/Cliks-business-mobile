import '../models/expense_voucher.dart';
import '../models/staff_claim.dart';

abstract class ExpensesState {}

class ExpensesInitial extends ExpensesState {}

class ExpensesLoading extends ExpensesState {}

class ExpensesLoaded extends ExpensesState {
  final List<ExpenseVoucher> vouchers;
  final List<StaffClaim> claims;
  final List<Map<String, dynamic>> budgets;
  final List<Map<String, dynamic>> recurrings;

  ExpensesLoaded(
    this.vouchers,
    this.claims, {
    this.budgets = const [],
    this.recurrings = const [],
  });
}

class ExpensesError extends ExpensesState {
  final String message;
  ExpensesError(this.message);
}
