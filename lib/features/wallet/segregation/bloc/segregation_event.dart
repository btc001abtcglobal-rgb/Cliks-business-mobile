import '../models/split_strategy.dart';

abstract class SegregationEvent {}

class LoadSegregationStrategies extends SegregationEvent {}

class CreateSegregationStrategy extends SegregationEvent {
  final SplitStrategy strategy;
  CreateSegregationStrategy(this.strategy);
}

class DeleteSegregationStrategy extends SegregationEvent {
  final dynamic id;
  DeleteSegregationStrategy(this.id);
}
