class StaffClaim {
  final String id;
  final String employeeName;
  final String description;
  final double amount;
  bool isApproved;
  final DateTime date;

  StaffClaim({
    required this.id,
    required this.employeeName,
    required this.description,
    required this.amount,
    this.isApproved = false,
    required this.date,
  });

  factory StaffClaim.fromJson(Map<String, dynamic> json) {
    final status = json['reimbursement_status']?.toString() ?? '';
    final isApp = status.toLowerCase() == 'approved' || (json['isApproved'] as bool? ?? false);

    return StaffClaim(
      id: json['id']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? json['employeeName']?.toString() ?? '',
      description: json['travel_expense']?.toString() ?? json['description']?.toString() ?? 'General Reimbursement',
      amount: double.tryParse(json['claim_amount']?.toString() ?? '') ?? 
              double.tryParse(json['amount']?.toString() ?? '') ?? 
              (json['amount'] as num?)?.toDouble() ?? 0.0,
      isApproved: isApp,
      date: json['expense_date'] != null 
          ? (DateTime.tryParse(json['expense_date'].toString()) ?? DateTime.now())
          : (json['date'] != null ? (DateTime.tryParse(json['date'].toString()) ?? DateTime.now()) : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeName': employeeName,
      'description': description,
      'amount': amount,
      'isApproved': isApproved,
      'date': date.toIso8601String(),
    };
  }
}
