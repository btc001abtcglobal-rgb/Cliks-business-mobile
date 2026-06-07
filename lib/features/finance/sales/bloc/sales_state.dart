import '../models/sales_invoice.dart';

abstract class SalesState {}

class SalesInitial extends SalesState {}

class SalesLoading extends SalesState {}

class SalesLoaded extends SalesState {
  final List<SalesInvoice> invoices;
  final String activeTemplate;

  SalesLoaded(this.invoices, {this.activeTemplate = 'Premium Corporate'});
}

class SalesError extends SalesState {
  final String message;
  SalesError(this.message);
}
