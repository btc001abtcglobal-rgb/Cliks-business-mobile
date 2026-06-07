import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/gst_repository.dart';
import '../models/financial_entry.dart';
import 'gst_event.dart';
import 'gst_state.dart';

class GstBloc extends Bloc<GstEvent, GstState> {
  final GstRepository _repository;
  final List<FinancialEntry> _entries = [];

  GstBloc({GstRepository? repository})
      : _repository = repository ?? GstRepository(),
        super(GstInitial()) {
    on<LoadGstEntries>((event, emit) async {
      emit(GstLoading());
      try {
        _entries.clear(); // Clear existing to load fresh live entries
        final fetched = await _repository.getFinancialEntries();
        _entries.addAll(fetched);
        emit(GstLoaded(List.from(_entries)));
      } catch (e) {
        emit(GstError(e.toString()));
      }
    });

    on<AddGstEntry>((event, emit) async {
      try {
        await _repository.addFinancialEntry(event.entry);
        add(LoadGstEntries());
      } catch (e) {
        emit(GstError(e.toString()));
      }
    });
  }
}
