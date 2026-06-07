import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/split_collect_repository.dart';
import 'split_collect_event.dart';
import 'split_collect_state.dart';

class SplitCollectBloc extends Bloc<SplitCollectEvent, SplitCollectState> {
  final SplitCollectRepository _repository;

  SplitCollectBloc({SplitCollectRepository? repository})
      : _repository = repository ?? SplitCollectRepository(),
        super(SplitCollectInitial()) {
    on<LoadSplitCollectData>((event, emit) async {
      emit(SplitCollectLoading());
      try {
        final partners = await _repository.getSplitSummary();
        final expenses = await _repository.getSplitExpenses();
        emit(SplitCollectLoaded(partners: partners, expenses: expenses));
      } catch (e) {
        emit(SplitCollectError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<CreateSplitExpenseEvent>((event, emit) async {
      try {
        await _repository.createSplitExpense(
          title: event.title,
          totalAmount: event.totalAmount,
          date: event.date,
          splitType: event.splitType,
          paidBy: event.paidBy,
          participants: event.participants,
        );
        add(LoadSplitCollectData());
      } catch (e) {
        emit(SplitCollectError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<SettlePartnerEvent>((event, emit) async {
      try {
        await _repository.settleFriend(event.name);
        add(LoadSplitCollectData());
      } catch (e) {
        emit(SplitCollectError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<DeleteSplitExpenseEvent>((event, emit) async {
      try {
        await _repository.deleteSplitExpense(event.id);
        add(LoadSplitCollectData());
      } catch (e) {
        emit(SplitCollectError(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}
