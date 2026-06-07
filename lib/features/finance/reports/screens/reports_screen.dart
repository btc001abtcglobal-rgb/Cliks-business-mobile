import 'package:flutter/material.dart';
import '../services/reports_api_service.dart';
import '../../../dashboard/widgets/app_drawer.dart';
import 'report_detail_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // --- Styling & Brand Colors ---
  static const Color primaryGreen = Color(0xFF1B6B3A);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  // --- API Client ---
  final ReportsApiService _apiService = ReportsApiService();

  // --- State Variables ---
  bool _isLoading = true;
  String _activeCategory = 'all'; // 'all', 'sales', 'purchase', 'inventory', 'parties', 'accounting'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // --- Real Backend Data Storage ---
  Map<String, dynamic>? _dashboardSummary;

  // --- Static Report Item Definition ---
  final List<_ReportItem> _allReports = const [
    // Sales Reports
    _ReportItem(id: 1, title: 'Sales Summary', desc: 'Daily, monthly and yearly sales performance.', category: 'sales', icon: Icons.trending_up_rounded),
    _ReportItem(id: 2, title: 'Item-wise Sales', desc: 'Breakdown of sales by individual products.', category: 'sales', icon: Icons.inventory_2_outlined),
    _ReportItem(id: 3, title: 'Party-wise Sales', desc: 'Total sales attributed to each customer.', category: 'sales', icon: Icons.people_outline_rounded),
    _ReportItem(id: 30, title: 'Bill-wise Profit', desc: 'Margin calculation and profitability breakdown per invoice.', category: 'sales', icon: Icons.arrow_upward_rounded),
    _ReportItem(id: 35, title: 'Discount Report', desc: 'Overall audit of bill-level discounts disbursed.', category: 'sales', icon: Icons.attach_money_rounded),
    _ReportItem(id: 36, title: 'Item-wise Discount', desc: 'Audit of discounts assigned per inventory line item.', category: 'sales', icon: Icons.pie_chart_outline_rounded),
    _ReportItem(id: 13, title: 'Sales Agent Commissions', desc: 'Track performance and payouts for agents.', category: 'sales', icon: Icons.arrow_upward_rounded),
    _ReportItem(id: 14, title: 'Sales Returns Analysis', desc: 'Audit of product returns and refund ratios.', category: 'sales', icon: Icons.arrow_downward_rounded),

    // Purchase Reports
    _ReportItem(id: 24, title: 'Purchases Register', desc: 'Daily and monthly outward buying totals.', category: 'purchase', icon: Icons.shopping_bag_outlined),
    _ReportItem(id: 25, title: 'Vendor-wise Procurement', desc: 'Breakdown of totals sourced per supplier.', category: 'purchase', icon: Icons.business_rounded),
    _ReportItem(id: 33, title: 'Sales/Purchase Orders', desc: 'Tracking of physical open orders and purchase vouchers.', category: 'purchase', icon: Icons.description_outlined),
    _ReportItem(id: 37, title: 'Sales/Purchases by Category', desc: 'Breakdown of procurement by product inventory tags.', category: 'purchase', icon: Icons.pie_chart_outline_rounded),
    _ReportItem(id: 26, title: 'Procurement Payout Registry', desc: 'Audit of disbursed procurement transactions.', category: 'purchase', icon: Icons.credit_card_rounded),
    _ReportItem(id: 27, title: 'Pending Vendor Dues', desc: 'Statement of unbalanced purchase credit accounts.', category: 'purchase', icon: Icons.calendar_today_rounded),

    // Inventory Reports
    _ReportItem(id: 4, title: 'Stock Summary', desc: 'Current stock levels and valuation.', category: 'inventory', icon: Icons.inventory_2_outlined),
    _ReportItem(id: 5, title: 'Low Stock Report', desc: 'List of items below threshold levels.', category: 'inventory', icon: Icons.arrow_downward_rounded),
    _ReportItem(id: 38, title: 'Stock by Item Category', desc: 'Valuation and rotation compiled per product vertical.', category: 'inventory', icon: Icons.pie_chart_outline_rounded),
    _ReportItem(id: 6, title: 'Stock Movement', desc: 'History of stock induction and depletion.', category: 'inventory', icon: Icons.pie_chart_outline_rounded),
    _ReportItem(id: 15, title: 'Warehouse Capacity', desc: 'Space utilization mapping across warehouses.', category: 'inventory', icon: Icons.business_rounded),
    _ReportItem(id: 16, title: 'Dead Stock Register', desc: 'Track items with zero rotation over 90 days.', category: 'inventory', icon: Icons.close_rounded),

    // Party Reports
    _ReportItem(id: 7, title: 'Customer Statements', desc: 'Detailed transaction history for customers.', category: 'parties', icon: Icons.people_outline_rounded),
    _ReportItem(id: 8, title: 'Supplier Statements', desc: 'Detailed transaction history for suppliers.', category: 'parties', icon: Icons.business_rounded),
    _ReportItem(id: 9, title: 'Aging Report', desc: 'Outstanding receivables by overdue days.', category: 'parties', icon: Icons.calendar_today_rounded),
    _ReportItem(id: 17, title: 'Top Supplier Scorecard', desc: 'Reliability rating and lead time analysis.', category: 'parties', icon: Icons.bar_chart_rounded),
    _ReportItem(id: 18, title: 'Party Ledgers (All)', desc: 'Consolidated account ledger for all traders.', category: 'parties', icon: Icons.description_outlined),

    // Financial Reports
    _ReportItem(id: 28, title: 'Daily Book', desc: 'Chronological summary of all inward and outward cash flow.', category: 'accounting', icon: Icons.calendar_today_rounded),
    _ReportItem(id: 29, title: 'All Transactions', desc: 'Detailed audit listing for every financial system event.', category: 'accounting', icon: Icons.refresh_rounded),
    _ReportItem(id: 32, title: 'Trial Balance Report', desc: 'Double-entry compliance layout mapping debit and credit balances.', category: 'accounting', icon: Icons.description_outlined),
    _ReportItem(id: 10, title: 'Profit & Loss', desc: 'Net income vs expenses analysis.', category: 'accounting', icon: Icons.pie_chart_outline_rounded),
    _ReportItem(id: 11, title: 'Balance Sheet', desc: 'Business assets and liabilities snapshot.', category: 'accounting', icon: Icons.work_outline_rounded),
    _ReportItem(id: 34, title: 'Sales Summary by HSN', desc: 'HSN/SAC tax group breakdowns for compliance archiving.', category: 'accounting', icon: Icons.shield_outlined),
    _ReportItem(id: 39, title: 'GST Rate Report', desc: 'Detailed tax breakdowns mapped per individual GST slabs.', category: 'accounting', icon: Icons.shield_outlined),
    _ReportItem(id: 40, title: 'Form No 27EQ Report', desc: 'Quarterly statement for TCS collection compliance.', category: 'accounting', icon: Icons.emoji_events_outlined),
    _ReportItem(id: 41, title: 'TCS Receivable Audit', desc: 'Dynamic log of tax collected at source from sales.', category: 'accounting', icon: Icons.business_rounded),
    _ReportItem(id: 42, title: 'TDS Receivable Matrix', desc: 'Statement of tax withheld by clients on invoice payouts.', category: 'accounting', icon: Icons.arrow_downward_rounded),
    _ReportItem(id: 43, title: 'TDS Payable Ledger', desc: 'Statement of tax deducted on supplier procurement dues.', category: 'accounting', icon: Icons.arrow_upward_rounded),
    _ReportItem(id: 12, title: 'GSTR-1 Report (Sales)', desc: 'Outward supplies dynamic tax summaries.', category: 'accounting', icon: Icons.shield_outlined),
    _ReportItem(id: 21, title: 'GSTR-2 Report (Purchase)', desc: 'Inward supplies and purchase ITC reconciliation.', category: 'accounting', icon: Icons.refresh_rounded),
    _ReportItem(id: 22, title: 'GSTR-3B Report (Liability)', desc: 'Monthly tax summary computation & cash dues.', category: 'accounting', icon: Icons.description_outlined),
    _ReportItem(id: 23, title: 'GSTR-9 Report (Annual)', desc: 'Consolidated yearly settlement performance return.', category: 'accounting', icon: Icons.emoji_events_outlined),
    _ReportItem(id: 19, title: 'Expense Category Audit', desc: 'Category-wise breakdown of overhead costs.', category: 'accounting', icon: Icons.attach_money_rounded),
    _ReportItem(id: 20, title: 'Cash Flow Statement', desc: 'Tracking inward & outward liquidity flow.', category: 'accounting', icon: Icons.trending_up_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _loadAllReports();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllReports() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final summary = await _apiService.fetchDashboardSummary();
      setState(() {
        _dashboardSummary = summary;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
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
            icon: const Icon(Icons.menu_rounded, color: textMain, size: 24),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          "BTC Reports Hub",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: textMain),
            onPressed: _loadAllReports,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryGreen),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadAllReports,
              color: primaryGreen,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- 1. Dynamic Web-style 3 Stats Cards ---
                    _buildWebStatsCards(),
                    const SizedBox(height: 24),

                    // --- 2. Dynamic Category Switcher Chips ---
                    _buildWebCategorySwitcher(),
                    const SizedBox(height: 20),

                    // --- Search Bar ---
                    _buildSearchBar(),
                    const SizedBox(height: 20),

                    // --- 3. Report List Renders ---
                    _buildReportsContainer(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWebStatsCards() {
    final salesVal = double.tryParse(_dashboardSummary?['total_sales']?.toString() ?? '') ?? 0.0;
    final purchasesVal = double.tryParse(_dashboardSummary?['total_purchases']?.toString() ?? '') ?? 0.0;
    final expensesVal = double.tryParse(_dashboardSummary?['total_expenses']?.toString() ?? '') ?? 0.0;
    final netProfitVal = salesVal - purchasesVal - expensesVal;

    final Size size = MediaQuery.of(context).size;
    final bool isMobile = size.width < 900;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isMobile ? 2 : 4,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: isMobile ? 1.45 : 2.1,
      children: [
        _buildStatCard(
          label: "SALES REVENUE",
          value: "₹${salesVal.toStringAsFixed(0)}",
          icon: Icons.trending_up_rounded,
          colors: [primaryGreen, const Color(0xFF14532D)],
        ),
        _buildStatCard(
          label: "PURCHASING COST",
          value: "₹${purchasesVal.toStringAsFixed(0)}",
          icon: Icons.shopping_bag_outlined,
          colors: [primaryGreen, const Color(0xFF14532D)],
        ),
        _buildStatCard(
          label: "OPERATING EXPENSES",
          value: "₹${expensesVal.toStringAsFixed(0)}",
          icon: Icons.description_outlined,
          colors: [primaryGreen, const Color(0xFF14532D)],
        ),
        _buildStatCard(
          label: "NET OPERATION PROFIT",
          value: "₹${netProfitVal.toStringAsFixed(0)}",
          icon: Icons.account_balance_wallet_rounded,
          colors: [primaryGreen, const Color(0xFF14532D)],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required List<Color> colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.25),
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
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w900,
                    fontSize: 8.5,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, color: Colors.white, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 17,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: "Search reports by name or keyword...",
          hintStyle: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
          prefixIcon: const Icon(Icons.search_rounded, color: textSub, size: 18),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: textSub, size: 18),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }

  Widget _buildWebCategorySwitcher() {
    final categories = [
      {'id': 'all', 'label': 'All Reports', 'icon': Icons.analytics_outlined},
      {'id': 'sales', 'label': 'Sales & Revenue', 'icon': Icons.trending_up_rounded},
      {'id': 'purchase', 'label': 'Purchases', 'icon': Icons.shopping_bag_outlined},
      {'id': 'inventory', 'label': 'Stock & Inventory', 'icon': Icons.inventory_2_outlined},
      {'id': 'parties', 'label': 'CRM & Parties', 'icon': Icons.people_outline_rounded},
      {'id': 'accounting', 'label': 'Finance & Tax', 'icon': Icons.description_outlined},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: categories.map((cat) {
            final isSelected = _activeCategory == cat['id'];
            return GestureDetector(
              onTap: () {
                setState(() {
                  _activeCategory = cat['id'] as String;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [primaryGreen, Color(0xFF14532D)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      cat['icon'] as IconData,
                      color: isSelected ? Colors.white : textSub,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      cat['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.white : textSub,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildReportsContainer() {
    final Size size = MediaQuery.of(context).size;
    final bool isTablet = size.width >= 768;
    final bool isWide = size.width >= 1200;
    final int crossAxisCount = isWide ? 2 : (isTablet ? 2 : 1);

    final filtered = _allReports.where((r) {
      final matchesCategory = _activeCategory == 'all' || r.category == _activeCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          r.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.desc.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.search_off_rounded, color: textSub, size: 48),
              SizedBox(height: 12),
              Text(
                "No matching reports located.",
                style: TextStyle(color: textSub, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    if (_activeCategory == 'all') {
      final categories = [
        {'id': 'sales', 'label': 'Sales & Revenue', 'icon': Icons.trending_up_rounded},
        {'id': 'purchase', 'label': 'Purchases', 'icon': Icons.shopping_bag_outlined},
        {'id': 'inventory', 'label': 'Stock & Inventory', 'icon': Icons.inventory_2_outlined},
        {'id': 'parties', 'label': 'CRM & Parties', 'icon': Icons.people_outline_rounded},
        {'id': 'accounting', 'label': 'Finance & Tax', 'icon': Icons.description_outlined},
      ];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: categories.map((cat) {
          final catId = cat['id'] as String;
          final catColors = _getCategoryColors(catId);
          final catLightColor = _getCategoryLightColor(catId);

          final list = filtered.where((r) => r.category == catId).toList();
          if (list.isEmpty) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Header Box
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: catLightColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(cat['icon'] as IconData, color: catColors.first, size: 16),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      cat['label'] as String,
                      style: const TextStyle(
                        color: textMain,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Reports Grid under this Category
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 10,
                    childAspectRatio: isTablet ? 3.8 : 4.4,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, idx) => _buildReportCard(list[idx]),
                ),
              ],
            ),
          );
        }).toList(),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12,
          mainAxisSpacing: 10,
          childAspectRatio: isTablet ? 3.8 : 4.4,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, idx) => _buildReportCard(filtered[idx]),
      );
    }
  }

  Color _getCategoryLightColor(String category) {
    return const Color(0xFFD1FAE5); // Unified beautiful soft mint/green tint background
  }

  List<Color> _getCategoryColors(String category) {
    return const [primaryGreen, Color(0xFF14532D)]; // Unified deep corporate green gradient
  }

  Widget _buildReportCard(_ReportItem report) {
    final colors = _getCategoryColors(report.category);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReportDetailScreen(
                reportId: report.id,
                title: report.title,
                description: report.desc,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Icon Circle with category specific gradient
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(report.icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      report.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textMain,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      report.desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textSub,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Compact Download button
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Downloading ${report.title} statement...'),
                      backgroundColor: colors.first,
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                icon: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: colors.first.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.file_download_outlined, color: colors.first, size: 14),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 6),
              // Custom circular Chevron right indicator
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(Icons.chevron_right_rounded, color: textSub, size: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportItem {
  final int id;
  final String title;
  final String desc;
  final String category;
  final IconData icon;

  const _ReportItem({
    required this.id,
    required this.title,
    required this.desc,
    required this.category,
    required this.icon,
  });
}
