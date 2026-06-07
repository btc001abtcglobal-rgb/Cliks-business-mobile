import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/features/wallet/segregation/bloc/segregation_bloc.dart';
import 'package:btc_business/features/wallet/segregation/bloc/segregation_event.dart';
import 'package:btc_business/features/wallet/segregation/bloc/segregation_state.dart';
import 'package:btc_business/features/wallet/segregation/models/allocation_item.dart';
import 'package:btc_business/features/wallet/segregation/models/split_strategy.dart';
import 'package:btc_business/features/wallet/segregation/repository/segregation_repository.dart';

class MockSegregationRepository extends SegregationRepository {
  final List<SplitStrategy> mockStrategies;
  final bool shouldFail;

  MockSegregationRepository({
    this.mockStrategies = const [],
    this.shouldFail = false,
  });

  @override
  Future<List<SplitStrategy>> getStrategies() async {
    if (shouldFail) {
      throw Exception("Backend server database unreachable");
    }
    return mockStrategies;
  }

  @override
  Future<void> createStrategy(SplitStrategy strategy) async {
    if (shouldFail) {
      throw Exception("Failed to write split policy");
    }
    mockStrategies.insert(0, strategy);
  }

  @override
  Future<void> deleteStrategy(dynamic id) async {
    if (shouldFail) {
      throw Exception("Failed to delete split policy");
    }
    mockStrategies.removeWhere((strat) => strat.id == id);
  }
}

void main() {
  group('SegregationBloc Unit Tests', () {
    late List<SplitStrategy> mockStrategiesList;

    setUp(() {
      mockStrategiesList = [
        SplitStrategy(
          id: "strat-1",
          name: "Standard Split Ratios",
          description: "Default operations and tax segregation rules",
          ruleType: "percentage",
          allocations: [
            AllocationItem(label: "Operations", percentage: 60, notes: "Ops Wallet"),
            AllocationItem(label: "Tax Reserve", percentage: 40, notes: "Taxes Wallet"),
          ],
        )
      ];
    });

    test('emits [SegregationLoading, SegregationLoaded] when LoadSegregationStrategies succeeds', () async {
      final mockRepo = MockSegregationRepository(mockStrategies: mockStrategiesList);
      final bloc = SegregationBloc(repository: mockRepo);

      expect(bloc.state, isA<SegregationInitial>());

      final expectedStates = [
        isA<SegregationLoading>(),
        isA<SegregationLoaded>().having((s) => s.strategies.length, 'strategies count', 1),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadSegregationStrategies());
    });

    test('emits [SegregationLoading, SegregationError] when LoadSegregationStrategies fails', () async {
      final mockRepo = MockSegregationRepository(shouldFail: true);
      final bloc = SegregationBloc(repository: mockRepo);

      expect(bloc.state, isA<SegregationInitial>());

      final expectedStates = [
        isA<SegregationLoading>(),
        isA<SegregationError>().having((s) => s.message, 'error message', contains("Backend server database unreachable")),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(LoadSegregationStrategies());
    });

    test('emits [SegregationLoading, SegregationLoaded] with newly prepended strategy when CreateSegregationStrategy is dispatched', () async {
      final mockRepo = MockSegregationRepository(mockStrategies: mockStrategiesList);
      final bloc = SegregationBloc(repository: mockRepo);

      final newStrategy = SplitStrategy(
        id: "strat-2",
        name: "Growth Splitting",
        description: "Expansion reserves and hiring split ratios",
        ruleType: "percentage",
        allocations: [
          AllocationItem(label: "Growth", percentage: 50, notes: "Growth Wallet"),
          AllocationItem(label: "Operations", percentage: 50, notes: "Ops Wallet"),
        ],
      );

      final expectedStates = [
        isA<SegregationLoading>(),
        isA<SegregationLoaded>()
            .having((s) => s.strategies.length, 'strategies count', 2)
            .having((s) => s.strategies.first.name, 'first strategy name', "Growth Splitting"),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(CreateSegregationStrategy(newStrategy));
    });

    test('emits [SegregationLoading, SegregationLoaded] with strategy removed when DeleteSegregationStrategy is dispatched', () async {
      final mockRepo = MockSegregationRepository(mockStrategies: mockStrategiesList);
      final bloc = SegregationBloc(repository: mockRepo);

      final expectedStates = [
        isA<SegregationLoading>(),
        isA<SegregationLoaded>().having((s) => s.strategies.length, 'strategies count', 0),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(DeleteSegregationStrategy("strat-1"));
    });
  });
}
