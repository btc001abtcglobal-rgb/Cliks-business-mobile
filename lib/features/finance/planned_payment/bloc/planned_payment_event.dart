abstract class PlannedPaymentEvent {}

class LoadPlannedPayments extends PlannedPaymentEvent {}

class CreatePlannedPayment extends PlannedPaymentEvent {
  final String name;
  final double amount;
  final String dueDate;
  final String type; // SEND, RECEIVE
  final String category;
  final int? personId;
  final String? description;

  CreatePlannedPayment({
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.type,
    required this.category,
    this.personId,
    this.description,
  });
}

class MarkPlannedPaymentPaid extends PlannedPaymentEvent {
  final int id;
  MarkPlannedPaymentPaid(this.id);
}

class DeletePlannedPayment extends PlannedPaymentEvent {
  final int id;
  DeletePlannedPayment(this.id);
}
