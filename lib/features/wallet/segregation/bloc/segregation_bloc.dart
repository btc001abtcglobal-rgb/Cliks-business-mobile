import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/segregation_repository.dart';
import 'segregation_event.dart';
import 'segregation_state.dart';

class SegregationBloc extends Bloc<SegregationEvent, SegregationState> {
  final SegregationRepository _repository;

  SegregationBloc({SegregationRepository? repository})
      : _repository = repository ?? SegregationRepository(),
        super(SegregationInitial()) {
    on<LoadSegregationStrategies>((event, emit) async {
      emit(SegregationLoading());
      try {
        final data = await _repository.getStrategies();
        emit(SegregationLoaded(data));
      } catch (e) {
        emit(SegregationError(e.toString().replaceAll('HttpException: ', '')));
      }
    });

    on<CreateSegregationStrategy>((event, emit) async {
      emit(SegregationLoading());
      try {
        await _repository.createStrategy(event.strategy);
        final data = await _repository.getStrategies();
        emit(SegregationLoaded(data));
      } catch (e) {
        emit(SegregationError(e.toString().replaceAll('HttpException: ', '')));
      }
    });

    on<DeleteSegregationStrategy>((event, emit) async {
      emit(SegregationLoading());
      try {
        await _repository.deleteStrategy(event.id);
        final data = await _repository.getStrategies();
        emit(SegregationLoaded(data));
      } catch (e) {
        emit(SegregationError(e.toString().replaceAll('HttpException: ', '')));
      }
    });
  }
}
