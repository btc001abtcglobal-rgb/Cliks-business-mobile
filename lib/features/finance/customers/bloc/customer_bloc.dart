import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/customer_repository.dart';
import 'customer_event.dart';
import 'customer_state.dart';

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final CustomerRepository _repository;

  CustomerBloc({CustomerRepository? repository})
      : _repository = repository ?? CustomerRepository(),
        super(CustomerInitial()) {
    on<LoadCustomers>((event, emit) async {
      emit(CustomerLoading());
      try {
        final customers = await _repository.getCustomers();
        emit(CustomerLoaded(customers));
      } catch (e) {
        emit(CustomerError(e.toString()));
      }
    });

    on<AddCustomer>((event, emit) async {
      try {
        final success = await _repository.createCustomer(event.customer);
        if (success) {
          add(LoadCustomers());
        }
      } catch (e) {
        // Handle error
      }
    });
  }
}
