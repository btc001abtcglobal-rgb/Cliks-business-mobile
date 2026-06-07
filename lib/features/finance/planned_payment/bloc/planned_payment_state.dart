import '../models/planned_payment.dart';

abstract class PlannedPaymentState {}

class PlannedPaymentInitial extends PlannedPaymentState {}

class PlannedPaymentLoading extends PlannedPaymentState {}

class PlannedPaymentLoaded extends PlannedPaymentState {
  final List<PlannedPayment> payments;
  final List<Map<String, dynamic>> people;

  PlannedPaymentLoaded({
    required this.payments,
    required this.people,
  });

  PlannedPaymentLoaded copyWith({
    List<PlannedPayment>? payments,
    List<Map<String, dynamic>>? people,
  }) {
    return PlannedPaymentLoaded(
      payments: payments ?? this.payments,
      people: people ?? this.people,
    );
  }
}

class PlannedPaymentError extends PlannedPaymentState {
  final String message;
  PlannedPaymentError(this.message);
}
