import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/features/finance/suppliers/bloc/suppliers_bloc.dart';
import 'package:btc_business/features/finance/suppliers/bloc/suppliers_event.dart';
import 'package:btc_business/features/finance/suppliers/bloc/suppliers_state.dart';
import 'package:btc_business/features/finance/suppliers/models/supplier_item.dart';
import 'package:btc_business/features/finance/suppliers/repository/suppliers_repository.dart';

class MockSuppliersRepository extends SuppliersRepository {
  final List<SupplierItem> mockSuppliers;
  final bool shouldFail;

  MockSuppliersRepository({
    this.mockSuppliers = const [],
    this.shouldFail = false,
  });

  @override
  Future<List<SupplierItem>> getSuppliers() async {
    if (shouldFail) {
      throw Exception("Supplier Master database connection timeout");
    }
    return mockSuppliers;
  }
}

void main() {
  group('SuppliersBloc Unit Tests', () {
    late List<SupplierItem> mockSuppliersList;

    setUp(() {
      mockSuppliersList = [
        SupplierItem(
          code: "SUP-0853",
          businessName: "TechCorp India Pvt Ltd",
          contactPerson: "Harish Mehta",
          supplierType: "Local Supplier",
          mobile: "+91 99881 23456",
          altPhone: "+91 22 2456 7890",
          email: "procurement@techcorp.in",
          website: "www.techcorp.in",
          gstin: "27AAAAA1111A1Z1",
          pan: "ABCDE1234F",
          taxRegistration: "Registered Business",
          stateOfSupply: "Maharashtra",
          billingAddress: "401-404, Tech Park, Bandra Kurla Complex",
          shippingAddress: "Main Warehouse, Bhiwandi",
          city: "Mumbai",
          pincode: "400051",
          openingBalance: 75000.0,
          creditLimit: 200000.0,
          paymentTerms: "Net 30",
          status: "Active",
        ),
      ];
    });

    test('emits [SuppliersLoading, SuppliersLoaded] when LoadSuppliers succeeds', () async {
      final mockRepo = MockSuppliersRepository(mockSuppliers: mockSuppliersList);
      final bloc = SuppliersBloc(repository: mockRepo);

      expect(bloc.state, isA<SuppliersInitial>());

      final expectedStates = [
        isA<SuppliersLoading>(),
        isA<SuppliersLoaded>().having((s) => s.suppliers.length, 'suppliers count', 1),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadSuppliers());
    });

    test('emits [SuppliersLoading, SuppliersError] when LoadSuppliers fails', () async {
      final mockRepo = MockSuppliersRepository(shouldFail: true);
      final bloc = SuppliersBloc(repository: mockRepo);

      expect(bloc.state, isA<SuppliersInitial>());

      final expectedStates = [
        isA<SuppliersLoading>(),
        isA<SuppliersError>().having((s) => s.message, 'error message', contains("Supplier Master database connection timeout")),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadSuppliers());
    });

    test('emits [SuppliersLoaded] with newly prepended supplier when AddSupplier is dispatched', () async {
      final mockRepo = MockSuppliersRepository(mockSuppliers: mockSuppliersList);
      final bloc = SuppliersBloc(repository: mockRepo);

      bloc.add(LoadSuppliers());
      await bloc.stream.firstWhere((state) => state is SuppliersLoaded);

      final newSupplier = SupplierItem(
        code: "SUP-0854",
        businessName: "Global Logistics Ltd",
        contactPerson: "Rajesh Sharma",
        supplierType: "Interstate Supplier",
        mobile: "+91 88772 11022",
        altPhone: "",
        email: "accounts@globallogistics.com",
        website: "www.globallogistics.com",
        gstin: "29BBBBB2222B2Z2",
        pan: "FGHIJ5678K",
        taxRegistration: "Registered Business",
        stateOfSupply: "Karnataka",
        billingAddress: "52, Residency Road, Shanthala Nagar",
        shippingAddress: "State Hub, Whitefield",
        city: "Bengaluru",
        pincode: "560025",
        openingBalance: -15000.0,
        creditLimit: 500000.0,
        paymentTerms: "Net 15",
        status: "Active",
      );

      final expectedStates = [
        isA<SuppliersLoaded>()
            .having((s) => s.suppliers.length, 'suppliers count', 2)
            .having((s) => s.suppliers.first.code, 'first supplier code', "SUP-0854"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(AddSupplier(newSupplier));
    });

    test('emits [SuppliersLoaded] with toggled status when ToggleSupplierStatus is dispatched', () async {
      final mockRepo = MockSuppliersRepository(mockSuppliers: mockSuppliersList);
      final bloc = SuppliersBloc(repository: mockRepo);

      bloc.add(LoadSuppliers());
      await bloc.stream.firstWhere((state) => state is SuppliersLoaded);

      final expectedStates = [
        isA<SuppliersLoaded>()
            .having((s) => s.suppliers.first.status, 'status', "Inactive"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(ToggleSupplierStatus("SUP-0853"));
    });
  });
}
