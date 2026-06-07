abstract class SplitCollectEvent {}

class LoadSplitCollectData extends SplitCollectEvent {}

class CreateSplitExpenseEvent extends SplitCollectEvent {
  final String title;
  final double totalAmount;
  final String date;
  final String splitType;
  final String paidBy;
  final List<Map<String, dynamic>> participants;

  CreateSplitExpenseEvent({
    required this.title,
    required this.totalAmount,
    required this.date,
    required this.splitType,
    required this.paidBy,
    required this.participants,
  });
}

class SettlePartnerEvent extends SplitCollectEvent {
  final String name;
  SettlePartnerEvent(this.name);
}

class DeleteSplitExpenseEvent extends SplitCollectEvent {
  final int id;
  DeleteSplitExpenseEvent(this.id);
}
