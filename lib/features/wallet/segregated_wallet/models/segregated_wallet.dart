class SegregatedWallet {
  final String id;
  final String name;
  final String description;
  final double targetAmount;
  double currentAmount;
  final List<Transaction> transactions;

  bool get isTargetReached => currentAmount >= targetAmount;
  bool get canEditOrDelete => transactions.isEmpty || isTargetReached;

  SegregatedWallet({
    required this.id,
    required this.name,
    this.description = '',
    required this.targetAmount,
    this.currentAmount = 0,
    List<Transaction>? transactions,
  }) : transactions = transactions ?? [];

  factory SegregatedWallet.fromJson(Map<String, dynamic> json) {
    var txList = json['transactions'] as List?;
    List<Transaction> mappedTx = txList != null 
        ? txList.map((x) => Transaction.fromJson(x)).toList() 
        : [];
    return SegregatedWallet(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      targetAmount: double.tryParse(json['target_amount']?.toString() ?? '0') ?? 0.0,
      currentAmount: double.tryParse(json['current_amount']?.toString() ?? '0') ?? 0.0,
      transactions: mappedTx,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
    };
  }

  SegregatedWallet copyWith({
    String? id,
    String? name,
    String? description,
    double? targetAmount,
    double? currentAmount,
    List<Transaction>? transactions,
  }) {
    return SegregatedWallet(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      transactions: transactions ?? this.transactions,
    );
  }
}

class Transaction {
  final String id;
  final double amount;
  final DateTime date;
  final String type; // 'add' or 'claim'
  final String? note;

  Transaction({
    required this.id,
    required this.amount,
    required this.date,
    required this.type,
    this.note,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    String typeVal = json['type'] == 'credit' ? 'add' : 'claim';
    return Transaction(
      id: json['id']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      date: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      type: typeVal,
      note: json['note']?.toString() ?? (typeVal == 'add' ? 'Cash Pushed' : 'Cash Claimed'),
    );
  }
}
