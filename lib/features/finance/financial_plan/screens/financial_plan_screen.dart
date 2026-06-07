import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/financial_plan_bloc.dart';
import '../bloc/financial_plan_event.dart';
import '../bloc/financial_plan_state.dart';
import '../models/business_plan.dart';
import '../models/business_plan_item.dart';

class FinancialPlanScreen extends StatelessWidget {
  const FinancialPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FinancialPlanBloc()..add(LoadFinancialPlans()),
      child: const FinancialPlanContent(),
    );
  }
}

class FinancialPlanContent extends StatefulWidget {
  const FinancialPlanContent({super.key});

  @override
  State<FinancialPlanContent> createState() => _FinancialPlanContentState();
}

class _FinancialPlanContentState extends State<FinancialPlanContent> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // Design Tokens
  static const Color primary = Color(0xFF1B6B3A);
  static const Color primaryDark = Color(0xFF064E3B);
  static const Color secondary = Color(0xFF10B981);
  static const Color bg = Color(0xFFF0F9F4);
  static const Color surface = Colors.white;
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF475569);

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text(
          "Strategic Planning",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: () {
              context.read<FinancialPlanBloc>().add(LoadFinancialPlans());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Stat Grid Header Banner
            _buildStatsHeader(),
            // Search Input Row
            _buildSearchRow(),
            // Plans List Area
            Expanded(
              child: BlocBuilder<FinancialPlanBloc, FinancialPlanState>(
                builder: (context, state) {
                  if (state is FinancialPlanLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(secondary),
                      ),
                    );
                  } else if (state is FinancialPlanError) {
                    return _buildErrorState(state.message);
                  } else if (state is FinancialPlanLoaded) {
                    return _buildPlansList(state.plans);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreatePlanSheet(context),
        backgroundColor: secondary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          "New Strategic Plan",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader() {
    return BlocBuilder<FinancialPlanBloc, FinancialPlanState>(
      builder: (context, state) {
        int activeCount = 0;
        int draftCount = 0;
        double totalCapital = 0.0;
        int totalMilestones = 0;

        if (state is FinancialPlanLoaded) {
          activeCount = state.plans.where((p) => p.status == 'Active').length;
          draftCount = state.plans.where((p) => p.status == 'Draft').length;
          totalCapital = state.plans.fold(0.0, (sum, p) => sum + p.totalBudget);
          totalMilestones = state.plans.length; // Simplified milestone aggregate
        }

        return Container(
          padding: const EdgeInsets.all(16),
          color: primary,
          child: Column(
            children: [
              Row(
                children: [
                  // Active initiatives
                  Expanded(
                    child: _buildHeaderStatCard(
                      "ACTIVE PROJECTS",
                      "$activeCount Plans",
                      Colors.green.shade100,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Total budget capital
                  Expanded(
                    child: _buildHeaderStatCard(
                      "PROJECTED CAPITAL",
                      "₹${NumberFormat('#,##,##0').format(totalCapital)}",
                      Colors.teal.shade100,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Drafting count
                  Expanded(
                    child: _buildHeaderStatCard(
                      "DRAFTING PHASE",
                      "$draftCount Drafts",
                      Colors.blue.shade100,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Milestones due
                  Expanded(
                    child: _buildHeaderStatCard(
                      "TOTAL INITIATIVES",
                      "$totalMilestones Plans",
                      Colors.lightGreen.shade100,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderStatCard(String label, String value, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: textSub, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: "Search strategic initiatives...",
                  hintStyle: TextStyle(
                    color: textSub,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
                style: const TextStyle(
                  color: textMain,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            if (_searchQuery.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear_rounded, color: textSub, size: 18),
                onPressed: () => _searchController.clear(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlansList(List<BusinessPlan> plans) {
    final filtered = plans
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (filtered.isEmpty) {
      return _buildEmptyState(
        "No Active Plans Found",
        "Start your first strategic financial plan to project capital targets and plan cash flows.",
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final plan = filtered[index];
        final startFmt = DateFormat('dd MMM yy').format(plan.startDate);
        final endFmt = DateFormat('dd MMM yy').format(plan.endDate);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Icon badge
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [secondary, primary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  // Plan details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.name,
                          style: const TextStyle(
                            color: textMain,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, color: textSub, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              "$startFmt — $endFmt",
                              style: const TextStyle(
                                color: textSub,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Status Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: plan.status == 'Active' ? const Color(0xFFF0FDF4) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: plan.status == 'Active' ? const Color(0xFFDCF2E4) : const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      plan.status.toUpperCase(),
                      style: TextStyle(
                        color: plan.status == 'Active' ? primary : textSub,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Description
              if (plan.description.isNotEmpty) ...[
                Text(
                  plan.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textSub,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              const Divider(height: 1),
              const SizedBox(height: 12),
              // Budget and actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "PLANNED CAPITAL",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "₹${NumberFormat('#,##,##0.00').format(plan.totalBudget)}",
                        style: const TextStyle(
                          color: primaryDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _confirmDeletePlan(context, plan.id, plan.name),
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.red.shade50,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _openPlanDetails(context, plan),
                        icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 18),
                        label: const Text("Manage Items", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeletePlan(BuildContext parentContext, int id, String title) {
    showDialog(
      context: parentContext,
      builder: (diagContext) => AlertDialog(
        title: const Text("Delete Strategic Plan Initiative?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to permanently discard the strategic plan '$title'? This drops all internal milestones."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(diagContext);
              parentContext.read<FinancialPlanBloc>().add(DeleteFinancialPlan(id));
              ScaffoldMessenger.of(parentContext).showSnackBar(
                SnackBar(
                  content: Text("Plan initiative '$title' discarded!"),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Delete Initiative", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _openCreatePlanSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: parentContext.read<FinancialPlanBloc>(),
        child: const CreateStrategicPlanSheet(),
      ),
    );
  }

  void _openPlanDetails(BuildContext parentContext, BusinessPlan plan) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: parentContext.read<FinancialPlanBloc>(),
        child: StrategicPlanDetailsSheet(plan: plan),
      ),
    );
  }

  Widget _buildEmptyState(String title, String desc) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.track_changes_rounded, size: 40, color: primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: textMain,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textSub,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 44),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: textSub, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<FinancialPlanBloc>().add(LoadFinancialPlans());
              },
              style: ElevatedButton.styleFrom(backgroundColor: primary),
              child: const Text("Retry Server Probe", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Create Strategic Plan bottom form modal ---
class CreateStrategicPlanSheet extends StatefulWidget {
  const CreateStrategicPlanSheet({super.key});

  @override
  State<CreateStrategicPlanSheet> createState() => _CreateStrategicPlanSheetState();
}

class _CreateStrategicPlanSheetState extends State<CreateStrategicPlanSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 365));
  String _status = "Draft";
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final double budget = double.tryParse(_budgetController.text.trim()) ?? 0.0;

    setState(() => _isSaving = true);
    try {
      context.read<FinancialPlanBloc>().add(
            CreateFinancialPlan(
              name: _nameController.text.trim(),
              description: _descController.text.trim(),
              startDate: DateFormat('yyyy-MM-dd').format(_startDate),
              endDate: DateFormat('yyyy-MM-dd').format(_endDate),
              totalBudget: budget,
              status: _status,
            ),
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Strategic plan initiative saved successfully!"),
          backgroundColor: Color(0xFF1B6B3A),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Strategic save failed: $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Initialize Strategic Plan",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF064E3B)),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                children: [
                  // Title
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: "Plan Title",
                      hintText: "e.g. FY 2026 Operations Budget",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.title_rounded),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 14),
                  // Strategy
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Strategy Objectives",
                      hintText: "Outline the key objectives for this strategic period...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Budget & Status Row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _budgetController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: "Capital Budget (₹)",
                            hintText: "0.00",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _status,
                          decoration: InputDecoration(
                            labelText: "Plan Status",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: const [
                            DropdownMenuItem(value: "Draft", child: Text("Draft")),
                            DropdownMenuItem(value: "Active", child: Text("Active")),
                          ],
                          onChanged: (val) => setState(() => _status = val ?? "Draft"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "STRATEGIC TIMEFRAME",
                    style: TextStyle(
                      color: _FinancialPlanContentState.textSub,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Start & End Date picker row
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: DateTime(2025),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() => _startDate = picked);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Start Date", style: TextStyle(color: _FinancialPlanContentState.textSub, fontSize: 10)),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd MMM yyyy').format(_startDate),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: _FinancialPlanContentState.textMain),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _endDate,
                              firstDate: DateTime(2025),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() => _endDate = picked);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("End Date", style: TextStyle(color: _FinancialPlanContentState.textSub, fontSize: 10)),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd MMM yyyy').format(_endDate),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: _FinancialPlanContentState.textMain),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.grey.shade50,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _FinancialPlanContentState.secondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSaving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                        : const Text("Create Strategic Plan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Plan details sheet for itemization under specific plan ---
class StrategicPlanDetailsSheet extends StatefulWidget {
  final BusinessPlan plan;
  const StrategicPlanDetailsSheet({required this.plan, super.key});

  @override
  State<StrategicPlanDetailsSheet> createState() => _StrategicPlanDetailsSheetState();
}

class _StrategicPlanDetailsSheetState extends State<StrategicPlanDetailsSheet> {
  @override
  void initState() {
    super.initState();
    // Dispatch query to fetch plan sub items
    context.read<FinancialPlanBloc>().add(LoadFinancialPlanItems(widget.plan.id));
  }

  void _openAddItemForm() {
    showDialog(
      context: context,
      builder: (diagContext) {
        final formKey = GlobalKey<FormState>();
        final TextEditingController categoryCtrl = TextEditingController();
        final TextEditingController descCtrl = TextEditingController();
        final TextEditingController amountCtrl = TextEditingController();
        String type = "expense"; // expense, income, milestone
        DateTime date = DateTime.now();

        return AlertDialog(
          title: const Text("Add Plan Milestone", style: TextStyle(fontWeight: FontWeight.bold)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: "Milestone Type"),
                    items: const [
                      DropdownMenuItem(value: "income", child: Text("Income Goal")),
                      DropdownMenuItem(value: "expense", child: Text("Budget Outflow")),
                      DropdownMenuItem(value: "milestone", child: Text("Progress Goal")),
                    ],
                    onChanged: (val) => type = val ?? "expense",
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: categoryCtrl,
                    decoration: const InputDecoration(labelText: "Category", hintText: "e.g. Server costs, Marketing"),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: "Strategy Note"),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Budget Allocation (₹)"),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(diagContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final double amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;

                context.read<FinancialPlanBloc>().add(
                      AddFinancialPlanItem(
                        planId: widget.plan.id,
                        type: type,
                        category: categoryCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        amount: amt,
                        date: DateFormat('yyyy-MM-dd').format(date),
                      ),
                    );

                Navigator.pop(diagContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Plan item created!"),
                    backgroundColor: _FinancialPlanContentState.primary,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: _FinancialPlanContentState.secondary),
              child: const Text("Add", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final startFmt = DateFormat('EEEE, dd MMMM yyyy').format(widget.plan.startDate);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Allocation Ledger",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _FinancialPlanContentState.primary),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  widget.plan.name,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _FinancialPlanContentState.textMain),
                ),
                const SizedBox(height: 4),
                Text(
                  startFmt,
                  style: const TextStyle(color: _FinancialPlanContentState.textSub, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                // Summary Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text("BUDGET CAP", style: TextStyle(color: _FinancialPlanContentState.textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text("₹${widget.plan.totalBudget}", style: const TextStyle(color: _FinancialPlanContentState.primary, fontSize: 14, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      Column(
                        children: [
                          const Text("STATUS", style: TextStyle(color: _FinancialPlanContentState.textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(widget.plan.status, style: const TextStyle(color: _FinancialPlanContentState.textMain, fontSize: 14, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "BUDGET ALLOCATIONS & GOALS",
                      style: TextStyle(color: _FinancialPlanContentState.textSub, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                    TextButton.icon(
                      onPressed: _openAddItemForm,
                      icon: const Icon(Icons.add, size: 14, color: _FinancialPlanContentState.secondary),
                      label: const Text("Add Goal", style: TextStyle(color: _FinancialPlanContentState.secondary, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BlocBuilder<FinancialPlanBloc, FinancialPlanState>(
                  builder: (context, state) {
                    if (state is FinancialPlanLoaded) {
                      final List<BusinessPlanItem> items = state.planItems[widget.plan.id] ?? [];
                      if (items.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text(
                              "No strategic allocations defined for this period yet.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 12.5),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: items.map((item) {
                          final isIncome = item.type == 'income';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade100),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: isIncome ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
                                    color: isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.category,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _FinancialPlanContentState.textMain),
                                      ),
                                      if (item.description.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          item.description,
                                          style: const TextStyle(color: _FinancialPlanContentState.textSub, fontSize: 11),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Text(
                                  "₹${NumberFormat('#,##,##0.00').format(item.amount)}",
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: _FinancialPlanContentState.textMain),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ],
            ),
          ),
          // Action button bottom row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            color: Colors.grey.shade50,
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _FinancialPlanContentState.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text("Close Details", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
