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
      'bank_account_id': invoice.bankAccountId,
      'amount': invoice.totalAmount - invoice.items.fold(0.0, (sum, i) {
        final raw = i.price * i.qty;
        return sum + raw * (i.gstPercent / 100.0);
      }),
      'tax_amount': invoice.items.fold(0.0, (sum, i) {
        final raw = i.price * i.qty;
        final disc = raw * (i.discountPercent / 100.0);
        return sum + (raw - disc) * (i.gstPercent / 100.0);
      }),
      'invoice_type': 'GST',
      'tax_type': 'Exclusive',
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
