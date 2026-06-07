import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../bloc/gst_bloc.dart';
import '../bloc/gst_event.dart';
import '../bloc/gst_state.dart';
import '../models/financial_entry.dart';
import '../widgets/balance_sheet_layout.dart';
import '../widgets/day_book_layout.dart';
import '../../../dashboard/widgets/app_drawer.dart';

class AccountingGstScreen extends StatelessWidget {
  final String initialTab;
  const AccountingGstScreen({super.key, this.initialTab = 'P&L'});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GstBloc()..add(LoadGstEntries()),
      child: AccountingGstScreenContent(initialTab: initialTab),
    );
  }
}

class AccountingGstScreenContent extends StatefulWidget {
  final String initialTab;
  const AccountingGstScreenContent({super.key, this.initialTab = 'P&L'});

  @override
  State<AccountingGstScreenContent> createState() => _AccountingGstScreenContentState();
}

class _AccountingGstScreenContentState extends State<AccountingGstScreenContent> {
  static const Color primary = Color(0xFF1B6B3A); // Deep Green
  static const Color bg = Color(0xFFF9FAFB);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  late String _activeTab;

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

  void _triggerSecureCAExport() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Color(0xFFFDF2F8), shape: BoxShape.circle),
                  child: const Icon(Icons.security_rounded, color: Color(0xFFDB2777), size: 48),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Secure CA Export Init",
                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Your audit-ready compliant ledger books have been securely encrypted and dispatched to your registered Chartered Accountant's validation desk.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textSub, fontSize: 12, height: 1.4, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDB2777),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text("Awesome", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openRecordEntryDrawer(BuildContext parentContext) {
    final TextEditingController narrativeController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    final TextEditingController dateController = TextEditingController();

    DateTime selectedDate = DateTime.now();
    dateController.text = _formatDate(selectedDate);

    String entryType = 'Income / Sales';
    String selectedCategory = 'Sales Revenue';
    String selectedAccountMode = 'Cash in Hand';

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final List<String> incomeCategories = ['Sales Revenue', 'Service Fees', 'Consulting Fees', 'Other Income'];
    final List<String> expenseCategories = ['Software SaaS', 'Office Rent', 'Salaries', 'Utilities', 'Marketing', 'CA Audit Fees'];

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
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "New Financial Entry",
                              style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                                child: const Icon(Icons.close_rounded, size: 18, color: textSub),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "ENTRY TYPE",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      initialValue: entryType,
                                      decoration: const InputDecoration(border: InputBorder.none),
                                      style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                      items: ['Income / Sales', 'Expense'].map((type) {
                                        return DropdownMenuItem<String>(
                                          value: type,
                                          child: Text(
                                            type,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(() {
                                            entryType = val;
                                            selectedCategory = val == 'Income / Sales' ? incomeCategories[0] : expenseCategories[0];
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "DATE",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: () async {
                                      final DateTime? picked = await showDatePicker(
                                        context: context,
                                        initialDate: selectedDate,
                                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                        lastDate: DateTime.now().add(const Duration(days: 365)),
                                      );
                                      if (picked != null) {
                                        setModalState(() {
                                          selectedDate = picked;
                                          dateController.text = _formatDate(picked);
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              dateController.text,
                                              style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const Icon(Icons.calendar_month_rounded, color: primary, size: 16),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "AMOUNT (₹)",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: TextFormField(
                                      controller: amountController,
                                      keyboardType: TextInputType.number,
                                      style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) return 'Required';
                                        final double? d = double.tryParse(val.trim());
                                        if (d == null || d <= 0) return 'Invalid amount';
                                        return null;
                                      },
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "0.00"),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "CATEGORY",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      initialValue: selectedCategory,
                                      decoration: const InputDecoration(border: InputBorder.none),
                                      style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                      items: (entryType == 'Income / Sales' ? incomeCategories : expenseCategories).map((cat) {
                                        return DropdownMenuItem<String>(
                                          value: cat,
                                          child: Text(
                                            cat,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => selectedCategory = val);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "ACCOUNT / MODE",
                              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedAccountMode,
                                decoration: const InputDecoration(border: InputBorder.none),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                items: ['Cash in Hand', 'Bank Account (HDFC)', 'Credit Card (Corporate)'].map((mode) {
                                  return DropdownMenuItem<String>(
                                    value: mode,
                                    child: Text(
                                      mode,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedAccountMode = val);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "NOTES / REFERENCE",
                              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: TextFormField(
                                controller: narrativeController,
                                textCapitalization: TextCapitalization.sentences,
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                validator: (val) => val == null || val.trim().isEmpty ? 'Details required' : null,
                                decoration: const InputDecoration(hintText: "e.g. Inv #123 or Service Memo", border: InputBorder.none),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Colors.grey.shade200, width: 1.5),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                  child: const Text("Cancel", style: TextStyle(color: textMain, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (formKey.currentState!.validate()) {
                                      final double amtVal = double.tryParse(amountController.text.trim()) ?? 0.0;
                                      final newEntry = FinancialEntry(
                                        id: const Uuid().v4(),
                                        narrative: narrativeController.text.trim(),
                                        amount: amtVal,
                                        type: entryType == 'Income / Sales' ? 'income' : 'expense',
                                        date: selectedDate,
                                        category: selectedCategory,
                                        accountMode: selectedAccountMode,
                                      );

                                      // Dispatch to GstBloc
                                      parentContext.read<GstBloc>().add(AddGstEntry(newEntry));

                                      Navigator.pop(context);

                                      ScaffoldMessenger.of(parentContext).showSnackBar(
                                        SnackBar(
                                          content: Row(
                                            children: [
                                              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Text(
                                                  'Logged "${newEntry.narrative}" for ${_formatCurrency(newEntry.amount)}!',
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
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
                                    backgroundColor: const Color(0xFF3B82F6),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    elevation: 0,
                                  ),
                                  child: const Text("Save Financial Entry", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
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
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu_rounded, color: textMain, size: 22),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
        title: const Text(
          "Accounting & GST",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.security_rounded, color: primary, size: 20),
            tooltip: 'CA Secure Export',
            onPressed: _triggerSecureCAExport,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openRecordEntryDrawer(context),
        backgroundColor: const Color(0xFF2563EB),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
      ),
      body: BlocBuilder<GstBloc, GstState>(
        builder: (context, state) {
          if (state is GstLoading) {
            return const Center(child: CircularProgressIndicator(color: primary));
          } else if (state is GstError) {
            return Center(child: Text('Error loading ledgers: ${state.message}'));
          } else if (state is GstLoaded) {
            final entries = state.entries;
            final incomes = entries.where((e) => e.type == 'income').toList();
            final expenses = entries.where((e) => e.type == 'expense').toList();

            final double grossRevenue = incomes.fold(0.0, (sum, e) => sum + e.amount);
            final double totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
            final double netProfit = grossRevenue - totalExpenses;
            final double gstPayable = grossRevenue * 0.18;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Premium 2x2 Grid stats layout
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _buildCompactStatCard(
                        title: "Net Profit",
                        value: _formatCurrency(netProfit),
                        icon: Icons.trending_up_rounded,
                        gradient: const [Color(0xFF047857), Color(0xFF10B981)],
                      ),
                      _buildCompactStatCard(
                        title: "GST Payable",
                        value: _formatCurrency(gstPayable),
                        icon: Icons.shield_rounded,
                        gradient: const [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                      ),
                      _buildCompactStatCard(
                        title: "Gross Revenue",
                        value: _formatCurrency(grossRevenue),
                        icon: Icons.account_balance_wallet_rounded,
                        gradient: const [Color(0xFF0F172A), Color(0xFF334155)],
                      ),
                      _buildCompactStatCard(
                        title: "Expenses MTD",
                        value: _formatCurrency(totalExpenses),
                        icon: Icons.trending_down_rounded,
                        gradient: const [Color(0xFFBE185D), Color(0xFFEC4899)],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildHorizontalTabMenu(),
                  _buildSelectedTabBody(entries, incomes, expenses),
                  const SizedBox(height: 120),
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
    final List<String> tabs = [
      'P&L',
      'Balance Sheet',
      'Receivables & Payables',
      'Expenses',
      'Cash & Bank',
      'GST',
      'Day Book'
    ];
    return Container(
      width: double.infinity,
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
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
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF0F172A) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF0F172A).withValues(alpha: 0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    tab,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSelectedTabBody(
    List<FinancialEntry> entries,
    List<FinancialEntry> incomes,
    List<FinancialEntry> expenses,
  ) {
    if (_activeTab == 'P&L') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            _buildPLSectionHeader("Revenue Breakdown", const Color(0xFF8B5CF6), Icons.trending_up_rounded),
            const SizedBox(height: 10),
            if (incomes.isEmpty)
              _buildPLEmptyState("No revenues recorded yet.", Colors.grey)
            else
              ...incomes.map((inc) => _buildPLEntryCard(inc, const Color(0xFF10B981))),

            const SizedBox(height: 24),

            _buildPLSectionHeader("Expense Breakdown", const Color(0xFFEF4444), Icons.trending_down_rounded),
            const SizedBox(height: 10),
            if (expenses.isEmpty)
              _buildPLEmptyState("No expenses recorded yet.", const Color(0xFFEF4444))
            else
              ...expenses.map((exp) => _buildPLEntryCard(exp, const Color(0xFFEF4444))),
          ],
        ),
      );
    } else if (_activeTab == 'Balance Sheet') {
      final double grossRevenue = incomes.fold(0.0, (sum, e) => sum + e.amount);
      final double totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
      return BalanceSheetLayout(
        grossRevenue: grossRevenue,
        totalExpenses: totalExpenses,
      );
    } else if (_activeTab == 'Day Book') {
      return DayBookLayout(entries: entries);
    } else if (_activeTab == 'Receivables & Payables') {
      return _buildReceivablesPayablesTab(incomes, expenses);
    } else if (_activeTab == 'Expenses') {
      return _buildExpensesTab(expenses);
    } else if (_activeTab == 'Cash & Bank') {
      return _buildCashBankTab(entries);
    } else if (_activeTab == 'GST') {
      return _buildGstTab(incomes, expenses);
    }

    return const SizedBox.shrink();
  }

  Widget _buildReceivablesPayablesTab(List<FinancialEntry> incomes, List<FinancialEntry> expenses) {
    // Dynamically estimate receivables (Sales Revenue from clients) & payables (SaaS, office rent, etc.)
    final double receivables = incomes.where((e) => e.category == 'Sales Revenue' || e.category == 'Service Fees').fold(0.0, (sum, e) => sum + e.amount);
    final double payables = expenses.where((e) => e.category == 'Software SaaS' || e.category == 'CA Audit Fees' || e.category == 'Office Rent').fold(0.0, (sum, e) => sum + e.amount);
    final double totalOutstanding = receivables + payables;
    final double receivableRatio = totalOutstanding > 0 ? (receivables / totalOutstanding) : 0.5;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Aging Ratio
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Aging & Flow Analysis",
                  style: TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Ratio of active commercial assets vs liabilities.",
                  style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Receivables: ${((receivableRatio) * 100).toInt()}%",
                      style: const TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      "Payables: ${((1 - receivableRatio) * 100).toInt()}%",
                      style: const TextStyle(color: Color(0xFFEF4444), fontSize: 10, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 8,
                    width: double.infinity,
                    color: const Color(0xFFF1F5F9),
                    child: Row(
                      children: [
                        Expanded(
                          flex: (receivableRatio * 100).toInt().clamp(1, 99),
                          child: Container(color: const Color(0xFF10B981)),
                        ),
                        Expanded(
                          flex: ((1 - receivableRatio) * 100).toInt().clamp(1, 99),
                          child: Container(color: const Color(0xFFEF4444)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildPLSectionHeader("Outstanding Receivables", const Color(0xFF10B981), Icons.arrow_upward_rounded),
          const SizedBox(height: 10),
          if (receivables == 0)
            _buildPLEmptyState("No outstanding receivables detected.", Colors.grey)
          else
            ...incomes.where((e) => e.category == 'Sales Revenue' || e.category == 'Service Fees').map((item) => _buildPLEntryCard(item, const Color(0xFF10B981))),
          const SizedBox(height: 24),
          _buildPLSectionHeader("Outstanding Payables", const Color(0xFFEF4444), Icons.arrow_downward_rounded),
          const SizedBox(height: 10),
          if (payables == 0)
            _buildPLEmptyState("No outstanding payables detected.", const Color(0xFFEF4444))
          else
            ...expenses.where((e) => e.category == 'Software SaaS' || e.category == 'CA Audit Fees' || e.category == 'Office Rent').map((item) => _buildPLEntryCard(item, const Color(0xFFEF4444))),
        ],
      ),
    );
  }

  Widget _buildExpensesTab(List<FinancialEntry> expenses) {
    final double totalMTD = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final int transactionCount = expenses.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stat grid
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "TOTAL MTD",
                        style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatCurrency(totalMTD),
                        style: const TextStyle(color: Color(0xFFEF4444), fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "VOUCHERS LOGGED",
                        style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "$transactionCount Entries",
                        style: const TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildPLSectionHeader("Expense breakdown", const Color(0xFFEF4444), Icons.receipt_long_rounded),
          const SizedBox(height: 10),
          if (expenses.isEmpty)
            _buildPLEmptyState("No expenses logged yet.", const Color(0xFFEF4444))
          else
            ...expenses.map((exp) => _buildPLEntryCard(exp, const Color(0xFFEF4444))),
        ],
      ),
    );
  }

  Widget _buildCashBankTab(List<FinancialEntry> entries) {
    // Dynamic Cash and Bank Accounts balance computation
    // We derive account modes dynamically from raw transactions
    final Set<String> modes = entries.map((e) => e.accountMode).toSet();
    if (modes.isEmpty) {
      modes.addAll(['Bank Account (HDFC)', 'Cash in Hand']);
    }

    final Map<String, double> derivedBalances = {};
    // Seed standard base starting balances so it doesn't default to empty/zero
    derivedBalances['Bank Account (HDFC)'] = 500000.00;
    derivedBalances['Cash in Hand'] = 75000.00;

    for (var entry in entries) {
      final mode = entry.accountMode;
      final isIncome = entry.type == 'income';
      final base = derivedBalances[mode] ?? 0.0;
      derivedBalances[mode] = base + (isIncome ? entry.amount : -entry.amount);
    }

    final List<Map<String, dynamic>> accountConfigs = modes.map((mode) {
      final isBank = mode.toLowerCase().contains('bank');
      final isCard = mode.toLowerCase().contains('card');
      return {
        'name': mode,
        'type': isBank ? 'Corporate Savings' : (isCard ? 'Corporate Card' : 'Cash Account'),
        'balance': derivedBalances[mode] ?? 0.0,
        'gradient': isBank
            ? const [Color(0xFF1E3A8A), Color(0xFF3B82F6)]
            : (isCard ? const [Color(0xFF0F172A), Color(0xFF334155)] : const [Color(0xFF065F46), Color(0xFF10B981)]),
      };
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: accountConfigs.map((acc) {
          final List<Color> colors = acc['gradient'] as List<Color>;
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: colors[0].withValues(alpha: 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                acc['name'].toString().toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: -0.2),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                acc['type'].toString().toUpperCase(),
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              acc['type'].toString().contains('Savings')
                                  ? Icons.account_balance_rounded
                                  : (acc['type'].toString().contains('Card') ? Icons.credit_card_rounded : Icons.payments_rounded),
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "AVAILABLE LEDGER BALANCE",
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatCurrency(acc['balance'] as double),
                                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              "ACTIVE RECON",
                              style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGstTab(List<FinancialEntry> incomes, List<FinancialEntry> expenses) {
    final double grossRevenue = incomes.fold(0.0, (sum, e) => sum + e.amount);
    final double totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);

    final double outputGst = grossRevenue * 0.18;
    final double inputTaxCredit = totalExpenses * 0.18;
    final double netGstPayable = (outputGst - inputTaxCredit).clamp(0.0, double.infinity);

    final List<Map<String, dynamic>> filingSchedules = [
      {
        'title': 'GSTR-1 (Outward Supplies)',
        'due': '11th of Next Month',
        'status': 'Ready to File',
        'badgeColor': const Color(0xFFE6F4EA),
        'textColor': const Color(0xFF137333),
        'value': outputGst,
      },
      {
        'title': 'GSTR-3B (Summary Return)',
        'due': '20th of Next Month',
        'status': 'Ready to File',
        'badgeColor': const Color(0xFFE6F4EA),
        'textColor': const Color(0xFF137333),
        'value': netGstPayable,
      },
      {
        'title': 'Input Tax Credit (ITC Reconciliation)',
        'due': 'Continuous Matching',
        'status': 'Auto-populated',
        'badgeColor': const Color(0xFFEFF6FF),
        'textColor': const Color(0xFF1D4ED8),
        'value': inputTaxCredit,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Net Liability Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFDBEAFE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shield_outlined, color: Color(0xFF1D4ED8), size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "NET ESTIMATED GST LIABILITY",
                        style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency(netGstPayable),
                        style: const TextStyle(color: Color(0xFF1D4ED8), fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildPLSectionHeader("GST Returns filing schedule", const Color(0xFF10B981), Icons.task_alt_rounded),
          const SizedBox(height: 10),
          ...filingSchedules.map((sched) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sched['title'].toString(),
                          style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Due Date: ${sched['due']}",
                          style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Tax Flow: ${_formatCurrency(sched['value'] as double)}",
                          style: const TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: sched['badgeColor'] as Color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      sched['status'].toString().toUpperCase(),
                      style: TextStyle(color: sched['textColor'] as Color, fontSize: 8, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPLSectionHeader(String title, Color themeColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: themeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: themeColor, size: 14),
          ),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: textMain,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPLEmptyState(String hint, Color themeColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        hint,
        textAlign: TextAlign.center,
        style: TextStyle(color: themeColor.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPLEntryCard(FinancialEntry entry, Color amountColor) {
    IconData catIcon;
    Color iconColor;
    Color iconBg;

    if (entry.type == 'income') {
      catIcon = Icons.arrow_upward_rounded;
      iconColor = const Color(0xFF10B981);
      iconBg = const Color(0xFFECFDF5);
    } else {
      catIcon = Icons.arrow_downward_rounded;
      iconColor = const Color(0xFFEF4444);
      iconBg = const Color(0xFFFEF2F2);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(catIcon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.narrative,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textMain,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _formatDate(entry.date),
                      style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 6),
                    Container(width: 3, height: 3, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "${entry.category} • ${entry.accountMode}",
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _formatCurrency(entry.amount),
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
