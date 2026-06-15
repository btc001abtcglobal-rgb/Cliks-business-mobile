import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart';
import '../../../../features/dashboard/widgets/app_drawer.dart';

class PayrollItem {
  final String reference;
  final String employeeName;
  final String employeeDept;
  final double baseSalary;
  final double hra;
  final double specialAllowance;
  final double bonus;
  final double deductions; // TDS + PF/ESI
  final double netTakeHome;
  final String bankAccount;
  String status; // 'PAID', 'PENDING', 'PROCESSED'
  final String? employeeId;
  final String? month;

  PayrollItem({
    required this.reference,
    required this.employeeName,
    required this.employeeDept,
    required this.baseSalary,
    required this.hra,
    required this.specialAllowance,
    required this.bonus,
    required this.deductions,
    required this.netTakeHome,
    required this.bankAccount,
    required this.status,
    this.employeeId,
    this.month,
  });

  factory PayrollItem.fromJson(Map<String, dynamic> json) {
    return PayrollItem(
      reference: json['payslip_number'] as String? ?? 'PAY-${json['id']}',
      employeeName: json['employee_name'] as String? ?? '',
      employeeDept: 'Operations', // Fallback
      baseSalary: (json['basic_salary'] as num?)?.toDouble() ?? 0.0,
      hra: (json['hra_amount'] as num?)?.toDouble() ?? 0.0,
      specialAllowance: (json['special_allowance'] as num?)?.toDouble() ?? 0.0,
      bonus: (json['bonus_amount'] as num?)?.toDouble() ?? 0.0,
      deductions: ((json['pf_deduction'] as num?)?.toDouble() ?? 0.0) +
                  ((json['esi_deduction'] as num?)?.toDouble() ?? 0.0) +
                  ((json['tds_deduction'] as num?)?.toDouble() ?? 0.0),
      netTakeHome: (json['amount'] as num?)?.toDouble() ?? 0.0,
      bankAccount: json['account_number'] as String? ?? '',
      status: (json['status'] as String? ?? 'PENDING').toUpperCase(),
      employeeId: json['employee_id']?.toString(),
      month: json['month'] as String?,
    );
  }

  Map<String, dynamic> toJson({double? tdsDeduction, double? pfDeduction, double? esiDeduction}) {
    return {
      'employee_id': employeeId,
      'month': month,
      'employee_name': employeeName,
      'basic_salary': baseSalary,
      'hra_amount': hra,
      'special_allowance': specialAllowance,
      'bonus_amount': bonus,
      'amount': netTakeHome,
      'account_number': bankAccount,
      'status': status.toLowerCase(),
      // Deduction breakdown — allows backend to store statutory components correctly
      if (tdsDeduction != null) 'tds_deduction': tdsDeduction,
      if (pfDeduction != null)  'pf_deduction':  pfDeduction,
      if (esiDeduction != null) 'esi_deduction': esiDeduction,
    };
  }
}

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  // --- Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color primaryPurple = Color(0xFF7C3AED); // Purple CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color greenBadge = Color(0xFF10B981);

  // --- State Variables ---
  final List<PayrollItem> _payslips = [];
  final List<Map<String, dynamic>> _employees = [];
  String _searchQuery = '';
  String _activeTab = 'Monthly Payroll Register'; // 'Monthly Payroll Register', 'Salary Structures (CTC)', ...
  String _statusFilter = 'All';
  String _deptFilter = 'All';
  bool _isTableView = false; // Toggle between card view and high-fidelity database list!
  double _outstandingLoans = 0.0; // Seeding 0 outstanding loans

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadEmployees();
    await _loadPayrollRecords();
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

  Future<void> _loadPayrollRecords() async {
    try {
      final res = await ApiService().get('/payroll');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _payslips.clear();
          _payslips.addAll(list.map((e) => PayrollItem.fromJson(e as Map<String, dynamic>)));
        });
      }
    } catch (e) {
      debugPrint("Error loading payroll records: $e");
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

  // --- Modal Wizard Dialog Sheet (Grant Employee Loan) ---
  void _openGrantLoanWizard(BuildContext parentContext) {
    final formKey = GlobalKey<FormState>();
    String? selectedEmpId;
    String? selectedEmpName;

    final amountController = TextEditingController();
    final emiController = TextEditingController();
    final advanceController = TextEditingController();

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
                height: MediaQuery.of(context).size.height * 0.65,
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
                                  "Grant Employee Loan",
                                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  "Allocate monthly EMI loan advances to employees",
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
                              // Dynamic Employee Dropdown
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

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("LOAN AMOUNT (INR) *", amountController, "10000"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("MONTHLY EMI *", emiController, "1000"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              _buildFormField("IMMEDIATE SALARY ADVANCE (INR) *", advanceController, "0"),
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
                              final double amt = double.tryParse(amountController.text.trim()) ?? 0.0;

                              setState(() {
                                _outstandingLoans += amt;
                              });

                              Navigator.pop(context);

                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Text('Successfully granted loan worth ${_formatCurrency(amt)} to $selectedEmpName!'),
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
                            "Settle Granted Loan Allocation",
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

  // --- Modal Wizard Dialog Sheet (Process Monthly Payroll) ---
  void _openProcessPayrollWizard(BuildContext parentContext) {
    final formKey = GlobalKey<FormState>();
    String? selectedEmpId;
    String? selectedEmpName;
    String? selectedEmpDept;

    final baseController = TextEditingController();
    final hraController = TextEditingController();
    final specialController = TextEditingController();
    final bonusController = TextEditingController();
    final tdsController = TextEditingController();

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
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Process Monthly Payroll",
                                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  "Catalog monthly salary ledger with statutory taxes & HRA structures",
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
                              // Dynamic Employee Dropdown
                              const Text(
                                "SELECT STAFF MEMBER *",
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
                                    hint: const Text("Choose a staff member", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400)),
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
                                    child: _buildFormField("BASIC BASE SALARY (INR) *", baseController, "30000"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("HRA ALLOWANCE (INR) *", hraController, "5000"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("SPECIAL ALLOWANCE *", specialController, "2000"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("BONUS / INCENTIVES *", bonusController, "0"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              _buildFormField("ESTIMATED TDS INCOME TAX DEDUCTION *", tdsController, "500"),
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
                              final double base = double.tryParse(baseController.text.trim()) ?? 0.0;
                              final double hra = double.tryParse(hraController.text.trim()) ?? 0.0;
                              final double special = double.tryParse(specialController.text.trim()) ?? 0.0;
                              final double bonus = double.tryParse(bonusController.text.trim()) ?? 0.0;
                              final double tds = double.tryParse(tdsController.text.trim()) ?? 0.0;

                              final double net = base + hra + special + bonus - tds;

                              final newPayslip = PayrollItem(
                                reference: "PAY-2026-4${_payslips.length + 42}",
                                employeeName: selectedEmpName ?? 'Unnamed Staff',
                                employeeDept: selectedEmpDept ?? 'Operations',
                                baseSalary: base,
                                hra: hra,
                                specialAllowance: special,
                                bonus: bonus,
                                deductions: tds,
                                netTakeHome: net,
                                bankAccount: "31029312022",
                                status: "PAID",
                                employeeId: selectedEmpId,
                                month: DateFormat('MMMM yyyy').format(DateTime.now()),
                              );

                              ApiService().post('/payroll', body: newPayslip.toJson(tdsDeduction: tds)).then((_) {
                                _loadPayrollRecords();
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Successfully processed monthly take-home salary for ${newPayslip.employeeName}!'),
                                    backgroundColor: greenBadge,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }).catchError((e) {
                                debugPrint("Error processing payroll: $e");
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to process payroll: $e'),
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
                            "Settle Monthly Take-Home Salary",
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

  void _showPayrollActionSheet(BuildContext parentContext) {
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
                "Payroll Actions",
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
                title: const Text("Process Monthly Payroll", style: TextStyle(fontWeight: FontWeight.bold, color: textMain)),
                subtitle: const Text("Catalog monthly salary ledger with statutory taxes & allowances"),
                onTap: () {
                  Navigator.pop(context);
                  _openProcessPayrollWizard(parentContext);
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
                  child: const Icon(Icons.monetization_on_outlined, color: primaryPurple),
                ),
                title: const Text("Grant Employee Loan", style: TextStyle(fontWeight: FontWeight.bold, color: textMain)),
                subtitle: const Text("Allocate monthly EMI loan advances to employees"),
                onTap: () {
                  Navigator.pop(context);
                  _openGrantLoanWizard(parentContext);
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
    final double monthlySalaryWorth = _payslips.fold(0.0, (sum, p) => sum + p.netTakeHome);
    final double pfComplianceBaseSum = _payslips.fold(0.0, (sum, p) => sum + (p.baseSalary * 0.12));
    final int generatedPayslips = _payslips.length;

    // Dynamic Filter mapping
    final filteredPayslips = _payslips.where((p) {
      final matchesQuery = _searchQuery.isEmpty ||
          p.employeeName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.reference.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.employeeDept.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All' || p.status.toLowerCase() == _statusFilter.toLowerCase();

      final matchesDept = _deptFilter == 'All' || p.employeeDept.toLowerCase() == _deptFilter.toLowerCase();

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
          "Workforce Payroll Engine",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _showPayrollActionSheet(context),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildMetricsGrid(monthlySalaryWorth, pfComplianceBaseSum, _outstandingLoans, generatedPayslips),
            _buildSearchFilterSection(),
            if (_isTableView)
              _buildHighFidelityTableView(filteredPayslips)
            else
              _buildPayrollList(filteredPayslips),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(double salaryExpense, double complianceFiled, double outstandingLoans, int totalPayslips) {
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
            "MONTHLY PAYROLL",
            _formatCurrency(salaryExpense),
            [const Color(0xFF10B981), const Color(0xFF34D399)],
            Icons.credit_card_rounded,
          ),
          _buildMetricMiniCard(
            "PF & ESI STATUTORY",
            "${_formatCurrency(complianceFiled)} Filed",
            [const Color(0xFF2563EB), const Color(0xFF60A5FA)],
            Icons.shield_rounded,
          ),
          _buildMetricMiniCard(
            "OUTSTANDING LOANS",
            _formatCurrency(outstandingLoans),
            [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
            Icons.tune_rounded,
          ),
          _buildMetricMiniCard(
            "TOTAL PAYSLIPS",
            "$totalPayslips Generated",
            [const Color(0xFF7C3AED), const Color(0xFFA78BFA)],
            Icons.receipt_long_rounded,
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
            "Statutory Audit Hub",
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
                _buildCapsuleTab('Monthly Payroll Register', Icons.receipt_long_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Salary Structures (CTC)', Icons.tune_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Compliance (PF / ESI / PAN)', Icons.verified_user_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Loans & Salary Advances', Icons.monetization_on_rounded),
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
                      hintText: "Search salary register...",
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
                      items: ['All', 'Paid', 'Pending'].map((status) {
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

  Widget _buildPayrollList(List<PayrollItem> list) {
    if (_activeTab != 'Monthly Payroll Register') {
      return _buildPlaceholderLogs();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "MONTHLY SALARY REGISTER ENTRIES",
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
                  Icon(Icons.payment_outlined, color: primaryPink, size: 28),
                  SizedBox(height: 12),
                  Text("No payslips processed", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Tap Process Payroll to catalog fresh payslips.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...list.map((p) => _buildPayrollCard(p)),
        ],
      ),
    );
  }

  Widget _buildPayrollCard(PayrollItem p) {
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
                              p.employeeName,
                              style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Ref: ${p.reference} • Department: ${p.employeeDept}",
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
                        child: Text(
                          p.status,
                          style: const TextStyle(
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
                            const Text("BASE & ALLOWANCES WORTH", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "Base: ${_formatCurrency(p.baseSalary)}",
                              style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "HRA: ${_formatCurrency(p.hra)} • Spec: ${_formatCurrency(p.specialAllowance)}",
                              style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("NET TAKE-HOME DISBURSED", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(p.netTakeHome),
                              style: const TextStyle(color: textMain, fontSize: 11.5, fontWeight: FontWeight.w900),
                              textAlign: TextAlign.end,
                            ),
                            Text(
                              "TDS Ded: ${_formatCurrency(p.deductions)}",
                              style: const TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold),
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
                            const Text("DISBURSEMENT ACCOUNT", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "Bank A/C: ${p.bankAccount}",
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
                            const Text("TAX BONUS DISBURSED", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(p.bonus),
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
  Widget _buildHighFidelityTableView(List<PayrollItem> list) {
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
                  DataColumn(label: Text("PAYSLIP REF", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("EMPLOYEE PROFILE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("TAXABLE BASE SALARY", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("EARNINGS (HRA/BONUS/OT)", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("DEDUCTIONS (PF/ESI/TDS)", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("NET TAKE HOME", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("BANK ACCOUNT", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("STATUS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                ],
                rows: list.map((p) {
                  return DataRow(
                    cells: [
                      DataCell(Text(p.reference, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(p.employeeName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textMain)),
                            Text(p.employeeDept, style: const TextStyle(color: textSub, fontSize: 9)),
                          ],
                        ),
                      ),
                      DataCell(Text(_formatCurrency(p.baseSalary), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      DataCell(Text("+${_formatCurrency(p.hra + p.specialAllowance + p.bonus)}", style: const TextStyle(fontSize: 10, color: greenBadge, fontWeight: FontWeight.w700))),
                      DataCell(Text("-${_formatCurrency(p.deductions)}", style: const TextStyle(fontSize: 10, color: Color(0xFFEF4444), fontWeight: FontWeight.w700))),
                      DataCell(Text(_formatCurrency(p.netTakeHome), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900))),
                      DataCell(Text(p.bankAccount, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD1FAE5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            p.status,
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
          const Icon(Icons.tune_rounded, color: primaryPink, size: 28),
          const SizedBox(height: 12),
          Text(
            "No active entries in $_activeTab yet.",
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            "EPF/ESI compliance declarations, loan allocations, and CTC salary structures will auto-record logs here.",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
