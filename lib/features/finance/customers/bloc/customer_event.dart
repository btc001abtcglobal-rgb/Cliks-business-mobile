import '../models/customer_model.dart';

abstract class CustomerEvent {}

class LoadCustomers extends CustomerEvent {}

class AddCustomer extends CustomerEvent {
  final CustomerModel customer;
  AddCustomer(this.customer);
}
