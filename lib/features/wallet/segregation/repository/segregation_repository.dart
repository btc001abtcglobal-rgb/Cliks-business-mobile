import '../models/split_strategy.dart';
import '../services/segregation_api_service.dart';

class SegregationRepository {
  final SegregationApiService _apiService;

  SegregationRepository({SegregationApiService? apiService})
      : _apiService = apiService ?? SegregationApiService();

  Future<List<SplitStrategy>> getStrategies() async {
    final raw = await _apiService.fetchStrategiesRaw();
    return raw.map((json) => SplitStrategy.fromJson(json)).toList();
  }

  Future<void> deleteStrategy(dynamic id) async {
    await _apiService.deleteStrategyRaw(id);
  }

  Future<void> createStrategy(SplitStrategy strategy) async {
    final body = {
      'name': strategy.name,
      'description': strategy.description,
      'rule_type': strategy.ruleType,
      'allocations': strategy.allocations.map((a) => a.toJson()).toList(),
    };
    await _apiService.createStrategyRaw(body);
  }
}
