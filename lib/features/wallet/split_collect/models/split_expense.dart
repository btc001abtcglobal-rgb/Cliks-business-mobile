class SplitExpense {
  final int id;
  final String title;
  final double totalAmount;
  final DateTime date;
  final String splitType; // 'equal', 'exact', 'percentage', 'shares'
  final String paidBy;
  final String? notes;
  final int participantCount;
  final String? participantNames;
  final List<SplitParticipant> participants;

  SplitExpense({
    required this.id,
    required this.title,
    required this.totalAmount,
    required this.date,
    required this.splitType,
    required this.paidBy,
    this.notes,
    required this.participantCount,
    this.participantNames,
    required this.participants,
  });

  factory SplitExpense.fromJson(Map<String, dynamic> json) {
    var rawParts = json['participants'] as List? ?? [];
    List<SplitParticipant> parsedParticipants = rawParts
        .map((p) => SplitParticipant.fromJson(Map<String, dynamic>.from(p)))
        .toList();

    return SplitExpense(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      splitType: json['split_type']?.toString() ?? 'equal',
      paidBy: json['paid_by']?.toString() ?? 'You',
      notes: json['notes']?.toString(),
      participantCount: int.tryParse(json['participant_count']?.toString() ?? '0') ?? parsedParticipants.length,
      participantNames: json['participant_names']?.toString(),
      participants: parsedParticipants,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'total_amount': totalAmount,
      'date': date.toIso8601String(),
      'split_type': splitType,
      'paid_by': paidBy,
      'notes': notes,
      'participant_count': participantCount,
      'participant_names': participantNames,
      'participants': participants.map((p) => p.toJson()).toList(),
    };
  }
}

class SplitParticipant {
  final int id;
  final int splitExpenseId;
  final String name;
  final double shareAmount;
  final bool isSettled;

  SplitParticipant({
    required this.id,
    required this.splitExpenseId,
    required this.name,
    required this.shareAmount,
    required this.isSettled,
  });

  factory SplitParticipant.fromJson(Map<String, dynamic> json) {
    return SplitParticipant(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      splitExpenseId: int.tryParse(json['split_expense_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      shareAmount: double.tryParse(json['share_amount']?.toString() ?? '0') ?? 0.0,
      isSettled: (json['is_settled'] == 1 || json['is_settled'] == true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'split_expense_id': splitExpenseId,
      'name': name,
      'share_amount': shareAmount,
      'is_settled': isSettled ? 1 : 0,
    };
  }
}
