abstract class FinancialPlanEvent {}

class LoadFinancialPlans extends FinancialPlanEvent {}

class CreateFinancialPlan extends FinancialPlanEvent {
  final String name;
  final String description;
  final String startDate;
  final String endDate;
  final double totalBudget;
  final String status;

  CreateFinancialPlan({
    required this.name,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.totalBudget,
    required this.status,
  });
}

class DeleteFinancialPlan extends FinancialPlanEvent {
  final int id;
  DeleteFinancialPlan(this.id);
}

class LoadFinancialPlanItems extends FinancialPlanEvent {
  final int planId;
  LoadFinancialPlanItems(this.planId);
}

class AddFinancialPlanItem extends FinancialPlanEvent {
  final int planId;
  final String type;
  final String category;
  final String description;
  final double amount;
  final String date;

  AddFinancialPlanItem({
    required this.planId,
    required this.type,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
  });
}
