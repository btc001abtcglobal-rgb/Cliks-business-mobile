import 'package:flutter/material.dart';
import 'package:btc_business/features/audit/screens/audit_document_screen.dart';
import 'package:btc_business/features/audit/screens/auditor_screen.dart';
import 'package:btc_business/features/dashboard/screens/bills_screen.dart';
import 'package:btc_business/features/dashboard/screens/compare_screen.dart';
import 'package:btc_business/features/inventory/dashboard/screens/inventory_dashboard_screen.dart';
import 'package:btc_business/features/dashboard/screens/plan_screen.dart';
import 'package:btc_business/features/wallet/segregation/screens/segregation_screen.dart';
import 'package:btc_business/features/people/staffing/screens/staffing_screen.dart';

final List<Map<String, dynamic>> menuItems = [
  {
    "title": "Auditor",
    "icon": Icons.person_search,
    "widget": const AuditorScreen(),
  },
  {
    "title": "Inventory",
    "icon": Icons.inventory_2,
    "widget": const InventoryDashboardScreen(),
  },
  {"title": "Plan", "icon": Icons.event_note, "widget": const PlanScreen()},
  {
    "title": "Audit & Document",
    "icon": Icons.insert_drive_file,
    "widget": const AuditDocumentScreen(),
  },
  {
    "title": "Staffing",
    "icon": Icons.people_alt,
    "widget": const StaffingScreen(),
  },
  {
    "title": "Compare",
    "icon": Icons.compare_arrows,
    "widget": const CompareScreen(),
  },
  {"title": "Bills", "icon": Icons.receipt_long, "widget": const BillsScreen()},
  {
    "title": "Segregation",
    "icon": Icons.layers,
    "widget":  const SegregationScreen(),
  },
];
