import 'purchase_item.dart';

class PurchaseDoc {
  final String id; // PO-9975, BILL-2989, RET-2206
  final String supplierName;
  final String gstin;
  final String billingAddress;
  final String phone;
  final String taxMode;
  final DateTime purchaseDate;
  final DateTime dueDate;
  final String warehouse;
  final List<PurchaseItem> items;
  final String paymentMode; // Cash, UPI, Bank, Credit
  final double extraAmount; // Advance Payment (PO), Paid Amount (Bill), or Reason (Return)
  final String docType; // 'PO', 'Bill', 'Return'
  final String status; // Completed, Pending, Draft
  final double grandTotal;

  PurchaseDoc({
    required this.id,
    required this.supplierName,
    required this.gstin,
    required this.billingAddress,
    required this.phone,
    required this.taxMode,
    required this.purchaseDate,
    required this.dueDate,
    required this.warehouse,
    required this.items,
    required this.paymentMode,
    required this.extraAmount,
    required this.docType,
    required this.status,
    required this.grandTotal,
  });

  factory PurchaseDoc.fromJson(Map<String, dynamic> json) {
    return PurchaseDoc(
      id: (json['purchase_number'] ?? json['id']) as String? ?? '',
      supplierName: (json['supplier_name'] ?? json['supplierName']) as String? ?? '',
      gstin: (json['supplier_gstin'] ?? json['gstin']) as String? ?? '',
      billingAddress: (json['billing_address'] ?? json['billingAddress']) as String? ?? '',
      phone: (json['contact_number'] ?? json['phone']) as String? ?? '',
      taxMode: (json['purchase_type'] ?? json['taxMode']) as String? ?? 'GST Tax Registered',
      purchaseDate: json['purchase_date'] != null ? DateTime.parse(json['purchase_date'] as String) : (json['purchaseDate'] != null ? DateTime.parse(json['purchaseDate'] as String) : DateTime.now()),
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date'] as String) : (json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : DateTime.now()),
      warehouse: (json['warehouse_id'] ?? json['warehouse']) as String? ?? 'Main Godown',
      items: (json['items'] as List?)?.map((x) => PurchaseItem.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      paymentMode: (json['payment_mode'] ?? json['paymentMode']) as String? ?? 'Cash',
      extraAmount: double.tryParse(json['advance_amount']?.toString() ?? '') ?? 
                   double.tryParse(json['extraAmount']?.toString() ?? '') ?? 0.0,
      docType: (json['doc_type'] ?? json['docType']) as String? ?? 'PO',
      status: json['status'] as String? ?? 'Completed',
      grandTotal: double.tryParse(json['grand_total']?.toString() ?? '') ?? 
                  double.tryParse(json['grandTotal']?.toString() ?? '') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supplierName': supplierName,
      'gstin': gstin,
      'billingAddress': billingAddress,
      'phone': phone,
      'taxMode': taxMode,
      'purchaseDate': purchaseDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'warehouse': warehouse,
      'items': items.map((x) => x.toJson()).toList(),
      'paymentMode': paymentMode,
      'extraAmount': extraAmount,
      'docType': docType,
      'status': status,
      'grandTotal': grandTotal,
    };
  }
}
