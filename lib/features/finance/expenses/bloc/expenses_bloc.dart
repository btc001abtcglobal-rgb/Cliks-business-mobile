import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/expenses_repository.dart';
import '../models/expense_voucher.dart';
import '../models/staff_claim.dart';
import 'expenses_event.dart';
import 'expenses_state.dart';

class ExpensesBloc extends Bloc<ExpensesEvent, ExpensesState> {
  final ExpensesRepository _repository;
  final List<ExpenseVoucher> _vouchers = [];
  final List<StaffClaim> _claims = [];

  ExpensesBloc({ExpensesRepository? repository})
      : _repository = repository ?? ExpensesRepository(),
        super(ExpensesInitial()) {
        
    on<LoadExpenses>((event, emit) async {
      emit(ExpensesLoading());
      try {
        _vouchers.clear();
        _claims.clear();
        
        final data = await _repository.getExpensesData();
        _vouchers.addAll(data['vouchers'] as List<ExpenseVoucher>);
        _claims.addAll(data['claims'] as List<StaffClaim>);
        
        final budgets = await _repository.getBudgets();
        final recurrings = await _repository.getRecurrings();
        
        emit(ExpensesLoaded(
          List.from(_vouchers),
          List.from(_claims),
          budgets: budgets,
          recurrings: recurrings,
        ));
      } catch (e) {
        emit(ExpensesError(e.toString()));
      }
    });

    on<AddExpenseVoucher>((event, emit) async {
      try {
        await _repository.addExpenseVoucher(event.voucher);
        add(LoadExpenses());
      } catch (e) {
        emit(ExpensesError(e.toString()));
      }
    });

    on<AddStaffClaim>((event, emit) async {
      try {
        await _repository.addStaffClaim(event.claim);
        add(LoadExpenses());
      } catch (e) {
        emit(ExpensesError(e.toString()));
      }
    });

    on<ApproveStaffClaim>((event, emit) async {
      try {
        await _repository.approveStaffClaim(event.claimId);
        add(LoadExpenses());
      } catch (e) {
        emit(ExpensesError(e.toString()));
      }
    });
  }
}
