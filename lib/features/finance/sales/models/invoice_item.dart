class InvoiceItem {
  String description;
  String hsn;
  int qty;
  String unit;
  double price;
  double discountPercent;
  double gstPercent;

  InvoiceItem({
    required this.description,
    required this.hsn,
    required this.qty,
    required this.unit,
    required this.price,
    required this.discountPercent,
    required this.gstPercent,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      description: json['description']?.toString() ?? '',
      hsn: json['hsn']?.toString() ?? '',
      qty: int.tryParse(json['qty']?.toString() ?? '') ?? (json['qty'] as int?) ?? 1,
      unit: json['unit']?.toString() ?? 'Pcs',
      price: double.tryParse(json['price']?.toString() ?? '') ?? 
             (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercent: double.tryParse(json['discount_percent']?.toString() ?? '') ?? 
                       double.tryParse(json['discountPercent']?.toString() ?? '') ?? 
                       (json['discountPercent'] as num?)?.toDouble() ?? 0.0,
      gstPercent: double.tryParse(json['gst_percent']?.toString() ?? '') ?? 
                  double.tryParse(json['gstPercent']?.toString() ?? '') ?? 
                  (json['gstPercent'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'hsn': hsn,
      'qty': qty,
      'unit': unit,
      'price': price,
      'discount_percent': discountPercent,
      'gst_percent': gstPercent,
    };
  }
}
