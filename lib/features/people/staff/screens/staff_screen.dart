import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../../../../features/dashboard/widgets/app_drawer.dart';

class EmployeeItem {
  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String department;
  final String designation;
  final double basicSalary;
  final String bankName;
  final String bankAccount;
  final String bankIfsc;
  double appraisalRating;
  int kpiScore;
  String shift; // 'General (9AM - 6PM)', 'Night Shift (9PM - 6AM)'

  EmployeeItem({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.department,
    required this.designation,
    required this.basicSalary,
    required this.bankName,
    required this.bankAccount,
    required this.bankIfsc,
    required this.appraisalRating,
    required this.kpiScore,
    required this.shift,
  });

  String get fullName => '$firstName $lastName';

  factory EmployeeItem.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? '';
    final parts = name.split(' ');
    final firstName = parts.isNotEmpty ? parts[0] : '';
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    return EmployeeItem(
      id: json['id']?.toString() ?? '',
      firstName: firstName,
      lastName: lastName,
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      department: json['department'] as String? ?? json['role'] as String? ?? 'Operations',
      designation: json['designation'] as String? ?? json['role'] as String? ?? 'Associate',
      basicSalary: (json['salary'] as num?)?.toDouble() ?? 0.0,
      bankName: json['bank_name'] as String? ?? '',
      bankAccount: json['bank_account'] as String? ?? '',
      bankIfsc: json['bank_ifsc'] as String? ?? '',
      appraisalRating: (json['appraisal_rating'] as num?)?.toDouble() ?? 0.0,
      kpiScore: (json['kpi_score'] as num?)?.toInt() ?? 0,
      shift: json['shift'] as String? ?? 'General (9AM - 6PM)',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': fullName,
      'role': designation,
      'email': email,
      'phone': phone,
      'salary': basicSalary,
      'status': 'active',
      'department': department,
      'designation': designation,
      'bank_name': bankName,
      'bank_account': bankAccount,
      'bank_ifsc': bankIfsc,
      'shift': shift,
    };
  }
}

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  // --- Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color primaryPurple = Color(0xFF7C3AED); // Purple CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color greenBadge = Color(0xFF10B981);

  // --- State Variables ---
  final List<EmployeeItem> _employees = [];
  String _searchQuery = '';
  String _activeTab = 'Employee Profiles'; // 'Employee Profiles', 'Hierarchy & Employment', 'Payroll & Bank Details', 'Leaves & Shifts Rosters', 'Performance Appraisals'
  String _deptFilter = 'All';
  String _shiftFilter = 'All';
  bool _isTableView = false; // Toggle between card view and high-fidelity database list!

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    try {
      final res = await ApiService().get('/employees');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _employees.clear();
          _employees.addAll(list.map((e) => EmployeeItem.fromJson(e as Map<String, dynamic>)));
        });
      }
    } catch (e) {
      debugPrint("Error loading employees: $e");
    }
  }

  // --- Formatting Helpers ---
  String _formatCurrency(double amount) {
    int amt = amount.toInt();
    String str = amt.abs().toString();
    String prefix = amount < 0 ? '-₹' : '₹';
    if (str.length <= 3) {
      return '$prefix$str';
    } else {
      String lastThree = str.substring(str.length - 3);
      String remaining = str.substring(0, str.length - 3);
      RegExp reg = RegExp(r'(\d+?)(?=(\d{2})+(?!\d))');
      String formattedRemaining = remaining.replaceAllMapped(reg, (Match m) => '${m[1]},');
      return '$prefix$formattedRemaining,$lastThree';
    }
  }

  // --- Modal Wizard Dialog Sheet (File Performance Review) ---
  void _openFileAppraisalWizard(BuildContext parentContext) {
    if (_employees.isEmpty) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(
          content: Text('No active employee profiles available to review.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final formKey = GlobalKey<FormState>();
    EmployeeItem selectedEmp = _employees[0];
    final ratingController = TextEditingController(text: "4.8");
    final kpiController = TextEditingController(text: "94");

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.52,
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
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "File Performance Review",
                                style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Review and update workforce scorecards",
                                style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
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
                              // Select Employee Dropdown
                              _buildDropdownField(
                                label: "SELECT EMPLOYEE *",
                                value: selectedEmp.id,
                                items: _employees.map((e) => e.id).toList(),
                                displayNames: _employees.map((e) => e.fullName).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      selectedEmp = _employees.firstWhere((e) => e.id == val);
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("APPRAISAL RATING (1.0 - 5.0) *", ratingController, "4.8"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("KPI TARGET SCORE % *", kpiController, "94"),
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
                              final double rating = double.tryParse(ratingController.text.trim()) ?? 0.0;
                              final int kpi = int.tryParse(kpiController.text.trim()) ?? 0;

                              setState(() {
                                selectedEmp.appraisalRating = rating;
                                selectedEmp.kpiScore = kpi;
                              });

                              Navigator.pop(context);

                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Text('Successfully filed appraisal for ${selectedEmp.fullName} (Rating: $rating/5.0)!'),
                                  backgroundColor: primaryPurple,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Settle Appraisal Score",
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

  // --- Modal Wizard Dialog Sheet (Onboard Staff Employee) ---
  void _openOnboardStaffWizard(BuildContext parentContext) {
    final formKey = GlobalKey<FormState>();
    final nextId = "EMP-2026-0${_employees.length + 1}";

    final firstController = TextEditingController();
    final lastController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    String department = "Operations";
    final designationController = TextEditingController();
    final salaryController = TextEditingController();
    final bankController = TextEditingController();
    final accountController = TextEditingController();
    final ifscController = TextEditingController();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.85,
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
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Onboard Staff Employee",
                                style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Register and catalog fresh workforce profile details",
                                style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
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
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("FIRST NAME *", firstController, "Karan"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("LAST NAME *", lastController, "Mehra"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("PHONE NUMBER *", phoneController, "+91 91111 22222"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("CORPORATE EMAIL *", emailController, "email@cliksbusiness.com"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDropdownField(
                                      label: "DEPARTMENT *",
                                      value: department,
                                      items: ['Operations', 'Finance', 'Sales', 'HR', 'Engineering'],
                                      displayNames: ['Operations', 'Finance', 'Sales', 'HR', 'Engineering'],
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => department = val);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("DESIGNATION TITLE *", designationController, "Inventory Associate"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("MONTHLY BASIC SALARY (INR) *", salaryController, "28000"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildOptionalFormField("BANK NAME (optional)", bankController, "State Bank of India"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildOptionalFormField("BANK ACCOUNT NO (optional)", accountController, "31029312022"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildOptionalFormField("BANK IFSC CODE (optional)", ifscController, "SBIN0001104"),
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
                              final newEmp = EmployeeItem(
                                id: nextId,
                                firstName: firstController.text.trim(),
                                lastName: lastController.text.trim(),
                                phone: phoneController.text.trim(),
                                email: emailController.text.trim(),
                                department: department,
                                designation: designationController.text.trim(),
                                basicSalary: double.tryParse(salaryController.text.trim()) ?? 0.0,
                                bankName: bankController.text.trim(),
                                bankAccount: accountController.text.trim(),
                                bankIfsc: ifscController.text.trim(),
                                appraisalRating: 0.0,
                                kpiScore: 0,
                                shift: "General (9AM - 6PM)",
                              );

                                ApiService().post('/employees', body: newEmp.toJson()).then((_) {
                                  _loadEmployees();
                                  if (!context.mounted) return;
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(parentContext).showSnackBar(
                                    SnackBar(
                                      content: Text('Successfully onboarded ${newEmp.fullName} as ${newEmp.designation}!'),
                                      backgroundColor: primaryPink,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }).catchError((e) {
                                  debugPrint("Error onboarding employee: $e");
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(parentContext).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to onboard employee: $e'),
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
                            "Settle Onboarding sequence",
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

  /// Required form field with empty-string validation.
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

  /// Optional form field — no validation, field may be left blank.
  Widget _buildOptionalFormField(String label, TextEditingController ctrl, String hint) {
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
            validator: (_) => null, // optional — skip validation
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required List<String> displayNames,
    required void Function(String?) onChanged,
  }) {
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
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<String>(
              initialValue: value,
              isExpanded: true,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 18),
              items: List.generate(items.length, (idx) {
                return DropdownMenuItem(value: items[idx], child: Text(displayNames[idx]));
              }),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  void _showStaffActionSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Workforce Logistical Operations",
                style: TextStyle(
                  color: textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _openOnboardStaffWizard(parentContext);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: primaryPink.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryPink.withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(color: primaryPink, shape: BoxShape.circle),
                              child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Onboard Staff",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Add Employee",
                              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _openFileAppraisalWizard(parentContext);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED).withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(color: Color(0xFF7C3AED), shape: BoxShape.circle),
                              child: const Icon(Icons.stars_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Appraisal Review",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Workforce Audits",
                              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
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
    final int activeHeadcount = _employees.length;
    final double monthlyPayrollWorth = _employees.fold(0.0, (sum, e) => sum + e.basicSalary);
    final double totalAppraisals = _employees.fold(0.0, (sum, e) => sum + e.appraisalRating);
    final double avgAppraisalScore = activeHeadcount > 0 ? (totalAppraisals / activeHeadcount) : 0.0;

    // Dynamic Filter mapping
    final filteredEmployees = _employees.where((e) {
      final matchesQuery = _searchQuery.isEmpty ||
          e.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.designation.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesDept = _deptFilter == 'All' || e.department.toLowerCase() == _deptFilter.toLowerCase();

      final matchesShift = _shiftFilter == 'All' || e.shift.toLowerCase() == _shiftFilter.toLowerCase();

      return matchesQuery && matchesDept && matchesShift;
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
          "Staff Registry",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showStaffActionSheet(context),
        backgroundColor: primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildMetricsGrid(activeHeadcount, monthlyPayrollWorth, avgAppraisalScore, "General (9AM - 6PM)"),
            _buildSearchFilterSection(),
            if (_isTableView)
              _buildHighFidelityTableView(filteredEmployees)
            else
              _buildEmployeesList(filteredEmployees),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(int headcount, double payrollWorth, double rating, String dominantShift) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio: 1.45,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _buildMetricCard(
            "TOTAL HEADCOUNT",
            "$headcount Employees",
            const Color(0xFFEF4444),
            Icons.people_rounded,
          ),
          _buildMetricCard(
            "MONTHLY PAYROLL Worth",
            _formatCurrency(payrollWorth),
            const Color(0xFF10B981),
            Icons.credit_card_rounded,
          ),
          _buildMetricCard(
            "AVG PERFORMANCE",
            "${rating.toStringAsFixed(1)} / 5.0 ★",
            const Color(0xFF2563EB),
            Icons.star_rounded,
          ),
          _buildMetricCard(
            "ASSIGNED SHIFTS",
            dominantShift,
            const Color(0xFF7C3AED),
            Icons.schedule_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, Color themeColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textSub,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: themeColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: themeColor, size: 13),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textMain,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: themeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    "LIVE TELEMETRY",
                    style: TextStyle(
                      color: textSub,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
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
                _buildCapsuleTab('Employee Profiles', Icons.badge_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Hierarchy & Employment', Icons.account_tree_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Payroll & Bank Details', Icons.monetization_on_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Leaves & Shifts Rosters', Icons.edit_calendar_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Performance Appraisals', Icons.star_outline_rounded),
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
                      hintText: "Search employees by name...",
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
                      value: _deptFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'Operations', 'Finance', 'Sales', 'HR', 'Engineering'].map((status) {
                        return DropdownMenuItem<String>(value: status, child: Text(status));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _deptFilter = val);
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
                      value: _shiftFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'General (9AM - 6PM)'].map((cat) {
                        return DropdownMenuItem<String>(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _shiftFilter = val);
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

  Widget _buildEmployeesList(List<EmployeeItem> list) {
    if (_activeTab != 'Employee Profiles') {
      return _buildPlaceholderLogs();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "ACTIVE WORKFORCE PROFILES",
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
                  Icon(Icons.people_outline_rounded, color: primaryPink, size: 28),
                  SizedBox(height: 12),
                  Text("No active employees registered", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Tap Onboard Staff above to catalog new staff hires.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...list.map((e) => _buildEmployeeCard(e)),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(EmployeeItem e) {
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
              color: greenBadge,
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
                              e.fullName,
                              style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "ID: ${e.id} • ${e.designation} (${e.department})",
                              style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1FAE5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          "ACTIVE",
                          style: TextStyle(
                            color: greenBadge,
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
                            const Text("CORPORATE CONTACT", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(e.phone, style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.bold)),
                            Text(e.email, style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("BASIC PAYROLL Worth", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(e.basicSalary),
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w900),
                              textAlign: TextAlign.end,
                            ),
                            const Text("Monthly payout basis", style: TextStyle(color: textSub, fontSize: 7.5, fontWeight: FontWeight.bold)),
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
                            const Text("LOGISTICS SHIFT ZONE", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              e.shift,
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
                            const Text("KPI APPRAISAL SCORE", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${e.appraisalRating} / 5.0 (${e.kpiScore}%)",
                              style: const TextStyle(color: primaryPurple, fontSize: 11, fontWeight: FontWeight.w900),
                              textAlign: TextAlign.end,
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
  Widget _buildHighFidelityTableView(List<EmployeeItem> list) {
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
                    "WORKFORCE CENTRAL DATABASE (SWIPE LEFT/RIGHT)",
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
                  DataColumn(label: Text("EMPLOYEE PROFILE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("ID / CODE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("CONTACT INFO", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("ASSIGNED SHIFT", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("BASIC SALARY", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("APPRAISAL STATUS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                ],
                rows: list.map((e) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(e.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textMain)),
                            Text("${e.designation} (${e.department})", style: const TextStyle(color: textSub, fontSize: 9)),
                          ],
                        ),
                      ),
                      DataCell(Text(e.id, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(e.phone, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: textMain)),
                            Text(e.email, style: const TextStyle(fontSize: 8.5, color: textSub)),
                          ],
                        ),
                      ),
                      DataCell(Text(e.shift, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600))),
                      DataCell(Text(_formatCurrency(e.basicSalary), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD1FAE5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "${e.appraisalRating} ★ (${e.kpiScore}%)",
                            style: const TextStyle(color: greenBadge, fontSize: 8, fontWeight: FontWeight.w900),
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
          const Icon(Icons.star_outline_rounded, color: primaryPink, size: 28),
          const SizedBox(height: 12),
          Text(
            "No active entries in $_activeTab yet.",
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            "Logging performance scorecards, shift rosters, and appraisal logs will auto-generate logs here.",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
