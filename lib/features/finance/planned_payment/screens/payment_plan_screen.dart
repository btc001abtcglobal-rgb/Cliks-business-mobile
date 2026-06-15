import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/planned_payment_bloc.dart';
import '../bloc/planned_payment_event.dart';
import '../bloc/planned_payment_state.dart';
import '../models/planned_payment.dart';

class PaymentPlanScreen extends StatelessWidget {
  const PaymentPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PlannedPaymentBloc()..add(LoadPlannedPayments()),
      child: const PaymentPlanContent(),
    );
  }
}

class PaymentPlanContent extends StatefulWidget {
  const PaymentPlanContent({super.key});

  @override
  State<PaymentPlanContent> createState() => _PaymentPlanContentState();
}

class _PaymentPlanContentState extends State<PaymentPlanContent> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _filterType = "all"; // all, SEND, RECEIVE

  // Design Tokens
  static const Color primary = Color(0xFF1B6B3A);
  static const Color secondary = Color(0xFF10B981);
  static const Color bg = Color(0xFFF0F9F4);
  static const Color surface = Colors.white;
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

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
      resizeToAvoidBottomInset: true,
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text(
          "Payment Planner",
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
              context.read<PlannedPaymentBloc>().add(LoadPlannedPayments());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Stats Panel
            _buildStatsHeader(),
            // Search & Filter Header
            _buildSearchAndFilters(),
            // Main List Content
            Expanded(
              child: BlocBuilder<PlannedPaymentBloc, PlannedPaymentState>(
                builder: (context, state) {
                  if (state is PlannedPaymentLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(secondary),
                      ),
                    );
                  } else if (state is PlannedPaymentError) {
                    return _buildErrorState(state.message);
                  } else if (state is PlannedPaymentLoaded) {
                    return _buildPaymentsList(state.payments);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSchedulePaymentSheet(context),
        backgroundColor: secondary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          "Schedule Payment",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader() {
    return BlocBuilder<PlannedPaymentBloc, PlannedPaymentState>(
      builder: (context, state) {
        int totalScheduled = 0;
        double toSend = 0.0;
        double toReceive = 0.0;
        int pendingTask = 0;

        if (state is PlannedPaymentLoaded) {
          totalScheduled = state.payments.length;
          toSend = state.payments
              .where((p) => p.type == 'SEND' && p.status != 'paid')
              .fold(0.0, (sum, p) => sum + p.amount);
          toReceive = state.payments
              .where((p) => p.type == 'RECEIVE' && p.status != 'paid')
              .fold(0.0, (sum, p) => sum + p.amount);
          pendingTask = state.payments.where((p) => p.status != 'paid').length;
        }

        return Container(
          padding: const EdgeInsets.all(16),
          color: primary,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildHeaderStatCard(
                      "TOTAL SCHEDULED",
                      "$totalScheduled Items",
                      Colors.green.shade100,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildHeaderStatCard(
                      "PENDING TASKS",
                      "$pendingTask Items",
                      Colors.amber.shade100,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildHeaderStatCard(
                      "TO SEND",
                      "₹${NumberFormat('#,##,##0').format(toSend)}",
                      Colors.red.shade100,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildHeaderStatCard(
                      "TO RECEIVE",
                      "₹${NumberFormat('#,##,##0').format(toReceive)}",
                      Colors.green.shade100,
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

  Widget _buildHeaderStatCard(String label, String value, Color statusColor) {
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

  Widget _buildSearchAndFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Column(
        children: [
          // Search box
          Container(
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
                      hintText: "Search schedules...",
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
          const SizedBox(height: 12),
          // Filter Row
          Row(
            children: [
              _buildFilterChip("all", "All"),
              const SizedBox(width: 8),
              _buildFilterChip("SEND", "Sending"),
              const SizedBox(width: 8),
              _buildFilterChip("RECEIVE", "Receiving"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String type, String label) {
    final bool isSelected = _filterType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _filterType = type);
      },
      selectedColor: primary.withValues(alpha: 0.1),
      labelStyle: TextStyle(
        color: isSelected ? primary : textMain,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12.5,
      ),
      backgroundColor: const Color(0xFFF1F5F9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: isSelected ? primary : Colors.transparent),
      ),
    );
  }

  Widget _buildPaymentsList(List<PlannedPayment> payments) {
    final filtered = payments.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesType = _filterType == 'all' || p.type == _filterType;
      return matchesSearch && matchesType;
    }).toList();

    if (filtered.isEmpty) {
      return _buildEmptyState(
        "No Scheduled Payments",
        "Add upcoming transfers or collections to secure your revenue flows and notify partners.",
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final payment = filtered[index];
        final dueFmt = DateFormat('dd MMMM yyyy').format(payment.dueDate);
        final isSend = payment.type == 'SEND';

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
          child: Row(
            children: [
              // Direction Icon badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isSend ? const Color(0xFFFEE2E2) : const Color(0xFFDCF2E4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isSend ? Icons.arrow_outward_rounded : Icons.south_west_rounded,
                  color: isSend ? Colors.redAccent : primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              // Payment Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.name,
                      style: const TextStyle(
                        color: textMain,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.access_time_rounded, color: textSub, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              dueFmt,
                              style: const TextStyle(
                                color: textSub,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        // Status tag
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: payment.status == 'paid' ? const Color(0xFFDCF2E4) : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            payment.status.toUpperCase(),
                            style: TextStyle(
                              color: payment.status == 'paid' ? primary : Colors.amber.shade800,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Value and Action Items
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "₹${NumberFormat('#,##,##0.00').format(payment.amount)}",
                    style: TextStyle(
                      color: isSend ? Colors.redAccent : secondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Mark Paid (Only if pending)
                      if (payment.status != 'paid') ...[
                        IconButton(
                          onPressed: () {
                            context.read<PlannedPaymentBloc>().add(MarkPlannedPaymentPaid(payment.id));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Marked payment as PAID successfully!"),
                                backgroundColor: Color(0xFF1B6B3A),
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.green),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.green.shade50,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            minimumSize: const Size(28, 28),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      // Discard / Cancel
                      IconButton(
                        onPressed: () => _confirmDeletePayment(context, payment.id, payment.name),
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.red.shade50,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          minimumSize: const Size(28, 28),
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

  void _confirmDeletePayment(BuildContext parentContext, int id, String title) {
    showDialog(
      context: parentContext,
      builder: (diagContext) => AlertDialog(
        title: const Text("Cancel Scheduled Payment?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to permanently discard the scheduled payment entry '$title'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text("Keep Entry"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(diagContext);
              parentContext.read<PlannedPaymentBloc>().add(DeletePlannedPayment(id));
              ScaffoldMessenger.of(parentContext).showSnackBar(
                SnackBar(
                  content: Text("Scheduled payment '$title' cancelled!"),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Cancel Payment", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _openSchedulePaymentSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: parentContext.read<PlannedPaymentBloc>(),
        child: const CreatePlannedPaymentSheet(),
      ),
    );
  }

  Widget _buildEmptyState(String title, String desc) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.event_note_rounded, size: 40, color: primary),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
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
    );
  }

  Widget _buildErrorState(String message) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      children: [
        const Center(
          child: Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 44),
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: textSub, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton(
            onPressed: () {
              context.read<PlannedPaymentBloc>().add(LoadPlannedPayments());
            },
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            child: const Text("Retry Server Probe", style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}

// --- Schedule Payment form sheet ---
class CreatePlannedPaymentSheet extends StatefulWidget {
  const CreatePlannedPaymentSheet({super.key});

  @override
  State<CreatePlannedPaymentSheet> createState() => _CreatePlannedPaymentSheetState();
}

class _CreatePlannedPaymentSheetState extends State<CreatePlannedPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  String _type = "SEND"; // SEND, RECEIVE
  DateTime _dueDate = DateTime.now();
  int? _selectedPersonId;
  String _category = "General";
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final double amount = double.tryParse(_amountController.text.trim()) ?? 0.0;

    setState(() => _isSaving = true);
    try {
      context.read<PlannedPaymentBloc>().add(
            CreatePlannedPayment(
              name: _nameController.text.trim(),
              amount: amount,
              dueDate: DateFormat('yyyy-MM-dd').format(_dueDate),
              type: _type,
              category: _category,
              personId: _selectedPersonId,
              description: _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
            ),
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Scheduled payment added!"),
          backgroundColor: Color(0xFF1B6B3A),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Scheduling failed: $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                    "Schedule Payment",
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
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Direction selector
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _type = "SEND"),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _type == 'SEND' ? const Color(0xFFFEF2F2) : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: _type == 'SEND' ? Colors.redAccent : Colors.grey.shade300, width: _type == 'SEND' ? 2 : 1),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.arrow_outward_rounded, color: _type == 'SEND' ? Colors.redAccent : Colors.grey),
                                      const SizedBox(width: 6),
                                      Text("I am Sending", style: TextStyle(fontWeight: FontWeight.bold, color: _type == 'SEND' ? Colors.redAccent : Colors.grey)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _type = "RECEIVE"),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _type == 'RECEIVE' ? const Color(0xFFF0FDF4) : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: _type == 'RECEIVE' ? _PaymentPlanContentState.secondary : Colors.grey.shade300, width: _type == 'RECEIVE' ? 2 : 1),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.south_west_rounded, color: _type == 'RECEIVE' ? _PaymentPlanContentState.secondary : Colors.grey),
                                      const SizedBox(width: 6),
                                      Text("I am Receiving", style: TextStyle(fontWeight: FontWeight.bold, color: _type == 'RECEIVE' ? _PaymentPlanContentState.secondary : Colors.grey)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Narrative Name
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: "Reference Name",
                            hintText: "e.g. Rent, Freelance Payment",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: const Icon(Icons.title_rounded),
                          ),
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 14),
                        // People selectDropdown (Contact linking)
                        BlocBuilder<PlannedPaymentBloc, PlannedPaymentState>(
                          builder: (context, state) {
                            List<Map<String, dynamic>> people = [];
                            if (state is PlannedPaymentLoaded) {
                              people = state.people;
                            }
                            return DropdownButtonFormField<int?>(
                              initialValue: _selectedPersonId,
                              decoration: InputDecoration(
                                labelText: "Link to Person (Optional)",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                prefixIcon: const Icon(Icons.person_outline_rounded),
                              ),
                              items: [
                                const DropdownMenuItem(value: null, child: Text("None")),
                                ...people.map((p) => DropdownMenuItem(
                                      value: p['id'] as int,
                                      child: Text(p['name'] as String),
                                    )),
                              ],
                              onChanged: (val) => setState(() => _selectedPersonId = val),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        // Amount & Category Row
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _amountController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: "Amount (₹)",
                                  hintText: "0.00",
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _category,
                                decoration: InputDecoration(
                                  labelText: "Category",
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                items: const [
                                  DropdownMenuItem(value: "General", child: Text("General")),
                                  DropdownMenuItem(value: "Rent", child: Text("Rent")),
                                  DropdownMenuItem(value: "Freelance", child: Text("Freelance")),
                                  DropdownMenuItem(value: "Hosting", child: Text("Hosting")),
                                ],
                                onChanged: (val) => setState(() => _category = val ?? "General"),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "SCHEDULE DATE",
                          style: TextStyle(
                            color: _PaymentPlanContentState.textSub,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Date Picker Inkwell
                        InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _dueDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 30)),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() => _dueDate = picked);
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
                                const Text("Due Date", style: TextStyle(color: _PaymentPlanContentState.textSub, fontSize: 10)),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd MMMM yyyy').format(_dueDate),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: _PaymentPlanContentState.textMain),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Description Notes
                        TextFormField(
                          controller: _descController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: "Notes (Optional)",
                            hintText: "Add any payment comments...",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                        backgroundColor: _PaymentPlanContentState.secondary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _isSaving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                          : const Text("Schedule Payment", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
