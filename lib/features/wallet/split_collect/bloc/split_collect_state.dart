import '../models/split_partner.dart';
import '../models/split_expense.dart';

abstract class SplitCollectState {}

class SplitCollectInitial extends SplitCollectState {}

class SplitCollectLoading extends SplitCollectState {}

class SplitCollectLoaded extends SplitCollectState {
  final List<SplitPartner> partners;
  final List<SplitExpense> expenses;

  SplitCollectLoaded({
    required this.partners,
    required this.expenses,
  });
}

class SplitCollectError extends SplitCollectState {
  final String message;
  SplitCollectError(this.message);
}
