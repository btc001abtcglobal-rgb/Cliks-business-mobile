class PurchaseItem {
  String productName;
  String sku;
  double purchaseCost;
  int qty;
  double discountPercent;
  double gstPercent;

  PurchaseItem({
    required this.productName,
    required this.sku,
    required this.purchaseCost,
    required this.qty,
    required this.discountPercent,
    required this.gstPercent,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      productName: (json['product_name'] ?? json['productName']) as String? ?? '',
      sku: json['sku'] as String? ?? '',
      purchaseCost: double.tryParse(json['purchase_price']?.toString() ?? '') ?? 
                    double.tryParse(json['purchaseCost']?.toString() ?? '') ?? 0.0,
      qty: int.tryParse(json['quantity']?.toString() ?? '') ?? 
           int.tryParse(json['qty']?.toString() ?? '') ?? 1,
      discountPercent: double.tryParse(json['discount']?.toString() ?? '') ?? 
                       double.tryParse(json['discountPercent']?.toString() ?? '') ?? 0.0,
      gstPercent: double.tryParse(json['gst_percentage']?.toString() ?? '') ?? 
                  double.tryParse(json['gstPercent']?.toString() ?? '') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_name': productName,
      'sku': sku,
      'purchase_price': purchaseCost,
      'quantity': qty,
      'discount': discountPercent,
      'gst_percentage': gstPercent,
    };
  }
}
