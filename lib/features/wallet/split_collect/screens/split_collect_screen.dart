import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/split_collect_bloc.dart';
import '../bloc/split_collect_event.dart';
import '../bloc/split_collect_state.dart';
import '../models/split_partner.dart';
import '../models/split_expense.dart';
import '../widgets/split_partner_card.dart';
import '../widgets/split_expense_history_card.dart';
import '../widgets/split_detail_sheet.dart';
import '../widgets/create_split_expense_sheet.dart';

class SplitCollectScreen extends StatelessWidget {
  const SplitCollectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplitCollectBloc()..add(LoadSplitCollectData()),
      child: const SplitCollectContent(),
    );
  }
}

class SplitCollectContent extends StatefulWidget {
  const SplitCollectContent({super.key});

  @override
  State<SplitCollectContent> createState() => _SplitCollectContentState();
}

class _SplitCollectContentState extends State<SplitCollectContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // Design Tokens
  static const Color primary = Color(0xFF1B6B3A);
  static const Color secondary = Color(0xFF10B981);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text(
          "Split & Collect",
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
              context.read<SplitCollectBloc>().add(LoadSplitCollectData());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildQuickStatsHeader(),
            _buildTabBar(),
            _buildSearchRow(),
            Expanded(
              child: BlocBuilder<SplitCollectBloc, SplitCollectState>(
                builder: (context, state) {
                  if (state is SplitCollectLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(secondary),
                      ),
                    );
                  } else if (state is SplitCollectError) {
                    return _buildErrorState(state.message);
                  } else if (state is SplitCollectLoaded) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPartnersTab(context, state.partners),
                        _buildHistoryTab(context, state.expenses),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSplitSheet(context),
        backgroundColor: secondary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          "New Split Ticket",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildQuickStatsHeader() {
    return BlocBuilder<SplitCollectBloc, SplitCollectState>(
      builder: (context, state) {
        double totalOwed = 0;
        int activeSplitsCount = 0;

        if (state is SplitCollectLoaded) {
          totalOwed = state.partners.fold(0.0, (sum, p) => sum + p.totalOwed);
          activeSplitsCount = state.expenses.length;
        }

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          color: primary,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("CUMULATIVE RECEIVABLE", style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      const SizedBox(height: 6),
                      Text("₹${NumberFormat('#,##,##0.00').format(totalOwed)}", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("ACTIVE BILL SPLITS", style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      const SizedBox(height: 6),
                      Text("$activeSplitsCount Tickets", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: primary,
      child: TabBar(
        controller: _tabController,
        indicatorColor: Colors.white,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorWeight: 3.0,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
        labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: const [
          Tab(text: "ALL PARTNERS"),
          Tab(text: "HISTORY"),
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
          color: bg,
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
                  hintText: "Lookup partners or invoices...",
                  hintStyle: TextStyle(color: textSub, fontWeight: FontWeight.w500, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                ),
                style: const TextStyle(color: textMain, fontWeight: FontWeight.w600, fontSize: 14),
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

  Widget _buildPartnersTab(BuildContext context, List<SplitPartner> partners) {
    final filtered = partners
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (filtered.isEmpty) {
      return _buildEmptyState("No Active Partners Found", "When splitting collaborative billing across agencies, their balances will show here.");
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final p = filtered[index];
        return SplitPartnerCard(
          partner: p,
          onRemind: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Reminder notification dispatched for ${p.name}"), backgroundColor: primary),
            );
          },
          onSettle: () => _showSettleConfirmation(context, p.name),
        );
      },
    );
  }

  Widget _buildHistoryTab(BuildContext context, List<SplitExpense> expenses) {
    final filtered = expenses
        .where((e) => e.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (filtered.isEmpty) {
      return _buildEmptyState("No Active Split History", "Your past split transactions and completed bills will populate here automatically.");
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final e = filtered[index];
        return SplitExpenseHistoryCard(
          expense: e,
          onTap: () => _openSplitDetailSheet(context, e),
        );
      },
    );
  }

  void _showSettleConfirmation(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text("Settle Associate Balance", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to mark all pending splits for '$name' as settled?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(diagContext), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(diagContext);
              context.read<SplitCollectBloc>().add(SettlePartnerEvent(name));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Balance for $name marked as settled!"), backgroundColor: secondary),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: secondary),
            child: const Text("Mark Settled", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _openSplitDetailSheet(BuildContext parentContext, SplitExpense expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SplitDetailSheet(
        expense: expense,
        onDelete: () => _showDeleteSplitConfirmation(parentContext, expense.id, expense.title),
      ),
    );
  }

  void _showDeleteSplitConfirmation(BuildContext context, int id, String title) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text("Discard Split Entry", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to permanently discard the split ticket for '$title'? This deletes all co-owner allocations."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(diagContext), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(diagContext);
              context.read<SplitCollectBloc>().add(DeleteSplitExpenseEvent(id));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Split ticket discarded successfully!"), backgroundColor: Colors.redAccent),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Discard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _openCreateSplitSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: parentContext.read<SplitCollectBloc>(),
        child: const CreateSplitExpenseSheet(),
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
            const Icon(Icons.people_outline_rounded, size: 48, color: textSub),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 8),
            Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: textSub, fontSize: 13, height: 1.5)),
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
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: textSub, fontSize: 13)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<SplitCollectBloc>().add(LoadSplitCollectData()),
              style: ElevatedButton.styleFrom(backgroundColor: primary),
              child: const Text("Retry Connection", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
