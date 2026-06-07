import '../models/financial_entry.dart';

abstract class GstState {}

class GstInitial extends GstState {}

class GstLoading extends GstState {}

class GstLoaded extends GstState {
  final List<FinancialEntry> entries;
  GstLoaded(this.entries);
}

class GstError extends GstState {
  final String message;
  GstError(this.message);
}
