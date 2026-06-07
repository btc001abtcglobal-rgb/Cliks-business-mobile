class AllocationItem {
  final String label;
  final int percentage;
  final String notes;

  AllocationItem({
    required this.label,
    required this.percentage,
    required this.notes,
  });

  factory AllocationItem.fromJson(Map<String, dynamic> json) {
    return AllocationItem(
      label: json['label']?.toString() ?? '',
      percentage: int.tryParse(json['percentage']?.toString() ?? '0') ?? 0,
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'percentage': percentage,
      'notes': notes,
    };
  }
}
