class CustomerModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String gstin;
  final String billingAddress;
  final String shippingAddress;
  final double outstandingBalance;
  int loyaltyPoints;
  final String status; // Active, Inactive

  CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.gstin,
    required this.billingAddress,
    required this.shippingAddress,
    required this.outstandingBalance,
    required this.loyaltyPoints,
    required this.status,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? json['phone_number'] as String? ?? '',
      email: json['email'] as String? ?? '',
      gstin: json['gstin'] as String? ?? '',
      billingAddress: json['billingAddress'] as String? ?? json['billing_address'] as String? ?? '',
      shippingAddress: json['shippingAddress'] as String? ?? json['shipping_address'] as String? ?? '',
      outstandingBalance: json['outstandingBalance'] is num
          ? (json['outstandingBalance'] as num).toDouble()
          : json['outstanding_balance'] is num
              ? (json['outstanding_balance'] as num).toDouble()
              : double.tryParse((json['outstandingBalance'] as String? ?? json['outstanding_balance'] as String? ?? '0').replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0,
      loyaltyPoints: json['loyaltyPoints'] is num
          ? (json['loyaltyPoints'] as num).toInt()
          : json['loyalty_points'] is num
              ? (json['loyalty_points'] as num).toInt()
              : int.tryParse(json['loyaltyPoints']?.toString() ?? json['loyalty_points']?.toString() ?? '0') ?? 0,
      status: json['status'] as String? ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'gstin': gstin,
      'billingAddress': billingAddress,
      'shippingAddress': shippingAddress,
      'outstandingBalance': outstandingBalance,
      'loyaltyPoints': loyaltyPoints,
      'status': status,
    };
  }
}
