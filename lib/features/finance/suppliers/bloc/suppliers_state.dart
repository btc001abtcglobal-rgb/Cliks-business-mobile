import '../models/supplier_item.dart';

abstract class SuppliersState {}

class SuppliersInitial extends SuppliersState {}

class SuppliersLoading extends SuppliersState {}

class SuppliersLoaded extends SuppliersState {
  final List<SupplierItem> suppliers;
  SuppliersLoaded(this.suppliers);
}

class SuppliersError extends SuppliersState {
  final String message;
  SuppliersError(this.message);
}
