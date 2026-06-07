import '../models/split_strategy.dart';

abstract class SegregationState {}

class SegregationInitial extends SegregationState {}

class SegregationLoading extends SegregationState {}

class SegregationLoaded extends SegregationState {
  final List<SplitStrategy> strategies;
  SegregationLoaded(this.strategies);
}

class SegregationError extends SegregationState {
  final String message;
  SegregationError(this.message);
}
