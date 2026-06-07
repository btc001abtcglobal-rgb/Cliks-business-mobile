import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/business_plan_item.dart';
import '../repository/financial_plan_repository.dart';
import 'financial_plan_event.dart';
import 'financial_plan_state.dart';

class FinancialPlanBloc extends Bloc<FinancialPlanEvent, FinancialPlanState> {
  final FinancialPlanRepository _repository;

  FinancialPlanBloc({FinancialPlanRepository? repository})
      : _repository = repository ?? FinancialPlanRepository(),
        super(FinancialPlanInitial()) {
    on<LoadFinancialPlans>((event, emit) async {
      emit(FinancialPlanLoading());
      try {
        final plans = await _repository.getPlans();
        emit(FinancialPlanLoaded(plans: plans, planItems: const {}));
      } catch (e) {
        emit(FinancialPlanError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<CreateFinancialPlan>((event, emit) async {
      try {
        await _repository.createPlan(
          name: event.name,
          description: event.description,
          startDate: event.startDate,
          endDate: event.endDate,
          totalBudget: event.totalBudget,
          status: event.status,
        );
        add(LoadFinancialPlans());
      } catch (e) {
        emit(FinancialPlanError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<DeleteFinancialPlan>((event, emit) async {
      try {
        await _repository.deletePlan(event.id);
        add(LoadFinancialPlans());
      } catch (e) {
        emit(FinancialPlanError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<LoadFinancialPlanItems>((event, emit) async {
      final currentState = state;
      if (currentState is FinancialPlanLoaded) {
        try {
          final items = await _repository.getPlanItems(event.planId);
          final newPlanItems = Map<int, List<BusinessPlanItem>>.from(currentState.planItems);
          newPlanItems[event.planId] = items;
          emit(currentState.copyWith(planItems: newPlanItems));
        } catch (e) {
          emit(FinancialPlanError(e.toString().replaceAll('Exception: ', '')));
        }
      }
    });

    on<AddFinancialPlanItem>((event, emit) async {
      final currentState = state;
      if (currentState is FinancialPlanLoaded) {
        try {
          await _repository.addPlanItem(
            planId: event.planId,
            type: event.type,
            category: event.category,
            description: event.description,
            amount: event.amount,
            date: event.date,
          );
          add(LoadFinancialPlanItems(event.planId));
        } catch (e) {
          emit(FinancialPlanError(e.toString().replaceAll('Exception: ', '')));
        }
      }
    });
  }
}
