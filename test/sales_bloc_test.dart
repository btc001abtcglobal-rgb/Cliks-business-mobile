import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/features/finance/sales/bloc/sales_bloc.dart';
import 'package:btc_business/features/finance/sales/bloc/sales_event.dart';
import 'package:btc_business/features/finance/sales/bloc/sales_state.dart';
import 'package:btc_business/features/finance/sales/models/invoice_item.dart';
import 'package:btc_business/features/finance/sales/models/sales_invoice.dart';
import 'package:btc_business/features/finance/sales/repository/sales_repository.dart';

class MockSalesRepository extends SalesRepository {
  final List<SalesInvoice> mockInvoices;
  final bool shouldFail;

  MockSalesRepository({
    this.mockInvoices = const [],
    this.shouldFail = false,
  });

  @override
  Future<List<SalesInvoice>> getSalesInvoices() async {
    if (shouldFail) {
      throw Exception("Sales database connection timeout");
    }
    return mockInvoices;
  }

  @override
  Future<SalesInvoice?> createSalesInvoice(SalesInvoice invoice) async {
    if (shouldFail) return null;
    return invoice;
  }

  @override
  Future<bool> deleteSalesInvoice(int id) async {
    return !shouldFail;
  }
}

void main() {
  group('SalesBloc Unit Tests', () {
    late List<SalesInvoice> mockInvoicesList;

    setUp(() {
      mockInvoicesList = [
        SalesInvoice(
          invoiceNo: "INV-985320",
          clientName: "Selvaa",
          clientEmail: "selvaa@enterprise.com",
          clientGstin: "27AAAAA0000A1Z5",
          billingAddress: "42 Greenfield Way, Mumbai",
          shippingAddress: "42 Greenfield Way, Mumbai",
          items: [
            InvoiceItem(
              description: "Consulting Support",
              hsn: "998311",
              qty: 1,
              unit: "Pcs",
              price: 25000.0,
              discountPercent: 0.0,
              gstPercent: 18.0,
            )
          ],
          paymentMode: "UPI",
          paidAmount: 29500.0,
          dueAmount: 0.0,
          redeemedPoints: 0,
          dueDate: DateTime(2026, 6, 18),
          status: "Paid",
          totalAmount: 29500.0,
        )
      ];
    });

    test('emits [SalesLoading, SalesLoaded] when LoadSalesInvoices succeeds', () async {
      final mockRepo = MockSalesRepository(mockInvoices: mockInvoicesList);
      final bloc = SalesBloc(repository: mockRepo);

      expect(bloc.state, isA<SalesInitial>());

      final expectedStates = [
        isA<SalesLoading>(),
        isA<SalesLoaded>().having((s) => s.invoices.length, 'invoices count', 1),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadSalesInvoices());
    });

    test('emits [SalesLoading, SalesError] when LoadSalesInvoices fails', () async {
      final mockRepo = MockSalesRepository(shouldFail: true);
      final bloc = SalesBloc(repository: mockRepo);

      expect(bloc.state, isA<SalesInitial>());

      final expectedStates = [
        isA<SalesLoading>(),
        isA<SalesError>().having((s) => s.message, 'error message', contains("Sales database connection timeout")),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadSalesInvoices());
    });

    test('emits [SalesLoaded] with newly prepended invoice when AddSalesInvoice is dispatched', () async {
      final mockRepo = MockSalesRepository(mockInvoices: mockInvoicesList);
      final bloc = SalesBloc(repository: mockRepo);

      bloc.add(LoadSalesInvoices());
      await bloc.stream.firstWhere((state) => state is SalesLoaded);

      final newInvoice = SalesInvoice(
        invoiceNo: "INV-323726",
        clientName: "Rahul Sen",
        clientEmail: "rahul@sen.com",
        clientGstin: "27BBBBB1111A2Z5",
        billingAddress: "Sector V, Kolkata",
        shippingAddress: "Sector V, Kolkata",
        items: [
          InvoiceItem(
            description: "Consulting Support",
            hsn: "998311",
            qty: 1,
            unit: "Pcs",
            price: 50000.0,
            discountPercent: 5.0,
            gstPercent: 18.0,
          )
        ],
        paymentMode: "UPI",
        paidAmount: 56050.0,
        dueAmount: 0.0,
        redeemedPoints: 0,
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: "Paid",
        totalAmount: 56050.0,
      );

      final expectedStates = [
        isA<SalesLoaded>()
            .having((s) => s.invoices.length, 'invoices count', 2)
            .having((s) => s.invoices.first.invoiceNo, 'first invoice no', "INV-323726"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(AddSalesInvoice(newInvoice));
    });

    test('emits [SalesLoaded] with invoice removed when DeleteSalesInvoice is dispatched', () async {
      final mockRepo = MockSalesRepository(mockInvoices: mockInvoicesList);
      final bloc = SalesBloc(repository: mockRepo);

      bloc.add(LoadSalesInvoices());
      await bloc.stream.firstWhere((state) => state is SalesLoaded);

      final expectedStates = [
        isA<SalesLoaded>().having((s) => s.invoices.length, 'invoices count', 0),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(DeleteSalesInvoice("INV-985320"));
    });

    test('emits [SalesLoaded] with new activeTemplate when ChangeActiveTemplate is dispatched', () async {
      final mockRepo = MockSalesRepository(mockInvoices: mockInvoicesList);
      final bloc = SalesBloc(repository: mockRepo);

      bloc.add(LoadSalesInvoices());
      await bloc.stream.firstWhere((state) => state is SalesLoaded);

      final expectedStates = [
        isA<SalesLoaded>()
            .having((s) => s.activeTemplate, 'activeTemplate', "Thermal Receipt (POS)"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(ChangeActiveTemplate("Thermal Receipt (POS)"));
    });
  });
}
