import '../models/sales_invoice.dart';
import '../services/sales_api_service.dart';

class SalesRepository {
  final SalesApiService _apiService;

  SalesRepository({SalesApiService? apiService})
      : _apiService = apiService ?? SalesApiService();

  Future<List<SalesInvoice>> getSalesInvoices() async {
    final raw = await _apiService.fetchSalesInvoicesRaw();
    return raw.map((json) => SalesInvoice.fromJson(json)).toList();
  }

  Future<SalesInvoice?> createSalesInvoice(SalesInvoice invoice) async {
    final data = {
      'invoice_number': invoice.invoiceNo,
      'client_name': invoice.clientName,
      'client_email': invoice.clientEmail,
      'client_gstin': invoice.clientGstin,
      'billing_address': invoice.billingAddress,
      'shipping_address': invoice.shippingAddress,
      'payment_mode': invoice.paymentMode,
      'paid_amount': invoice.paidAmount,
      'due_amount': invoice.dueAmount,
      'due_date': invoice.dueDate.toIso8601String(),
      'status': invoice.status,
      'total_amount': invoice.totalAmount,
      'items': invoice.items.map((e) => e.toJson()).toList(),
    };
    final res = await _apiService.createSalesInvoice(data);
    if (res != null) {
      return SalesInvoice.fromJson(res);
    }
    return null;
  }

  Future<bool> deleteSalesInvoice(int id) async {
    return await _apiService.deleteSalesInvoice(id);
  }
}
