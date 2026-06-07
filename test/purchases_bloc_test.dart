import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/features/finance/purchases/bloc/purchases_bloc.dart';
import 'package:btc_business/features/finance/purchases/bloc/purchases_event.dart';
import 'package:btc_business/features/finance/purchases/bloc/purchases_state.dart';
import 'package:btc_business/features/finance/purchases/models/purchase_item.dart';
import 'package:btc_business/features/finance/purchases/models/purchase_doc.dart';
import 'package:btc_business/features/finance/purchases/repository/purchases_repository.dart';

class MockPurchasesRepository extends PurchasesRepository {
  final List<PurchaseDoc> mockDocs;
  final bool shouldFail;

  MockPurchasesRepository({
    this.mockDocs = const [],
    this.shouldFail = false,
  });

  @override
  Future<List<PurchaseDoc>> getPurchases() async {
    if (shouldFail) {
      throw Exception("Procurement ledger database connection timeout");
    }
    return mockDocs;
  }
}

void main() {
  group('PurchasesBloc Unit Tests', () {
    late List<PurchaseDoc> mockDocsList;

    setUp(() {
      mockDocsList = [
        PurchaseDoc(
          id: "PO-9975",
          supplierName: "TechCorp Distributors",
          gstin: "27AAAAA1111A1Z1",
          billingAddress: "Supplier HQ Address",
          phone: "+91 9988123456",
          taxMode: "GST Tax Registered",
          purchaseDate: DateTime(2026, 5, 18),
          dueDate: DateTime(2026, 6, 18),
          warehouse: "Main Godown",
          items: [
            PurchaseItem(
              productName: "Dell Laptop",
              sku: "IPH-15",
              purchaseCost: 55000.0,
              qty: 5,
              discountPercent: 5.0,
              gstPercent: 18.0,
            )
          ],
          paymentMode: "Bank",
          extraAmount: 25000.0,
          docType: "PO",
          status: "Pending",
          grandTotal: 308275.0,
        ),
      ];
    });

    test('emits [PurchasesLoading, PurchasesLoaded] when LoadPurchases succeeds', () async {
      final mockRepo = MockPurchasesRepository(mockDocs: mockDocsList);
      final bloc = PurchasesBloc(repository: mockRepo);

      expect(bloc.state, isA<PurchasesInitial>());

      final expectedStates = [
        isA<PurchasesLoading>(),
        isA<PurchasesLoaded>().having((s) => s.documents.length, 'documents count', 1),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadPurchases());
    });

    test('emits [PurchasesLoading, PurchasesError] when LoadPurchases fails', () async {
      final mockRepo = MockPurchasesRepository(shouldFail: true);
      final bloc = PurchasesBloc(repository: mockRepo);

      expect(bloc.state, isA<PurchasesInitial>());

      final expectedStates = [
        isA<PurchasesLoading>(),
        isA<PurchasesError>().having((s) => s.message, 'error message', contains("Procurement ledger database connection timeout")),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadPurchases());
    });

    test('emits [PurchasesLoaded] with newly prepended document when AddPurchaseDoc is dispatched', () async {
      final mockRepo = MockPurchasesRepository(mockDocs: mockDocsList);
      final bloc = PurchasesBloc(repository: mockRepo);

      bloc.add(LoadPurchases());
      await bloc.stream.firstWhere((state) => state is PurchasesLoaded);

      final newDoc = PurchaseDoc(
        id: "BILL-2989",
        supplierName: "Global Logistics Hub",
        gstin: "29BBBBB2222B2Z2",
        billingAddress: "Karnataka Branch",
        phone: "+91 8877211022",
        taxMode: "GST Tax Registered",
        purchaseDate: DateTime(2026, 5, 15),
        dueDate: DateTime(2026, 5, 30),
        warehouse: "State Hub",
        items: [
          PurchaseItem(
            productName: "Packing Boxes",
            sku: "BOX-L",
            purchaseCost: 150.0,
            qty: 100,
            discountPercent: 0.0,
            gstPercent: 12.0,
          )
        ],
        paymentMode: "UPI",
        extraAmount: 16800.0,
        docType: "Bill",
        status: "Completed",
        grandTotal: 16800.0,
      );

      final expectedStates = [
        isA<PurchasesLoaded>()
            .having((s) => s.documents.length, 'documents count', 2)
            .having((s) => s.documents.first.id, 'first document id', "BILL-2989"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(AddPurchaseDoc(newDoc));
    });

    test('emits [PurchasesLoaded] with document removed when DeletePurchaseDoc is dispatched', () async {
      final mockRepo = MockPurchasesRepository(mockDocs: mockDocsList);
      final bloc = PurchasesBloc(repository: mockRepo);

      bloc.add(LoadPurchases());
      await bloc.stream.firstWhere((state) => state is PurchasesLoaded);

      final expectedStates = [
        isA<PurchasesLoaded>().having((s) => s.documents.length, 'documents count', 0),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(DeletePurchaseDoc("PO-9975"));
    });
  });
}
