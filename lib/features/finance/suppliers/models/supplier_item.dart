class SupplierItem {
  final String code;
  final String businessName;
  final String contactPerson;
  final String supplierType;
  final String mobile;
  final String altPhone;
  final String email;
  final String website;
  final String gstin;
  final String pan;
  final String taxRegistration;
  final String stateOfSupply;
  final String billingAddress;
  final String shippingAddress;
  final String city;
  final String pincode;
  final double openingBalance;
  final double creditLimit;
  final String paymentTerms;
  String status; // 'Active' or 'Inactive'

  SupplierItem({
    required this.code,
    required this.businessName,
    required this.contactPerson,
    required this.supplierType,
    required this.mobile,
    required this.altPhone,
    required this.email,
    required this.website,
    required this.gstin,
    required this.pan,
    required this.taxRegistration,
    required this.stateOfSupply,
    required this.billingAddress,
    required this.shippingAddress,
    required this.city,
    required this.pincode,
    required this.openingBalance,
    required this.creditLimit,
    required this.paymentTerms,
    required this.status,
  });

  static double _parseDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) {
      return double.tryParse(val) ?? 0.0;
    }
    return 0.0;
  }

  factory SupplierItem.fromJson(Map<String, dynamic> json) {
    return SupplierItem(
      code: json['code'] as String? ?? '',
      businessName: (json['company'] ?? json['businessName'] ?? json['name']) as String? ?? '',
      contactPerson: (json['name'] ?? json['contactPerson']) as String? ?? '',
      supplierType: json['supplierType'] as String? ?? 'Local Supplier',
      mobile: (json['phone'] ?? json['mobile']) as String? ?? '',
      altPhone: json['altPhone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      website: json['website'] as String? ?? '',
      gstin: json['gstin'] as String? ?? '',
      pan: json['pan'] as String? ?? '',
      taxRegistration: json['taxRegistration'] as String? ?? 'Registered Business',
      stateOfSupply: json['stateOfSupply'] as String? ?? '',
      billingAddress: (json['billing_address'] ?? json['billingAddress']) as String? ?? '',
      shippingAddress: json['shippingAddress'] as String? ?? '',
      city: json['city'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      openingBalance: _parseDouble(json['outstanding_balance'] ?? json['openingBalance']),
      creditLimit: _parseDouble(json['creditLimit']),
      paymentTerms: json['paymentTerms'] as String? ?? 'Net 30',
      status: json['status'] as String? ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': contactPerson.isNotEmpty ? contactPerson : businessName,
      'company': businessName,
      'email': email,
      'phone': mobile,
      'gstin': gstin,
      'city': city,
      'outstanding_balance': openingBalance,
      'total_purchased': 0.0,
      'code': code,
      'supplierType': supplierType,
      'altPhone': altPhone,
      'website': website,
      'pan': pan,
      'taxRegistration': taxRegistration,
      'stateOfSupply': stateOfSupply,
      'billingAddress': billingAddress,
      'shippingAddress': shippingAddress,
      'pincode': pincode,
      'creditLimit': creditLimit,
      'paymentTerms': paymentTerms,
      'status': status,
    };
  }
}
