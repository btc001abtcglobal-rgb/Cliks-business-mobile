import 'package:flutter/material.dart';
import '../staff/screens/staff_screen.dart';
import '../attendance/screens/attendance_screen.dart';
import '../payroll/screens/payroll_screen.dart';
import '../staffing/screens/staffing_screen.dart';
import '../network/screens/people_network_screen.dart';

class PeopleRoutes {
  static const String staff = '/people/staff';
  static const String attendance = '/people/attendance';
  static const String payroll = '/people/payroll';
  static const String staffing = '/people/staffing';
  static const String network = '/people/network';

  static Map<String, WidgetBuilder> get routes => {
        staff: (context) => const StaffScreen(),
        attendance: (context) => const AttendanceScreen(),
        payroll: (context) => const PayrollScreen(),
        staffing: (context) => const StaffingScreen(),
        network: (context) => const PeopleNetworkScreen(),
      };
}
