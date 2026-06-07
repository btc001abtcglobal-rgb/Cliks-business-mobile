import '../models/expense_voucher.dart';
import '../models/staff_claim.dart';

abstract class ExpensesEvent {}

class LoadExpenses extends ExpensesEvent {}

class AddExpenseVoucher extends ExpensesEvent {
  final ExpenseVoucher voucher;
  AddExpenseVoucher(this.voucher);
}

class AddStaffClaim extends ExpensesEvent {
  final StaffClaim claim;
  AddStaffClaim(this.claim);
}

class ApproveStaffClaim extends ExpensesEvent {
  final String claimId;
  ApproveStaffClaim(this.claimId);
}
