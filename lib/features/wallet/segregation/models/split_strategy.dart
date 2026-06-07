import 'allocation_item.dart';

class SplitStrategy {
  final dynamic id;
  final String name;
  final String description;
  final String ruleType;
  final List<AllocationItem> allocations;

  SplitStrategy({
    required this.id,
    required this.name,
    required this.description,
    required this.ruleType,
    required this.allocations,
  });

  factory SplitStrategy.fromJson(Map<String, dynamic> json) {
    return SplitStrategy(
      id: json['id'],
      name: json['name']?.toString() ?? 'Unnamed Strategy',
      description: json['description']?.toString() ?? '',
      ruleType: json['rule_type']?.toString() ?? 'percentage',
      allocations: (json['allocations'] as List?)
              ?.map((item) => AllocationItem.fromJson(Map<String, dynamic>.from(item)))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'rule_type': ruleType,
      'allocations': allocations.map((x) => x.toJson()).toList(),
    };
  }
}
