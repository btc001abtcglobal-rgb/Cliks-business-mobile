import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../../../../features/dashboard/widgets/app_drawer.dart';

class AttendanceLog {
  final String reference;
  final int? employeeId;
  final String employeeName;
  final String employeeDept;
  final String checkIn;
  final String checkOut;
  final int lateMinutes;
  final double productiveHours;
  final String deviceSyncId;
  final String coordinates;
  String status; // 'PRESENT', 'ABSENT', 'LATE', 'REGULARIZED'

  AttendanceLog({
    required this.reference,
    this.employeeId,
    required this.employeeName,
    required this.employeeDept,
    required this.checkIn,
    required this.checkOut,
    required this.lateMinutes,
    required this.productiveHours,
    required this.deviceSyncId,
    required this.coordinates,
    required this.status,
  });

  factory AttendanceLog.fromJson(Map<String, dynamic> json) {
    return AttendanceLog(
      reference: json['id']?.toString() ?? '',
      employeeId: json['employee_id'] as int?,
      employeeName: json['employee_name'] as String? ?? '',
      employeeDept: 'Operations', // Fallback as dept is not in backend
      checkIn: json['check_in_time'] as String? ?? '',
      checkOut: json['check_out_time'] as String? ?? '',
      lateMinutes: (json['late_by_minutes'] as num?)?.toInt() ?? 0,
      productiveHours: (json['productive_hours'] as num?)?.toDouble() ?? 0.0,
      deviceSyncId: json['device_id'] as String? ?? '',
      coordinates: json['location_address'] as String? ?? '',
      status: (json['status'] as String? ?? 'PRESENT').toUpperCase(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employee_id': employeeId,
      'employee_name': employeeName,
      'check_in_time': checkIn,
      'check_out_time': checkOut,
      'late_by_minutes': lateMinutes,
      'location_address': coordinates,
      'status': status.toLowerCase(),
    };
  }
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  // --- Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color primaryPurple = Color(0xFF7C3AED); // Purple CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color greenBadge = Color(0xFF10B981);

  // --- State Variables ---
  final List<AttendanceLog> _logs = [];
  final List<Map<String, dynamic>> _employees = [];
  String _searchQuery = '';
  String _activeTab = 'Daily Timesheet logs'; // 'Daily Timesheet logs', 'Shift Configurations', ...
  String _statusFilter = 'All';
  String _deptFilter = 'All';
  bool _isTableView = false; // Toggle between card view and high-fidelity swipeable daily timesheet database!
  int _pendingClaims = 0; // Seeding 0 regularization claims

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadEmployees();
    await _loadAttendanceLogs();
  }

  Future<void> _loadEmployees() async {
    try {
      final res = await ApiService().get('/employees');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _employees.clear();
          _employees.addAll(list.map((e) => e as Map<String, dynamic>));
        });
      }
    } catch (e) {
      debugPrint("Error loading employees: $e");
    }
  }

  Future<void> _loadAttendanceLogs() async {
    try {
      final res = await ApiService().get('/attendance');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _logs.clear();
          _logs.addAll(list.map((e) => AttendanceLog.fromJson(e as Map<String, dynamic>)));
        });
      }
    } catch (e) {
      debugPrint("Error loading attendance logs: $e");
    }
  }

  // --- Formatting Helpers ---
  String _formatPercent(double val) {
    return '${val.toStringAsFixed(0)}%';
  }

  // --- Modal Wizard Dialog Sheet (Regularize Missed Punch) ---
  void _openRegularizePunchWizard(BuildContext parentContext) {
    final formKey = GlobalKey<FormState>();
    String? selectedEmpId;
    String? selectedEmpName;

    final dateController = TextEditingController(text: "2026-05-29");
    final reasonController = TextEditingController();
    final checkInController = TextEditingController(text: "09:15 AM");
    final checkOutController = TextEditingController(text: "06:15 PM");

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.75,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    // Header Area
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Regularize Missed Punch",
                                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  "Resolve daily biometric anomalies or field travel check-ins",
                                  style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(color: bg, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Scrollable Forms Contents area
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Dynamic Employee dropdown
                              const Text(
                                "SELECT EMPLOYEE *",
                                style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: selectedEmpId,
                                    hint: const Text("Choose an employee", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400)),
                                    decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
                                    dropdownColor: Colors.white,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textMain),
                                    validator: (val) => val == null ? 'Employee is required' : null,
                                    items: _employees.map((emp) {
                                      final name = emp['name'] as String? ?? 'Unnamed';
                                      final role = emp['role'] as String? ?? 'Staff';
                                      return DropdownMenuItem<String>(
                                        value: emp['id']?.toString(),
                                        child: Text("$name ($role)"),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      final match = _employees.firstWhere((e) => e['id']?.toString() == val);
                                      setModalState(() {
                                        selectedEmpId = val;
                                        selectedEmpName = match['name'] as String?;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildFormField("TIMESHEET DATE *", dateController, "2026-05-29"),
                              const SizedBox(height: 16),
                              _buildFormField("REASON FOR MISSED PUNCH REGULARIZATION *", reasonController, "Client site travel"),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("PROPOSED CHECK-IN *", checkInController, "09:15 AM"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("PROPOSED CHECK-OUT *", checkOutController, "06:15 PM"),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),

                    // Submission bottom CTA
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final body = {
                                'employee_id': int.tryParse(selectedEmpId ?? ''),
                                'employee_name': selectedEmpName,
                                'attendance_date': dateController.text.trim(),
                                'missed_punch_reason': reasonController.text.trim(),
                                'proposed_punch_in': checkInController.text.trim(),
                                'proposed_punch_out': checkOutController.text.trim(),
                              };

                              ApiService().post('/attendance/regularization', body: body).then((_) {
                                setState(() {
                                  _pendingClaims++;
                                });
                                _loadAttendanceLogs();
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Successfully filed punch regularization claim for $selectedEmpName!'),
                                    backgroundColor: primaryPurple,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }).catchError((e) {
                                debugPrint("Error filing regularization: $e");
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to submit regularization: $e'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Settle Regularization request",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Modal Wizard Dialog Sheet (Log Manual Punch Entry) ---
  void _openManualPunchWizard(BuildContext parentContext) {
    final formKey = GlobalKey<FormState>();
    String? selectedEmpId;
    String? selectedEmpName;
    String? selectedEmpDept;

    final checkInController = TextEditingController(text: "09:00 AM");
    final checkOutController = TextEditingController(text: "06:00 PM");
    final lateController = TextEditingController(text: "0");
    final locationController = TextEditingController(text: "Main Office Complex, Mumbai");

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.75,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    // Header Area
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Log Manual Punch Entry",
                                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  "Settle official timesheet check-ins on behalf of staff",
                                  style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(color: bg, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Scrollable Forms Contents area
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Dynamic Employee selection dropdown
                              const Text(
                                "SELECT EMPLOYEE *",
                                style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: selectedEmpId,
                                    hint: const Text("Choose an employee", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400)),
                                    decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
                                    dropdownColor: Colors.white,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textMain),
                                    validator: (val) => val == null ? 'Employee is required' : null,
                                    items: _employees.map((emp) {
                                      final name = emp['name'] as String? ?? 'Unnamed';
                                      final role = emp['role'] as String? ?? 'Staff';
                                      return DropdownMenuItem<String>(
                                        value: emp['id']?.toString(),
                                        child: Text("$name ($role)"),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      final match = _employees.firstWhere((e) => e['id']?.toString() == val);
                                      setModalState(() {
                                        selectedEmpId = val;
                                        selectedEmpName = match['name'] as String?;
                                        selectedEmpDept = match['role'] as String? ?? 'Operations';
                                      });
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("CHECK-IN TIME *", checkInController, "09:00 AM"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("CHECK-OUT TIME *", checkOutController, "06:00 PM"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("LATE DURATION (MINS) *", lateController, "0"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("CHECK-IN LOCATION *", locationController, "Main Office Complex, Mumbai"),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),

                    // Submission bottom CTA
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final int lateMins = int.tryParse(lateController.text.trim()) ?? 0;

                              final newLog = AttendanceLog(
                                reference: "LOG-2026-9${_logs.length + 82}",
                                employeeId: int.tryParse(selectedEmpId ?? ''),
                                employeeName: selectedEmpName ?? 'Unnamed Staff',
                                employeeDept: selectedEmpDept ?? 'Operations',
                                checkIn: checkInController.text.trim(),
                                checkOut: checkOutController.text.trim(),
                                lateMinutes: lateMins,
                                productiveHours: 9.0,
                                deviceSyncId: "MAN-SYNC-01",
                                coordinates: "19.0760° N, 72.8777° E",
                                status: lateMins > 0 ? "LATE" : "PRESENT",
                              );

                              ApiService().post('/attendance/manual-entry', body: newLog.toJson()).then((_) {
                                _loadAttendanceLogs();
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Successfully logged timesheet punch for ${newLog.employeeName}!'),
                                    backgroundColor: greenBadge,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }).catchError((e) {
                                debugPrint("Error logging manual punch: $e");
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to log manual punch: $e'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Settle Timesheet Punch",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFormField(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: textSub,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TextFormField(
            controller: ctrl,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textMain),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
        ),
      ],
    );
  }

  void _showAttendanceActionSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                "Attendance Actions",
                style: TextStyle(
                  color: textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDF2F8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add_circle_outline_rounded, color: primaryPink),
                ),
                title: const Text("Log Manual Punch", style: TextStyle(fontWeight: FontWeight.bold, color: textMain)),
                subtitle: const Text("Settle official timesheet check-ins on behalf of staff"),
                onTap: () {
                  Navigator.pop(context);
                  _openManualPunchWizard(parentContext);
                },
              ),
              const Divider(height: 24),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3E8FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.published_with_changes_rounded, color: primaryPurple),
                ),
                title: const Text("Regularize Punch", style: TextStyle(fontWeight: FontWeight.bold, color: textMain)),
                subtitle: const Text("Resolve daily biometric anomalies or field travel check-ins"),
                onTap: () {
                  Navigator.pop(context);
                  _openRegularizePunchWizard(parentContext);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic math computations matching seed data
    final int totalLogs = _logs.length;
    final int lateCount = _logs.where((l) => l.status == 'LATE').length;
    final double presentPct = totalLogs > 0 ? ((totalLogs - _logs.where((l) => l.status == 'ABSENT').length) / totalLogs * 100) : 0.0;

    // Dynamic Filter mapping
    final filteredLogs = _logs.where((l) {
      final matchesQuery = _searchQuery.isEmpty ||
          l.employeeName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          l.reference.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          l.employeeDept.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All' || l.status.toLowerCase() == _statusFilter.toLowerCase();

      final matchesDept = _deptFilter == 'All' || l.employeeDept.toLowerCase() == _deptFilter.toLowerCase();

      return matchesQuery && matchesStatus && matchesDept;
    }).toList();

    return Scaffold(
      backgroundColor: bg,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: textMain, size: 24),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          "Time & Attendance Tracking",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _showAttendanceActionSheet(context),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildMetricsGrid(presentPct, lateCount, 2, _pendingClaims),
            _buildSearchFilterSection(),
            if (_isTableView)
              _buildHighFidelityTableView(filteredLogs)
            else
              _buildAttendanceList(filteredLogs),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(double present, int lateMarks, int activeShifts, int pendingClaims) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.35,
        children: [
          _buildMetricMiniCard(
            "ATTENDANCE RATE",
            _formatPercent(present),
            [const Color(0xFF10B981), const Color(0xFF34D399)],
            Icons.check_circle_rounded,
          ),
          _buildMetricMiniCard(
            "LATE PUNCH INS",
            "$lateMarks Late",
            [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
            Icons.warning_amber_rounded,
          ),
          _buildMetricMiniCard(
            "ACTIVE SHIFTS",
            "$activeShifts Active",
            [const Color(0xFF2563EB), const Color(0xFF60A5FA)],
            Icons.calendar_month_rounded,
          ),
          _buildMetricMiniCard(
            "PENDING CLAIMS",
            "$pendingClaims Claims",
            [const Color(0xFF7C3AED), const Color(0xFFA78BFA)],
            Icons.published_with_changes_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricMiniCard(String title, String val, List<Color> gradientColors, IconData icon) {
    return Container(
      width: 175,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            val,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Biometric Timesheet",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 7.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilterSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Horizontal scrolling tabs selector to ensure zero horizontal compression or overflows!
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildCapsuleTab('Daily Timesheet logs', Icons.punch_clock_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Shift Configurations', Icons.account_tree_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('GPS Location Fencing', Icons.my_location_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Correction Verifications', Icons.sync_problem_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search input row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                  ),
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: const TextStyle(fontSize: 12, color: textMain, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      hintText: "Search timesheets by employee...",
                      hintStyle: TextStyle(color: textSub, fontSize: 11),
                      border: InputBorder.none,
                      icon: Icon(Icons.search_rounded, color: textSub, size: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Layout View Toggle Button!
              IconButton(
                onPressed: () {
                  setState(() {
                    _isTableView = !_isTableView;
                  });
                },
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                  ),
                  child: Icon(
                    _isTableView ? Icons.grid_view_rounded : Icons.table_chart_rounded,
                    size: 16,
                    color: primaryPink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Dynamic Filters Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _statusFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'Present', 'Late', 'Absent'].map((status) {
                        return DropdownMenuItem<String>(value: status, child: Text(status));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _statusFilter = val);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _deptFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'Sales', 'Finance', 'Operations'].map((cat) {
                        return DropdownMenuItem<String>(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _deptFilter = val);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCapsuleTab(String tabName, IconData icon) {
    final isSelected = _activeTab == tabName;
    return InkWell(
      onTap: () => setState(() => _activeTab = tabName),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryPink : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? primaryPink : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryPink.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : primaryPink,
            ),
            const SizedBox(width: 8),
            Text(
              tabName,
              style: TextStyle(
                color: isSelected ? Colors.white : textMain,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceList(List<AttendanceLog> list) {
    if (_activeTab != 'Daily Timesheet logs') {
      return _buildPlaceholderLogs();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "DAILY TIMESHEET LEDGER RECORDS",
            style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
              ),
              child: const Column(
                children: [
                  Icon(Icons.watch_later_outlined, color: primaryPink, size: 28),
                  SizedBox(height: 12),
                  Text("No timesheet entries", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Logged manual punches will auto-record here.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...list.map((l) => _buildAttendanceCard(l)),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(AttendanceLog l) {
    final bool isLate = l.status == 'LATE';

    final Color statusColor = isLate ? const Color(0xFFF59E0B) : const Color(0xFF10B981);
    final Color statusBgColor = isLate ? const Color(0xFFFEF3C7) : const Color(0xFFD1FAE5);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              color: statusColor,
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Status Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.employeeName,
                              style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Ref: ${l.reference} • Department: ${l.employeeDept}",
                              style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusBgColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          l.status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),

                  // Grid demographics
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("LOGGED CHECK IN / OUT", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${l.checkIn} - ${l.checkOut}",
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("PRODUCTIVE WORK HOURS", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${l.productiveHours} Hours",
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w900),
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("BIOMETRIC SYNC DEVICE ID", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              l.deviceSyncId,
                              style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("LATE DURATION MARK", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${l.lateMinutes} Mins",
                              style: TextStyle(
                                color: isLate ? const Color(0xFFF59E0B) : textMain,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),

                  // Footer batch / coordinates
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 12, color: textSub),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "GPS Coordinates: ${l.coordinates}",
                                style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- High Fidelity Desktop-Inspired Swipeable Database Sheet ---
  Widget _buildHighFidelityTableView(List<AttendanceLog> list) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF8FAFC),
              child: const Row(
                children: [
                  Icon(Icons.table_chart_rounded, color: primaryPink, size: 16),
                  SizedBox(width: 8),
                  Text(
                    "DAILY TIMESHEET DATABASE (SWIPE LEFT/RIGHT)",
                    style: TextStyle(color: textMain, fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                dataRowMinHeight: 52,
                dataRowMaxHeight: 60,
                columns: const [
                  DataColumn(label: Text("LOG REFERENCE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("EMPLOYEE PROFILE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("CHECK-IN / OUT", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("LATE (MINS)", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("PRODUCTIVE HOURS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("DEVICE SYNC ID", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("LOCATION COORDINATES", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("STATUS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                ],
                rows: list.map((l) {
                  final bool isLate = l.status == 'LATE';
                  final Color statusColor = isLate ? const Color(0xFFF59E0B) : const Color(0xFF10B981);

                  return DataRow(
                    cells: [
                      DataCell(Text(l.reference, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l.employeeName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textMain)),
                            Text(l.employeeDept, style: const TextStyle(color: textSub, fontSize: 9)),
                          ],
                        ),
                      ),
                      DataCell(Text("${l.checkIn} - ${l.checkOut}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600))),
                      DataCell(Text("${l.lateMinutes} Mins", style: TextStyle(fontSize: 10, color: isLate ? const Color(0xFFF59E0B) : textMain, fontWeight: FontWeight.w700))),
                      DataCell(Text("${l.productiveHours} Hours", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      DataCell(Text(l.deviceSyncId, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                      DataCell(Text(l.coordinates, style: const TextStyle(fontSize: 9.5, color: textSub))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l.status,
                            style: TextStyle(color: statusColor, fontSize: 8, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderLogs() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(Icons.sync_problem_rounded, color: primaryPink, size: 28),
          const SizedBox(height: 12),
          Text(
            "No active entries in $_activeTab yet.",
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            "Biometric correction claims, location geo-fencing, and shift planners will auto-record logs here.",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
