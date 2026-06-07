import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/suppliers_repository.dart';
import '../models/supplier_item.dart';
import 'suppliers_event.dart';
import 'suppliers_state.dart';

class SuppliersBloc extends Bloc<SuppliersEvent, SuppliersState> {
  final SuppliersRepository _repository;
  final List<SupplierItem> _suppliers = [];

  SuppliersBloc({SuppliersRepository? repository})
      : _repository = repository ?? SuppliersRepository(),
        super(SuppliersInitial()) {
    on<LoadSuppliers>((event, emit) async {
      emit(SuppliersLoading());
      try {
        if (_suppliers.isEmpty) {
          final data = await _repository.getSuppliers();
          _suppliers.addAll(data);
        }
        emit(SuppliersLoaded(List.from(_suppliers)));
      } catch (e) {
        emit(SuppliersError(e.toString()));
      }
    });

    on<AddSupplier>((event, emit) async {
      try {
        await _repository.createSupplier(event.supplier);
        _suppliers.insert(0, event.supplier);
        emit(SuppliersLoaded(List.from(_suppliers)));
      } catch (e) {
        emit(SuppliersError(e.toString()));
      }
    });

    on<ToggleSupplierStatus>((event, emit) {
      final index = _suppliers.indexWhere((s) => s.code == event.code);
      if (index != -1) {
        final s = _suppliers[index];
        s.status = s.status == 'Active' ? 'Inactive' : 'Active';
      }
      emit(SuppliersLoaded(List.from(_suppliers)));
    });
  }
}
