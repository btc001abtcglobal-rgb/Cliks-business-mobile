import '../models/purchase_doc.dart';

abstract class PurchasesState {}

class PurchasesInitial extends PurchasesState {}

class PurchasesLoading extends PurchasesState {}

class PurchasesLoaded extends PurchasesState {
  final List<PurchaseDoc> documents;
  PurchasesLoaded(this.documents);
}

class PurchasesError extends PurchasesState {
  final String message;
  PurchasesError(this.message);
}
