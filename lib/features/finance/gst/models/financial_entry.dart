class FinancialEntry {
  final String id;
  final String narrative;
  final double amount;
  final String type; // 'income' or 'expense'
  final DateTime date;
  final String category;
  final String accountMode;

  FinancialEntry({
    required this.id,
    required this.narrative,
    required this.amount,
    required this.type,
    required this.date,
    required this.category,
    required this.accountMode,
  });

  factory FinancialEntry.fromJson(Map<String, dynamic> json) {
    return FinancialEntry(
      id: json['id']?.toString() ?? '',
      narrative: json['notes']?.toString() ?? json['narrative']?.toString() ?? json['description']?.toString() ?? 'General Transaction',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      type: json['entry_type']?.toString() ?? json['type']?.toString() ?? 'expense',
      date: json['date'] != null 
          ? (DateTime.tryParse(json['date'].toString()) ?? DateTime.now())
          : DateTime.now(),
      category: json['category']?.toString() ?? 'General Ledger',
      accountMode: json['mode']?.toString() ?? json['accountMode']?.toString() ?? (json['account_id'] != null ? 'Bank Account (${json['account_id']})' : 'Cash in Hand'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'narrative': narrative,
      'amount': amount,
      'type': type,
      'date': date.toIso8601String(),
      'category': category,
      'accountMode': accountMode,
    };
  }
}
