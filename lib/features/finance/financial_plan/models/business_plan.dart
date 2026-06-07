class BusinessPlan {
  final int id;
  final int userId;
  final String name;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final double totalBudget;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  BusinessPlan({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.totalBudget,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusinessPlan.fromJson(Map<String, dynamic> json) {
    return BusinessPlan(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id'].toString()) ?? 0),
      userId: json['user_id'] is int ? json['user_id'] : (int.tryParse(json['user_id'].toString()) ?? 0),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      startDate: json['start_date'] != null 
          ? DateTime.parse(json['start_date']) 
          : DateTime.now(),
      endDate: json['end_date'] != null 
          ? DateTime.parse(json['end_date']) 
          : DateTime.now(),
      totalBudget: json['total_budget'] != null 
          ? double.parse(json['total_budget'].toString()) 
          : 0.0,
      status: json['status'] ?? 'Draft',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'description': description,
      'start_date': startDate.toIso8601String().substring(0, 10),
      'end_date': endDate.toIso8601String().substring(0, 10),
      'total_budget': totalBudget,
      'status': status,
    };
  }
}
