import 'invoice_item.dart';

class SalesInvoice {
  final int? id;
  final String invoiceNo;
  final String clientName;
  final String clientEmail;
  final String clientGstin;
  final String billingAddress;
  final String shippingAddress;
  final List<InvoiceItem> items;
  final String paymentMode;
  final double paidAmount;
  final double dueAmount;
  final int redeemedPoints;
  final DateTime dueDate;
  final String status; // Paid, Unpaid, Draft
  final double totalAmount;

  SalesInvoice({
    this.id,
    required this.invoiceNo,
    required this.clientName,
    required this.clientEmail,
    required this.clientGstin,
    required this.billingAddress,
    required this.shippingAddress,
    required this.items,
    required this.paymentMode,
    required this.paidAmount,
    required this.dueAmount,
    required this.redeemedPoints,
    required this.dueDate,
    required this.status,
    required this.totalAmount,
  });

  factory SalesInvoice.fromJson(Map<String, dynamic> json) {
    return SalesInvoice(
      id: json['id'] as int?,
      invoiceNo: json['invoice_number']?.toString() ?? json['invoiceNo']?.toString() ?? '',
      clientName: json['client_name']?.toString() ?? json['clientName']?.toString() ?? '',
      clientEmail: json['client_email']?.toString() ?? json['clientEmail']?.toString() ?? '',
      clientGstin: json['client_gstin']?.toString() ?? json['clientGstin']?.toString() ?? '',
      billingAddress: json['billing_address']?.toString() ?? json['billingAddress']?.toString() ?? '',
      shippingAddress: json['shipping_address']?.toString() ?? json['shippingAddress']?.toString() ?? '',
      items: (json['items'] as List?)?.map((x) => InvoiceItem.fromJson(Map<String, dynamic>.from(x))).toList() ?? [],
      paymentMode: json['payment_mode']?.toString() ?? json['paymentMode']?.toString() ?? 'Cash',
      paidAmount: double.tryParse(json['paid_amount']?.toString() ?? '') ?? 
                  (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      dueAmount: double.tryParse(json['due_amount']?.toString() ?? '') ?? 
                 (json['dueAmount'] as num?)?.toDouble() ?? 0.0,
      redeemedPoints: json['redeemed_points'] as int? ?? json['redeemedPoints'] as int? ?? 0,
      dueDate: json['due_date'] != null 
          ? (DateTime.tryParse(json['due_date'].toString()) ?? DateTime.now())
          : (json['dueDate'] != null ? (DateTime.tryParse(json['dueDate'].toString()) ?? DateTime.now()) : DateTime.now()),
      status: json['status']?.toString() ?? json['status']?.toString() ?? 'Unpaid',
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? '') ?? 
                   (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNo': invoiceNo,
      'clientName': clientName,
      'clientEmail': clientEmail,
      'clientGstin': clientGstin,
      'billingAddress': billingAddress,
      'shippingAddress': shippingAddress,
      'items': items.map((x) => x.toJson()).toList(),
      'paymentMode': paymentMode,
      'paidAmount': paidAmount,
      'dueAmount': dueAmount,
      'redeemedPoints': redeemedPoints,
      'dueDate': dueDate.toIso8601String(),
      'status': status,
      'totalAmount': totalAmount,
    };
  }
}
