import '../models/financial_entry.dart';

abstract class GstEvent {}

class LoadGstEntries extends GstEvent {}

class AddGstEntry extends GstEvent {
  final FinancialEntry entry;
  AddGstEntry(this.entry);
}
