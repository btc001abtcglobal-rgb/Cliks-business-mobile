import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/purchases_repository.dart';
import '../models/purchase_doc.dart';
import 'purchases_event.dart';
import 'purchases_state.dart';

class PurchasesBloc extends Bloc<PurchasesEvent, PurchasesState> {
  final PurchasesRepository _repository;
  final List<PurchaseDoc> _documents = [];

  PurchasesBloc({PurchasesRepository? repository})
      : _repository = repository ?? PurchasesRepository(),
        super(PurchasesInitial()) {
    on<LoadPurchases>((event, emit) async {
      emit(PurchasesLoading());
      try {
        if (_documents.isEmpty) {
          final data = await _repository.getPurchases();
          _documents.addAll(data);
        }
        emit(PurchasesLoaded(List.from(_documents)));
      } catch (e) {
        emit(PurchasesError(e.toString()));
      }
    });

    on<AddPurchaseDoc>((event, emit) async {
      try {
        await _repository.createPurchase(event.doc);
        _documents.insert(0, event.doc);
        emit(PurchasesLoaded(List.from(_documents)));
      } catch (e) {
        emit(PurchasesError(e.toString()));
      }
    });

    on<DeletePurchaseDoc>((event, emit) {
      _documents.removeWhere((doc) => doc.id == event.id);
      emit(PurchasesLoaded(List.from(_documents)));
    });
  }
}
