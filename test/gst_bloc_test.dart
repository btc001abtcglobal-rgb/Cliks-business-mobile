import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/features/finance/gst/bloc/gst_bloc.dart';
import 'package:btc_business/features/finance/gst/bloc/gst_event.dart';
import 'package:btc_business/features/finance/gst/bloc/gst_state.dart';
import 'package:btc_business/features/finance/gst/models/financial_entry.dart';
import 'package:btc_business/features/finance/gst/repository/gst_repository.dart';

class MockGstRepository extends GstRepository {
  final List<FinancialEntry> mockData;
  final bool shouldFail;

  MockGstRepository({required this.mockData, this.shouldFail = false});

  @override
  Future<List<FinancialEntry>> getFinancialEntries() async {
    if (shouldFail) {
      throw Exception("Compliance verification server offline");
    }
    return mockData;
  }

  @override
  Future<void> addFinancialEntry(FinancialEntry entry) async {
    if (shouldFail) {
      throw Exception("Failed to write compliance records");
    }
    mockData.insert(0, entry);
  }
}

void main() {
  group('GstBloc Unit Tests', () {
    late List<FinancialEntry> mockEntriesList;

    setUp(() {
      mockEntriesList = [
        FinancialEntry(
          id: "e1",
          narrative: "Consulting Fee - Acme Corp",
          amount: 850000.0,
          type: "income",
          date: DateTime.now(),
          category: "Sales Revenue",
          accountMode: "Bank Account (HDFC)",
        ),
      ];
    });

    test('emits [GstLoading, GstLoaded] when LoadGstEntries succeeds', () async {
      final mockRepo = MockGstRepository(mockData: mockEntriesList);
      final bloc = GstBloc(repository: mockRepo);

      expect(bloc.state, isA<GstInitial>());

      final expectedStates = [
        isA<GstLoading>(),
        isA<GstLoaded>().having((s) => s.entries.length, 'length', 1),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadGstEntries());
    });

    test('emits [GstLoading, GstError] when LoadGstEntries fails', () async {
      final mockRepo = MockGstRepository(mockData: [], shouldFail: true);
      final bloc = GstBloc(repository: mockRepo);

      expect(bloc.state, isA<GstInitial>());

      final expectedStates = [
        isA<GstLoading>(),
        isA<GstError>().having((s) => s.message, 'error message', contains("Compliance verification server offline")),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadGstEntries());
    });

    test('emits [GstLoading, GstLoaded] with newly prepended entry when AddGstEntry is dispatched', () async {
      final mockRepo = MockGstRepository(mockData: mockEntriesList);
      final bloc = GstBloc(repository: mockRepo);

      // Preload entries first
      bloc.add(LoadGstEntries());
      await bloc.stream.firstWhere((state) => state is GstLoaded);

      final newEntry = FinancialEntry(
        id: "e2",
        narrative: "AWS Cloud Infrastructure Billing",
        amount: 140000.0,
        type: "expense",
        date: DateTime.now(),
        category: "Software SaaS",
        accountMode: "Credit Card (Corporate)",
      );

      final expectedStates = [
        isA<GstLoading>(),
        isA<GstLoaded>()
            .having((s) => s.entries.length, 'length', 2)
            .having((s) => s.entries.first.id, 'first id', "e2"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(AddGstEntry(newEntry));
    });
  });
}

