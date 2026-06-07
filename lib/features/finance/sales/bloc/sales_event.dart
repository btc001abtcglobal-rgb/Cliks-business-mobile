import '../models/sales_invoice.dart';

abstract class SalesEvent {}

class LoadSalesInvoices extends SalesEvent {}

class AddSalesInvoice extends SalesEvent {
  final SalesInvoice invoice;
  AddSalesInvoice(this.invoice);
}

class DeleteSalesInvoice extends SalesEvent {
  final String invoiceNo;
  DeleteSalesInvoice(this.invoiceNo);
}

class ChangeActiveTemplate extends SalesEvent {
  final String templateName;
  ChangeActiveTemplate(this.templateName);
}
