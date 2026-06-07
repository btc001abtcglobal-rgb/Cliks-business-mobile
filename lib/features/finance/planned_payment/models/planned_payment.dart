class PlannedPayment {
  final int id;
  final int userId;
  final int? accountId;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String? frequency;
  final String category;
  final String status; // 'pending', 'paid'
  final String type; // 'SEND', 'RECEIVE'
  final int? personId;
  final DateTime createdAt;
  final DateTime updatedAt;

  PlannedPayment({
    required this.id,
    required this.userId,
    this.accountId,
    required this.name,
    required this.amount,
    required this.dueDate,
    this.frequency,
    required this.category,
    required this.status,
    required this.type,
    this.personId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PlannedPayment.fromJson(Map<String, dynamic> json) {
    return PlannedPayment(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id'].toString()) ?? 0),
      userId: json['user_id'] is int ? json['user_id'] : (int.tryParse(json['user_id'].toString()) ?? 0),
      accountId: json['account_id'] != null
          ? (json['account_id'] is int ? json['account_id'] : int.tryParse(json['account_id'].toString()))
          : null,
      name: json['name'] ?? '',
      amount: json['amount'] != null ? double.parse(json['amount'].toString()) : 0.0,
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : DateTime.now(),
      frequency: json['frequency'],
      category: json['category'] ?? 'General',
      status: json['status'] ?? 'pending',
      type: json['type'] ?? 'SEND',
      personId: json['person_id'] != null
          ? (json['person_id'] is int ? json['person_id'] : int.tryParse(json['person_id'].toString()))
          : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'account_id': accountId,
      'name': name,
      'amount': amount,
      'due_date': dueDate.toIso8601String().substring(0, 10),
      'frequency': frequency,
      'category': category,
      'status': status,
      'type': type,
      'person_id': personId,
    };
  }
}
