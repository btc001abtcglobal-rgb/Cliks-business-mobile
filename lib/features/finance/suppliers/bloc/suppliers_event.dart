import '../models/supplier_item.dart';

abstract class SuppliersEvent {}

class LoadSuppliers extends SuppliersEvent {}

class AddSupplier extends SuppliersEvent {
  final SupplierItem supplier;
  AddSupplier(this.supplier);
}

class ToggleSupplierStatus extends SuppliersEvent {
  final String code;
  ToggleSupplierStatus(this.code);
}
