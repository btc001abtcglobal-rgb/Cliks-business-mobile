import '../models/business_plan.dart';
import '../models/business_plan_item.dart';

abstract class FinancialPlanState {}

class FinancialPlanInitial extends FinancialPlanState {}

class FinancialPlanLoading extends FinancialPlanState {}

class FinancialPlanLoaded extends FinancialPlanState {
  final List<BusinessPlan> plans;
  final Map<int, List<BusinessPlanItem>> planItems; // maps planId to plan items

  FinancialPlanLoaded({
    required this.plans,
    this.planItems = const {},
  });

  FinancialPlanLoaded copyWith({
    List<BusinessPlan>? plans,
    Map<int, List<BusinessPlanItem>>? planItems,
  }) {
    return FinancialPlanLoaded(
      plans: plans ?? this.plans,
      planItems: planItems ?? this.planItems,
    );
  }
}

class FinancialPlanError extends FinancialPlanState {
  final String message;
  FinancialPlanError(this.message);
}
