import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../bloc/expenses_bloc.dart';
import '../bloc/expenses_event.dart';
import '../bloc/expenses_state.dart';
import '../models/expense_voucher.dart';
import '../models/staff_claim.dart';
import '../widgets/recurring_subscriptions_layout.dart';
import '../widgets/department_budgets_layout.dart';
import '../../../dashboard/widgets/app_drawer.dart';

class ExpensesScreen extends StatelessWidget {
  final String initialTab;
  const ExpensesScreen({super.key, this.initialTab = 'Registry'});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExpensesBloc()..add(LoadExpenses()),
      child: ExpensesScreenContent(initialTab: initialTab),
    );
  }
}

class ExpensesScreenContent extends StatefulWidget {
  final String initialTab;
  const ExpensesScreenContent({super.key, this.initialTab = 'Registry'});

  @override
  State<ExpensesScreenContent> createState() => _ExpensesScreenContentState();
}

class _ExpensesScreenContentState extends State<ExpensesScreenContent> {
  // --- Premium Design Tokens ---
  static const Color primary = Color(0xFF1B6B3A); // Deep Green
  static const Color accentPink = Color(0xFFE5255C); // Pink/Crimson
  static const Color bg = Color(0xFFF8FAFC); // Modern light slate bg
  static const Color textMain = Color(0xFF0F172A); // Dark slate
  static const Color textSub = Color(0xFF64748B); // Cool gray

  late String _activeTab;
  String _searchQuery = '';
  String _selectedCategoryFilter = 'All Categories';
  String _selectedModeFilter = 'All Modes';

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  String _formatCurrency(double amount) {
    int amt = amount.toInt();
    String str = amt.toString();
    if (str.length <= 3) {
      return '₹$str';
    } else {
      String lastThree = str.substring(str.length - 3);
      String remaining = str.substring(0, str.length - 3);
      RegExp reg = RegExp(r'(\d+?)(?=(\d{2})+(?!\d))');
      String formattedRemaining = remaining.replaceAllMapped(reg, (Match m) => '${m[1]},');
      return '₹$formattedRemaining,$lastThree';
    }
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  // --- Beautiful & Responsive Drawer/Sheet for Recording Expense ---
  void _openRecordExpenseDrawer(BuildContext parentContext) {
    final TextEditingController merchantController = TextEditingController();
    final TextEditingController subcategoryController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    final TextEditingController refUpiController = TextEditingController();

    String selectedCategory = 'Rent (Operational)';
    String selectedGstRate = '18% GST';
    String selectedPaymentMode = 'UPI';

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5)),
                ],
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Record Business Expense",
                            style: TextStyle(color: textMain, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _buildInputField(
                        label: "EXPENSE CATEGORY",
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          items: ['Rent (Operational)', 'SaaS & Cloud', 'Utilities', 'Travel & Fuel', 'Office Supplies', 'Marketing & Ads'].map((cat) {
                            return DropdownMenuItem<String>(value: cat, child: Text(cat));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setModalState(() => selectedCategory = val);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        label: "SUBCATEGORY / DESCRIPTION",
                        child: TextFormField(
                          controller: subcategoryController,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Details required' : null,
                          decoration: const InputDecoration(hintText: "e.g. Office Space Rent or AWS Hosting", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        label: "PAYEE / MERCHANT PROFILE",
                        child: TextFormField(
                          controller: merchantController,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Merchant required' : null,
                          decoration: const InputDecoration(hintText: "e.g. Amazon Web Services", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildInputField(
                              label: "AMOUNT (INR)",
                              child: TextFormField(
                                controller: amountController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) return 'Required';
                                  final double? d = double.tryParse(val.trim());
                                  if (d == null || d <= 0) return 'Invalid';
                                  return null;
                                },
                                decoration: const InputDecoration(border: InputBorder.none, hintText: "0.00", contentPadding: EdgeInsets.zero),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInputField(
                              label: "GST PERCENTAGE",
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedGstRate,
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                items: ['0% Excluded', '5% GST', '12% GST', '18% GST', '28% GST'].map((rate) {
                                  return DropdownMenuItem<String>(value: rate, child: Text(rate));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedGstRate = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildInputField(
                              label: "PAYMENT MODE",
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedPaymentMode,
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                items: ['UPI', 'Bank Transfer', 'Corporate Card', 'Cash'].map((mode) {
                                  return DropdownMenuItem<String>(value: mode, child: Text(mode));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedPaymentMode = val);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInputField(
                              label: "REF / UPI REFERENCE",
                              child: TextFormField(
                                controller: refUpiController,
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                decoration: const InputDecoration(hintText: "e.g. airtel@upi", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: const Text("Cancel", style: TextStyle(color: textMain, fontWeight: FontWeight.w700, fontSize: 15)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    final double total = double.tryParse(amountController.text.trim()) ?? 0.0;
                                    
                                    double gstPct = 0.0;
                                    if (selectedGstRate.contains('5%')) {
                                      gstPct = 5.0;
                                    } else if (selectedGstRate.contains('12%')) {
                                      gstPct = 12.0;
                                    } else if (selectedGstRate.contains('18%')) {
                                      gstPct = 18.0;
                                    } else if (selectedGstRate.contains('28%')) {
                                      gstPct = 28.0;
                                    }

                                    final double itc = total * gstPct / (100.0 + gstPct);

                                    final newVoucher = ExpenseVoucher(
                                      voucherNo: "EXP-${1000 + 8820}",
                                      merchant: merchantController.text.trim(),
                                      category: selectedCategory,
                                      subcategory: subcategoryController.text.trim(),
                                      totalPaid: total,
                                      gstPercentage: gstPct,
                                      itcClaimed: double.parse(itc.toStringAsFixed(2)),
                                      paymentMode: selectedPaymentMode,
                                      refUpi: refUpiController.text.trim().isNotEmpty ? refUpiController.text.trim() : null,
                                      date: DateTime.now(),
                                    );

                                    parentContext.read<ExpensesBloc>().add(AddExpenseVoucher(newVoucher));

                                    Navigator.pop(context);

                                    ScaffoldMessenger.of(parentContext).showSnackBar(
                                      SnackBar(
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        content: Row(
                                          children: [
                                            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                'Settled & Posted Expense "${newVoucher.merchant}" for ${_formatCurrency(newVoucher.totalPaid)}!',
                                                style: const TextStyle(fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: primary,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: const Text("Settle & Post", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Beautiful & Responsive Drawer/Sheet for Staff Claim ---
  void _openLodgeClaimDrawer(BuildContext parentContext) {
    final TextEditingController employeeNameController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController amountController = TextEditingController();

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5)),
                ],
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Lodge Staff Claim",
                            style: TextStyle(color: textMain, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _buildInputField(
                        label: "EMPLOYEE PROFILE NAME",
                        child: TextFormField(
                          controller: employeeNameController,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Employee name required' : null,
                          decoration: const InputDecoration(hintText: "Karan Mehra (Inventory)", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        label: "TRAVEL / OUT-OF-POCKET DESCRIPTION",
                        child: TextFormField(
                          controller: descriptionController,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Claim description required' : null,
                          decoration: const InputDecoration(hintText: "Client Sample Box Dispatches", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        label: "CLAIM AMOUNT (INR)",
                        child: TextFormField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Required';
                            final double? d = double.tryParse(val.trim());
                            if (d == null || d <= 0) return 'Invalid';
                            return null;
                          },
                          decoration: const InputDecoration(border: InputBorder.none, hintText: "0.00", contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 32),

                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: const Text("Cancel", style: TextStyle(color: textMain, fontWeight: FontWeight.w700, fontSize: 15)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    final double total = double.tryParse(amountController.text.trim()) ?? 0.0;
                                    
                                    final newClaim = StaffClaim(
                                      id: const Uuid().v4(),
                                      employeeName: employeeNameController.text.trim(),
                                      description: descriptionController.text.trim(),
                                      amount: total,
                                      isApproved: false,
                                      date: DateTime.now(),
                                    );

                                    parentContext.read<ExpensesBloc>().add(AddStaffClaim(newClaim));

                                    Navigator.pop(context);

                                    ScaffoldMessenger.of(parentContext).showSnackBar(
                                      SnackBar(
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        content: Row(
                                          children: [
                                            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                'Lodged claim for "${newClaim.employeeName}" of ${_formatCurrency(newClaim.amount)}!',
                                                style: const TextStyle(fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: primary,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: const Text("Lodge Claim", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Helper Widget for Input Fields in Drawers ---
  Widget _buildInputField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: child,
        ),
      ],
    );
  }

  Widget _buildCompactStatCard({
    required String title,
    required String value,
    required IconData icon,
    required List<Color> gradient,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 12),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: textMain, size: 22),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          "Expenses & Costs",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.badge_rounded, color: accentPink, size: 20),
            tooltip: 'Lodge Claim',
            onPressed: () => _openLodgeClaimDrawer(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openRecordExpenseDrawer(context),
        backgroundColor: primary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
      ),
      body: BlocBuilder<ExpensesBloc, ExpensesState>(
        builder: (context, state) {
          if (state is ExpensesLoading) {
            return const Center(child: CircularProgressIndicator(color: primary));
          } else if (state is ExpensesError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: accentPink, size: 48),
                    const SizedBox(height: 16),
                    Text('Error loading expenses', style: TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(state.message, textAlign: TextAlign.center, style: TextStyle(color: textSub, fontSize: 14)),
                  ],
                ),
              ),
            );
          } else if (state is ExpensesLoaded) {
            final vouchers = state.vouchers;
            final claims = state.claims;

            final double totalOpsCosts = vouchers.fold(0.0, (sum, v) => sum + v.totalPaid);
            final double gstItc = vouchers.fold(0.0, (sum, v) => sum + v.itcClaimed);
            final int pendingStaffClaims = claims.where((c) => !c.isApproved).length;

            final List<Map<String, dynamic>> budgetsList = List.from(state.budgets);
            final List<Map<String, dynamic>> recurringsList = List.from(state.recurrings);

            final List<ExpenseVoucher> filteredVouchers = vouchers.where((v) {
              if (_searchQuery.isNotEmpty) {
                final q = _searchQuery.toLowerCase();
                if (!v.merchant.toLowerCase().contains(q) && !v.category.toLowerCase().contains(q) && !v.subcategory.toLowerCase().contains(q)) {
                  return false;
                }
              }
              if (_selectedCategoryFilter != 'All Categories' && v.category != _selectedCategoryFilter) {
                return false;
              }
              if (_selectedModeFilter != 'All Modes' && v.paymentMode != _selectedModeFilter) {
                return false;
              }
              return true;
            }).toList();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Premium 2x2 grid stats dashboard
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildCompactStatCard(
                        title: "Operations (MTD)",
                        value: _formatCurrency(totalOpsCosts),
                        icon: Icons.trending_down_rounded,
                        gradient: const [Color(0xFFBE185D), Color(0xFFEC4899)],
                      ),
                      _buildCompactStatCard(
                        title: "Input Credits (ITC)",
                        value: _formatCurrency(gstItc),
                        icon: Icons.percent_rounded,
                        gradient: const [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                      ),
                      _buildCompactStatCard(
                        title: "Pending Claims",
                        value: "$pendingStaffClaims Claims",
                        icon: Icons.timer_rounded,
                        gradient: const [Color(0xFF047857), Color(0xFF10B981)],
                      ),
                      _buildCompactStatCard(
                        title: "Active Recurrings",
                        value: "${recurringsList.length} Automations",
                        icon: Icons.schedule_rounded,
                        gradient: const [Color(0xFF6B21A8), Color(0xFF9333EA)],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildHorizontalTabMenu(),
                  _buildSelectedTabBody(filteredVouchers, claims, budgetsList, recurringsList),
                  const SizedBox(height: 40),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }



  Widget _buildHorizontalTabMenu() {
    final List<String> tabs = ['Registry', 'Recurring Subscriptions', 'Budget Limits', 'Staff Reimbursements'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: tabs.map((tab) {
          final bool isSelected = _activeTab == tab;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _activeTab = tab;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? primary : Colors.grey.shade200),
                  boxShadow: isSelected
                      ? [BoxShadow(color: primary.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))]
                      : null,
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    color: isSelected ? Colors.white : textSub,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSelectedTabBody(
    List<ExpenseVoucher> vouchers,
    List<StaffClaim> claims,
    List<Map<String, dynamic>> budgets,
    List<Map<String, dynamic>> recurrings,
  ) {
    if (_activeTab == 'Registry') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            _buildRegistryFilters(),
            const SizedBox(height: 16),
            if (vouchers.isEmpty)
              _buildEmptyRegistryState()
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vouchers.length,
                itemBuilder: (context, index) => _buildVoucherCard(vouchers[index]),
              ),
          ],
        ),
      );
    } else if (_activeTab == 'Staff Reimbursements') {
      return _buildStaffClaimsLayout(claims);
    } else if (_activeTab == 'Recurring Subscriptions') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: RecurringSubscriptionsLayout(subscriptions: recurrings),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DepartmentBudgetsLayout(budgets: budgets),
    );
  }

  Widget _buildRegistryFilters() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              style: const TextStyle(fontSize: 13, color: textMain, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                hintText: "Search category or payees...",
                hintStyle: TextStyle(color: textSub, fontSize: 13),
                border: InputBorder.none,
                icon: Icon(Icons.search_rounded, color: textSub, size: 20),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedCategoryFilter,
                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                    style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w600),
                    items: ['All Categories', 'Rent (Operational)', 'SaaS & Cloud', 'Utilities', 'Travel & Fuel', 'Office Supplies'].map((cat) {
                      return DropdownMenuItem<String>(value: cat, child: Text(cat, overflow: TextOverflow.ellipsis));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategoryFilter = val);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedModeFilter,
                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                    style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w600),
                    items: ['All Modes', 'UPI', 'Bank Transfer', 'Corporate Card', 'Cash'].map((mode) {
                      return DropdownMenuItem<String>(value: mode, child: Text(mode, overflow: TextOverflow.ellipsis));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedModeFilter = val);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyRegistryState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: const Column(
        children: [
          Icon(Icons.search_off_rounded, color: textSub, size: 48),
          SizedBox(height: 16),
          Text("No vouchers match filters", style: TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text("Try expanding your keyword query or resetting categories.", textAlign: TextAlign.center, style: TextStyle(color: textSub, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildVoucherCard(ExpenseVoucher v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                v.voucherNo,
                style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  v.paymentMode,
                  style: const TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v.merchant,
                      style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${v.category} • ${v.subcategory}",
                      style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatCurrency(v.totalPaid),
                style: const TextStyle(color: primary, fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFFF0FDFA), borderRadius: BorderRadius.circular(10)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.percent_rounded, color: Color(0xFF0D9488), size: 14),
                    const SizedBox(width: 6),
                    Text(
                      "GST Tax Claim (${v.gstPercentage.toInt()}%)",
                      style: const TextStyle(color: Color(0xFF0F766E), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Text(
                  _formatCurrency(v.itcClaimed),
                  style: const TextStyle(color: Color(0xFF0F766E), fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (v.refUpi != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                "Ref / UPI: ${v.refUpi}",
                style: const TextStyle(color: textSub, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStaffClaimsLayout(List<StaffClaim> claims) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "STAFF OUT-OF-POCKET CLAIMS",
            style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          if (claims.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
              child: const Center(child: Text("No claims found", style: TextStyle(color: textSub, fontSize: 13))),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: claims.length,
              itemBuilder: (context, index) {
                final claim = claims[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              claim.employeeName,
                              style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              claim.description,
                              style: const TextStyle(color: textSub, fontSize: 12, height: 1.4),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, color: textSub, size: 10),
                                const SizedBox(width: 4),
                                Text(
                                  _formatDate(claim.date),
                                  style: const TextStyle(color: textSub, fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatCurrency(claim.amount),
                            style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          if (claim.isApproved)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(8)),
                              child: const Text("APPROVED", style: TextStyle(color: Color(0xFF059669), fontSize: 10, fontWeight: FontWeight.w700)),
                            )
                          else
                            ElevatedButton(
                              onPressed: () {
                                context.read<ExpensesBloc>().add(ApproveStaffClaim(claim.id));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    content: Text('Claim approved for ${claim.employeeName}!'),
                                    backgroundColor: primary,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text("Approve", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
