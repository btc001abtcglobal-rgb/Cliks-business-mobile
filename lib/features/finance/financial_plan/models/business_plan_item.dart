class BusinessPlanItem {
  final int id;
  final int planId;
  final String type; // 'income', 'expense', 'milestone'
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final DateTime createdAt;

  BusinessPlanItem({
    required this.id,
    required this.planId,
    required this.type,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.createdAt,
  });

  factory BusinessPlanItem.fromJson(Map<String, dynamic> json) {
    return BusinessPlanItem(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id'].toString()) ?? 0),
      planId: json['plan_id'] is int ? json['plan_id'] : (int.tryParse(json['plan_id'].toString()) ?? 0),
      type: json['type'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      amount: json['amount'] != null ? double.parse(json['amount'].toString()) : 0.0,
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan_id': planId,
      'type': type,
      'category': category,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String().substring(0, 10),
    };
  }
}
