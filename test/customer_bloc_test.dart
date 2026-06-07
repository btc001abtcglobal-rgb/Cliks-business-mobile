import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/features/finance/customers/bloc/customer_bloc.dart';
import 'package:btc_business/features/finance/customers/bloc/customer_event.dart';
import 'package:btc_business/features/finance/customers/bloc/customer_state.dart';
import 'package:btc_business/features/finance/customers/models/customer_model.dart';
import 'package:btc_business/features/finance/customers/repository/customer_repository.dart';

class MockCustomerRepository extends CustomerRepository {
  final List<CustomerModel> mockData;
  final bool shouldFail;

  MockCustomerRepository({this.mockData = const [], this.shouldFail = false});

  @override
  Future<List<CustomerModel>> getCustomers() async {
    if (shouldFail) {
      throw Exception("Network connection timeout");
    }
    return mockData;
  }
}

void main() {
  group('CustomerBloc Unit Tests', () {
    late List<CustomerModel> mockCustomersList;

    setUp(() {
      mockCustomersList = [
        CustomerModel(
          id: "1",
          name: "Acme Corp",
          phone: "9876543210",
          email: "billing@acme.com",
          gstin: "07AAAAA1111A1Z1",
          billingAddress: "Address 1",
          shippingAddress: "Address 2",
          outstandingBalance: 120000.0,
          loyaltyPoints: 450,
          status: "Active",
        ),
      ];
    });

    test('emits [CustomerLoading, CustomerLoaded] when LoadCustomers succeeds', () async {
      final mockRepo = MockCustomerRepository(mockData: mockCustomersList);
      final bloc = CustomerBloc(repository: mockRepo);

      expect(bloc.state, isA<CustomerInitial>());

      final expectedStates = [
        isA<CustomerLoading>(),
        isA<CustomerLoaded>().having((s) => s.customers.length, 'length', 1),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadCustomers());
    });

    test('emits [CustomerLoading, CustomerError] when LoadCustomers fails', () async {
      final mockRepo = MockCustomerRepository(shouldFail: true);
      final bloc = CustomerBloc(repository: mockRepo);

      expect(bloc.state, isA<CustomerInitial>());

      final expectedStates = [
        isA<CustomerLoading>(),
        isA<CustomerError>().having((s) => s.message, 'error message', contains("Network connection timeout")),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadCustomers());
    });
  });
}
