import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/planned_payment_repository.dart';
import 'planned_payment_event.dart';
import 'planned_payment_state.dart';

class PlannedPaymentBloc extends Bloc<PlannedPaymentEvent, PlannedPaymentState> {
  final PlannedPaymentRepository _repository;

  PlannedPaymentBloc({PlannedPaymentRepository? repository})
      : _repository = repository ?? PlannedPaymentRepository(),
        super(PlannedPaymentInitial()) {
    on<LoadPlannedPayments>((event, emit) async {
      emit(PlannedPaymentLoading());
      try {
        final payments = await _repository.getPayments();
        final people = await _repository.getPeopleList();
        emit(PlannedPaymentLoaded(payments: payments, people: people));
      } catch (e) {
        emit(PlannedPaymentError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<CreatePlannedPayment>((event, emit) async {
      try {
        await _repository.createPayment(
          name: event.name,
          amount: event.amount,
          dueDate: event.dueDate,
          type: event.type,
          category: event.category,
          personId: event.personId,
          description: event.description,
        );
        add(LoadPlannedPayments());
      } catch (e) {
        emit(PlannedPaymentError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<MarkPlannedPaymentPaid>((event, emit) async {
      try {
        await _repository.markPaid(event.id);
        add(LoadPlannedPayments());
      } catch (e) {
        emit(PlannedPaymentError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<DeletePlannedPayment>((event, emit) async {
      try {
        await _repository.deletePayment(event.id);
        add(LoadPlannedPayments());
      } catch (e) {
        emit(PlannedPaymentError(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}
