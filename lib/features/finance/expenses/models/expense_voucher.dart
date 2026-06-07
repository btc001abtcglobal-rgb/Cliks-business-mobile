class ExpenseVoucher {
  final String voucherNo;
  final String merchant;
  final String category;
  final String subcategory;
  final double totalPaid;
  final double gstPercentage; // e.g. 18.0
  final double itcClaimed;
  final String paymentMode;
  final String? refUpi;
  final DateTime date;

  ExpenseVoucher({
    required this.voucherNo,
    required this.merchant,
    required this.category,
    required this.subcategory,
    required this.totalPaid,
    required this.gstPercentage,
    required this.itcClaimed,
    required this.paymentMode,
    this.refUpi,
    required this.date,
  });

  factory ExpenseVoucher.fromJson(Map<String, dynamic> json) {
    final double total = double.tryParse(json['expense_amount']?.toString() ?? '') ?? 
                         double.tryParse(json['amount']?.toString() ?? '') ?? 
                         (json['totalPaid'] as num?)?.toDouble() ?? 0.0;
                         
    final double gstPct = double.tryParse(json['gst_percentage']?.toString() ?? '') ?? 
                          (json['gstPercentage'] as num?)?.toDouble() ?? 0.0;

    final double itcVal = double.tryParse(json['tax_amount']?.toString() ?? '') ?? 
                          double.tryParse(json['input_tax_credit']?.toString() ?? '') ?? 
                          (json['itcClaimed'] as num?)?.toDouble() ?? 
                          (total - (total / (1 + gstPct / 100)));

    return ExpenseVoucher(
      voucherNo: json['expense_number']?.toString() ?? json['voucherNo']?.toString() ?? '',
      merchant: json['payee_name']?.toString() ?? json['merchant']?.toString() ?? '',
      category: json['category_name']?.toString() ?? json['category']?.toString() ?? '',
      subcategory: json['subcategory']?.toString() ?? '',
      totalPaid: total,
      gstPercentage: gstPct,
      itcClaimed: itcVal,
      paymentMode: json['payment_mode']?.toString() ?? json['paymentMode']?.toString() ?? 'UPI',
      refUpi: json['transaction_reference']?.toString() ?? json['refUpi']?.toString(),
      date: json['expense_date'] != null 
          ? (DateTime.tryParse(json['expense_date'].toString()) ?? DateTime.now())
          : (json['date'] != null ? (DateTime.tryParse(json['date'].toString()) ?? DateTime.now()) : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'voucherNo': voucherNo,
      'merchant': merchant,
      'category': category,
      'subcategory': subcategory,
      'totalPaid': totalPaid,
      'gstPercentage': gstPercentage,
      'itcClaimed': itcClaimed,
      'paymentMode': paymentMode,
      'refUpi': refUpi,
      'date': date.toIso8601String(),
    };
  }
}
