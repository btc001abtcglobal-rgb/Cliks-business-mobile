import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import 'menu_event.dart';
import 'menu_state.dart';

import 'package:btc_business/features/audit/screens/audit_document_screen.dart';
import 'package:btc_business/features/audit/screens/auditor_screen.dart';
import 'package:btc_business/features/dashboard/screens/bills_screen.dart';
import 'package:btc_business/features/dashboard/screens/compare_screen.dart';
import 'package:btc_business/features/inventory/dashboard/screens/inventory_dashboard_screen.dart';
import 'package:btc_business/features/dashboard/screens/plan_screen.dart';
import 'package:btc_business/features/wallet/segregation/screens/segregation_screen.dart';
import 'package:btc_business/features/people/staffing/screens/staffing_screen.dart';

class MenuBloc extends Bloc<MenuEvent, MenuState> {
  MenuBloc() : super(MenuInitial()) {
    on<MenuItemTapped>((event, emit) {
      Widget screen;

      switch (event.title) {
        case 'Auditor':
          screen = const AuditorScreen();
          break;
        case 'Inventory':
          screen = const InventoryDashboardScreen();
          break;
        case 'Plan':
          screen = const PlanScreen();
          break;
        case 'Audit & Document':
          screen = const AuditDocumentScreen();
          break;
        case 'Staffing':
          screen = const StaffingScreen();
          break;
        case 'Compare':
          screen = const CompareScreen();
          break;
        case 'Bills':
          screen = const BillsScreen();
          break;
        case 'Segregation':
          screen = const SegregationScreen();
          break;
        default:
          screen = const SizedBox.shrink(); // fallback empty screen
          break;
      }

      emit(MenuNavigateTo(screen));
    });
  }
}
