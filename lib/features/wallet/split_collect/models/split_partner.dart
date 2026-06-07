class SplitPartner {
  final String name;
  final double totalOwed;
  final int splitCount;

  SplitPartner({
    required this.name,
    required this.totalOwed,
    required this.splitCount,
  });

  factory SplitPartner.fromJson(Map<String, dynamic> json) {
    return SplitPartner(
      name: json['name']?.toString() ?? '',
      totalOwed: double.tryParse(json['total_owed']?.toString() ?? '0') ?? 0.0,
      splitCount: int.tryParse(json['split_count']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'total_owed': totalOwed,
      'split_count': splitCount,
    };
  }
}
