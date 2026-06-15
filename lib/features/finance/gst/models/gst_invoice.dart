class GstInvoice {
  final String invoiceNo;
  final String invoiceType;
  final String placeOfSupply;
  final double taxableValue;
  final double gstPercentage;
  final double cgst;
  final double sgst;
  final double igst;
  final double totalGst;
  final String reverseCharge;
  final String status;
  final DateTime date;

  GstInvoice({
    required this.invoiceNo,
    required this.invoiceType,
    required this.placeOfSupply,
    required this.taxableValue,
    required this.gstPercentage,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.totalGst,
    required this.reverseCharge,
    required this.status,
    required this.date,
  });

  double get cgstSgst => cgst + sgst;

  factory GstInvoice.fromJson(Map<String, dynamic> json) {
    return GstInvoice(
      invoiceNo: json['invoice_number']?.toString() ?? json['invoiceNo']?.toString() ?? '',
      invoiceType: json['invoice_type']?.toString() ?? json['invoiceType']?.toString() ?? '',
      placeOfSupply: json['place_of_supply']?.toString() ?? json['placeOfSupply']?.toString() ?? '',
      taxableValue: double.tryParse(json['taxable_value']?.toString() ?? '') ?? 
                    (json['taxableValue'] as num?)?.toDouble() ?? 0.0,
      gstPercentage: double.tryParse(json['gst_percentage']?.toString() ?? '') ?? 
                     (json['gstPercentage'] as num?)?.toDouble() ?? 0.0,
      cgst: double.tryParse(json['cgst_amount']?.toString() ?? '') ?? 
            (json['cgst'] as num?)?.toDouble() ?? 0.0,
      sgst: double.tryParse(json['sgst_amount']?.toString() ?? '') ?? 
            (json['sgst'] as num?)?.toDouble() ?? 0.0,
      igst: double.tryParse(json['igst_amount']?.toString() ?? '') ?? 
            (json['igst'] as num?)?.toDouble() ?? 0.0,
      totalGst: double.tryParse(json['total_tax']?.toString() ?? '') ?? 
                double.tryParse(json['gst_amount']?.toString() ?? '') ??
                (json['totalGst'] as num?)?.toDouble() ?? 0.0,
      reverseCharge: json['reverse_charge']?.toString() ?? json['reverseCharge']?.toString() ?? 'No',
      status: json['status']?.toString() ?? json['status']?.toString() ?? 'Active',
      date: json['created_at'] != null 
          ? (DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now())
          : (json['date'] != null ? (DateTime.tryParse(json['date'].toString()) ?? DateTime.now()) : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoiceNo': invoiceNo,
      'invoiceType': invoiceType,
      'placeOfSupply': placeOfSupply,
      'taxableValue': taxableValue,
      'gstPercentage': gstPercentage,
      'cgst': cgst,
      'sgst': sgst,
      'igst': igst,
      'totalGst': totalGst,
      'reverseCharge': reverseCharge,
      'status': status,
      'date': date.toIso8601String(),
    };
  }
}
