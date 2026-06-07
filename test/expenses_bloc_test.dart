import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/features/finance/expenses/bloc/expenses_bloc.dart';
import 'package:btc_business/features/finance/expenses/bloc/expenses_event.dart';
import 'package:btc_business/features/finance/expenses/bloc/expenses_state.dart';
import 'package:btc_business/features/finance/expenses/models/expense_voucher.dart';
import 'package:btc_business/features/finance/expenses/models/staff_claim.dart';
import 'package:btc_business/features/finance/expenses/repository/expenses_repository.dart';

class MockExpensesRepository extends ExpensesRepository {
  final List<ExpenseVoucher> mockVouchers;
  final List<StaffClaim> mockClaims;
  final bool shouldFail;

  MockExpensesRepository({
    List<ExpenseVoucher> mockVouchers = const [],
    List<StaffClaim> mockClaims = const [],
    this.shouldFail = false,
  })  : mockVouchers = List.from(mockVouchers),
        mockClaims = List.from(mockClaims);

  @override
  Future<Map<String, dynamic>> getExpensesData() async {
    if (shouldFail) {
      throw Exception("Operational ledger DB timeout");
    }
    return {
      "vouchers": mockVouchers,
      "claims": mockClaims,
    };
  }

  @override
  Future<List<Map<String, dynamic>>> getBudgets() async {
    if (shouldFail) {
      throw Exception("Operational ledger DB timeout");
    }
    return [];
  }

  @override
  Future<List<Map<String, dynamic>>> getRecurrings() async {
    if (shouldFail) {
      throw Exception("Operational ledger DB timeout");
    }
    return [];
  }

  @override
  Future<void> addExpenseVoucher(ExpenseVoucher voucher) async {
    if (shouldFail) {
      throw Exception("Operational ledger DB timeout");
    }
    mockVouchers.insert(0, voucher);
  }

  @override
  Future<void> addStaffClaim(StaffClaim claim) async {
    if (shouldFail) {
      throw Exception("Operational ledger DB timeout");
    }
    mockClaims.insert(0, claim);
  }

  @override
  Future<void> approveStaffClaim(String claimId) async {
    if (shouldFail) {
      throw Exception("Operational ledger DB timeout");
    }
    final index = mockClaims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      mockClaims[index] = StaffClaim(
        id: mockClaims[index].id,
        employeeName: mockClaims[index].employeeName,
        description: mockClaims[index].description,
        amount: mockClaims[index].amount,
        isApproved: true,
        date: mockClaims[index].date,
      );
    }
  }
}

void main() {
  group('ExpensesBloc Unit Tests', () {
    late List<ExpenseVoucher> mockVouchersList;
    late List<StaffClaim> mockClaimsList;

    setUp(() {
      mockVouchersList = [
        ExpenseVoucher(
          voucherNo: "EXP-9821",
          merchant: "Prime Properties Ltd",
          category: "Rent (Operational)",
          subcategory: "Office space rent",
          totalPaid: 200000.0,
          gstPercentage: 18.0,
          itcClaimed: 30508.47,
          paymentMode: "Bank Transfer",
          date: DateTime.now(),
        ),
      ];

      mockClaimsList = [
        StaffClaim(
          id: "claim1",
          employeeName: "Karan Mehra (Inventory)",
          description: "Client Sample Box Dispatches logistics",
          amount: 4500.0,
          isApproved: false,
          date: DateTime.now(),
        ),
      ];
    });

    test('emits [ExpensesLoading, ExpensesLoaded] when LoadExpenses succeeds', () async {
      final mockRepo = MockExpensesRepository(mockVouchers: mockVouchersList, mockClaims: mockClaimsList);
      final bloc = ExpensesBloc(repository: mockRepo);

      expect(bloc.state, isA<ExpensesInitial>());

      final expectedStates = [
        isA<ExpensesLoading>(),
        isA<ExpensesLoaded>()
            .having((s) => s.vouchers.length, 'vouchers length', 1)
            .having((s) => s.claims.length, 'claims length', 1),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadExpenses());
    });

    test('emits [ExpensesLoading, ExpensesError] when LoadExpenses fails', () async {
      final mockRepo = MockExpensesRepository(shouldFail: true);
      final bloc = ExpensesBloc(repository: mockRepo);

      expect(bloc.state, isA<ExpensesInitial>());

      final expectedStates = [
        isA<ExpensesLoading>(),
        isA<ExpensesError>().having((s) => s.message, 'error message', contains("Operational ledger DB timeout")),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadExpenses());
    });

    test('emits [ExpensesLoading, ExpensesLoaded] with newly prepended voucher when AddExpenseVoucher is dispatched', () async {
      final mockRepo = MockExpensesRepository(mockVouchers: mockVouchersList, mockClaims: mockClaimsList);
      final bloc = ExpensesBloc(repository: mockRepo);

      bloc.add(LoadExpenses());
      await bloc.stream.firstWhere((state) => state is ExpensesLoaded);

      final newVoucher = ExpenseVoucher(
        voucherNo: "EXP-9822",
        merchant: "Amazon Web Services",
        category: "SaaS & Cloud",
        subcategory: "AWS cloud instances",
        totalPaid: 140000.0,
        gstPercentage: 18.0,
        itcClaimed: 21355.93,
        paymentMode: "Corporate Card",
        date: DateTime.now(),
      );

      final expectedStates = [
        isA<ExpensesLoading>(),
        isA<ExpensesLoaded>()
            .having((s) => s.vouchers.length, 'vouchers length', 2)
            .having((s) => s.vouchers.first.voucherNo, 'first voucher no', "EXP-9822"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(AddExpenseVoucher(newVoucher));
    });

    test('emits [ExpensesLoading, ExpensesLoaded] with newly prepended claim when AddStaffClaim is dispatched', () async {
      final mockRepo = MockExpensesRepository(mockVouchers: mockVouchersList, mockClaims: mockClaimsList);
      final bloc = ExpensesBloc(repository: mockRepo);

      bloc.add(LoadExpenses());
      await bloc.stream.firstWhere((state) => state is ExpensesLoaded);

      final newClaim = StaffClaim(
        id: "claim2",
        employeeName: "Priya Sharma (Marketing)",
        description: "Stakeholder dinner catering",
        amount: 8200.0,
        isApproved: false,
        date: DateTime.now(),
      );

      final expectedStates = [
        isA<ExpensesLoading>(),
        isA<ExpensesLoaded>()
            .having((s) => s.claims.length, 'claims length', 2)
            .having((s) => s.claims.first.id, 'first claim id', "claim2"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(AddStaffClaim(newClaim));
    });

    test('emits [ExpensesLoading, ExpensesLoaded] with approved claim status when ApproveStaffClaim is dispatched', () async {
      final mockRepo = MockExpensesRepository(mockVouchers: mockVouchersList, mockClaims: mockClaimsList);
      final bloc = ExpensesBloc(repository: mockRepo);

      bloc.add(LoadExpenses());
      await bloc.stream.firstWhere((state) => state is ExpensesLoaded);

      final expectedStates = [
        isA<ExpensesLoading>(),
        isA<ExpensesLoaded>()
            .having((s) => s.claims.first.isApproved, 'claim is approved', true),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(ApproveStaffClaim("claim1"));
    });
  });
}
