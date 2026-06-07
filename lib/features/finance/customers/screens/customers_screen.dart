import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/customer_bloc.dart';
import '../bloc/customer_event.dart';
import '../bloc/customer_state.dart';
import '../models/customer_model.dart';
import '../widgets/customer_card.dart';
import '../widgets/customer_filter.dart';
import '../widgets/customer_form.dart';
import '../../../dashboard/widgets/app_drawer.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  // --- Beautiful Palette & Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color primaryGreen = Color(0xFF10B981);
  static const Color primaryOrange = Color(0xFFD97706);
  static const Color infoBlue = Color(0xFF2563EB);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  // --- State Variables ---
  final List<CustomerModel> _customers = [];
  String _searchQuery = '';
  String _statusFilter = 'All Accounts';
  String _activeTab = 'Customer List';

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

  // --- Loyalty Adjuster Dialog ---
  void _openLoyaltyAdjuster(BuildContext parentContext, CustomerModel cust) {
    final pointsController = TextEditingController();
    showDialog(
      context: parentContext,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryOrange.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.card_giftcard_rounded, color: primaryOrange, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                "Loyalty Ledger",
                style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: -0.5),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Adjust loyalty balance for ${cust.name}.",
                style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: pointsController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textMain),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter points amount (e.g. 50)...",
                    hintStyle: TextStyle(color: textSub, fontSize: 13, fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: textSub, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                final pts = int.tryParse(pointsController.text) ?? 0;
                setState(() {
                  cust.loyaltyPoints += pts;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(
                    content: Text('Rewarded $pts loyalty points to ${cust.name}! (New: ${cust.loyaltyPoints} pts)'),
                    backgroundColor: primaryGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text("Apply Points", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  // --- Add Customer Bottom Sheet Modal ---
  void _openAddCustomerWizard(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return CustomerFormSheet(
          currentLength: _customers.length,
          onCustomerAdded: (newCust) {
            parentContext.read<CustomerBloc>().add(AddCustomer(newCust));
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CustomerBloc>(
      create: (context) => CustomerBloc()..add(LoadCustomers()),
      child: BlocConsumer<CustomerBloc, CustomerState>(
        listener: (context, state) {
          if (state is CustomerLoaded) {
            setState(() {
              _customers.clear();
              _customers.addAll(state.customers);
            });
          }
        },
        builder: (context, state) {
          // Dynamic Metrics strictly from SQLite backend database responses
          final totalCount = _customers.length;
          final activeCount = _customers.where((c) => c.status.toLowerCase() == 'active').length;
          final double receivables = _customers.fold(0.0, (sum, c) => sum + c.outstandingBalance);
          final totalPoints = _customers.fold(0, (sum, c) => sum + c.loyaltyPoints);

          // Filtering
          final filteredCustomers = _customers.where((c) {
            final matchesQuery = _searchQuery.isEmpty ||
                c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                c.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                c.phone.contains(_searchQuery);

            final matchesFilter = _statusFilter == 'All Accounts' ||
                (_statusFilter == 'Active' && c.status.toLowerCase() == 'active') ||
                (_statusFilter == 'Inactive' && c.status.toLowerCase() == 'inactive') ||
                (_statusFilter == 'With Balance' && c.outstandingBalance > 0.0);

            return matchesQuery && matchesFilter;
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
                "Customers",
                style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
              ),
              centerTitle: true,
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _openAddCustomerWizard(context),
              backgroundColor: primaryPink,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                context.read<CustomerBloc>().add(LoadCustomers());
              },
              color: primaryPink,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state is CustomerLoading && _customers.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: CircularProgressIndicator(color: primaryPink),
                            ),
                          ),
                        _buildMetricsStatsGrid(totalCount, activeCount, receivables, totalPoints),
                        CustomerFilter(
                          activeTab: _activeTab,
                          statusFilter: _statusFilter,
                          onTabChanged: (val) => setState(() => _activeTab = val),
                          onSearchQueryChanged: (val) => setState(() => _searchQuery = val),
                          onStatusFilterChanged: (val) => setState(() => _statusFilter = val),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  _buildCustomerListSliver(filteredCustomers),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 50),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Gorgeous 2x2 Grid of Metrics Cards ---
  Widget _buildMetricsStatsGrid(int total, int active, double outstanding, int loyaltyPts) {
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
            "TOTAL CLIENTS",
            total.toString(),
            infoBlue,
            Icons.people_outline_rounded,
          ),
          _buildMetricCard(
            "ACTIVE ACCOUNTS",
            active.toString(),
            primaryGreen,
            Icons.verified_user_rounded,
          ),
          _buildMetricCard(
            "OUTSTANDING DEBT",
            _formatCurrency(outstanding),
            primaryPink,
            Icons.trending_up_rounded,
          ),
          _buildMetricCard(
            "LOYALTY REWARDS POOL",
            "$loyaltyPts pts",
            primaryOrange,
            Icons.card_giftcard_rounded,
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
          BoxShadow(color: Colors.black.withValues(alpha: 0.015), blurRadius: 10, offset: const Offset(0, 4)),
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
                  style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.1), shape: BoxShape.circle),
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
                style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -0.5),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(color: themeColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  const Text("LIVE TELEMETRY", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerListSliver(List<CustomerModel> customers) {
    if (_activeTab == 'Customer Reports') {
      return SliverToBoxAdapter(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: primaryGreen.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.pie_chart_rounded, color: primaryGreen, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                "Client Growth Analytics",
                style: TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                "Demographics and credit distributions compiled live from CRM data.",
                textAlign: TextAlign.center,
                style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          const Text(
            "REGISTERED CLIENTS DIRECTORY",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          if (customers.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.people_outline_rounded, color: textSub, size: 36),
                  SizedBox(height: 16),
                  Text("No registered clients found.", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            ...customers.map((c) {
              return CustomerCard(
                customer: c,
                formatCurrency: _formatCurrency,
                onRewardTap: () => _openLoyaltyAdjuster(context, c),
                onDeleteTap: () {
                  setState(() {
                    _customers.remove(c);
                  });
                },
              );
            }),
        ]),
      ),
    );
  }
}
