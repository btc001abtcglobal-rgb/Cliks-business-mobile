import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:btc_business/features/finance/sales/repository/sales_repository.dart';
import 'package:btc_business/features/finance/expenses/repository/expenses_repository.dart';
import 'package:btc_business/features/finance/expenses/models/expense_voucher.dart';
import 'package:btc_business/features/finance/purchases/repository/purchases_repository.dart';
import 'package:btc_business/features/wallet/segregated_wallet/bloc/segregated_wallet_bloc.dart';
import 'package:btc_business/features/wallet/segregated_wallet/bloc/segregated_wallet_event.dart';
import 'package:btc_business/features/wallet/segregated_wallet/bloc/segregated_wallet_state.dart';
import 'package:btc_business/core/services/api_service.dart';
import 'package:btc_business/features/finance/sales/screens/sales_orders_screen.dart';
import 'package:btc_business/features/inventory/products/screens/products_screen.dart';
import 'package:btc_business/features/finance/sales/screens/pos_billing_screen.dart';
import 'package:btc_business/features/finance/expenses/screens/expenses_screen.dart';
import 'package:btc_business/features/people/attendance/screens/attendance_screen.dart';
import 'package:btc_business/features/finance/suppliers/screens/suppliers_screen.dart';
import 'package:btc_business/features/dashboard/screens/additional_drawer_screens.dart';
import 'package:btc_business/core/navigation/screen_manager.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  static void clearCache() {
    _DashboardScreenState._cachedDashboard = null;
    _DashboardScreenState._dashboardCacheTime = null;
  }

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with AutomaticKeepAliveClientMixin {
  // Modern Premium Design Tokens
  static const Color primary = Color(0xFF1B6B3A);
  static const Color accent = Color(0xFF10B981);
  static const Color bg = Color(0xFFF8FAFC); // Slate-50 for modern neutral feel
  static const Color surface = Colors.white;
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  // Custom high-fidelity material theme fallbacks
  static const Color greenTheme = Color(0xFF10B981);
  static const Color redTheme = Color(0xFFF43F5E);
  static const Color amberTheme = Color(0xFFF59E0B);
  static const Color tealTheme = Color(0xFF14B8A6);

  final SalesRepository _salesRepo = SalesRepository();
  final ExpensesRepository _expensesRepo = ExpensesRepository();
  final PurchasesRepository _purchasesRepo = PurchasesRepository();

  bool _isLoading = true;
  String? _errorMessage;

  double _totalSales = 0.0;
  double _totalExpenses = 0.0;
  double _totalPurchases = 0.0;
  double _netProfit = 0.0;
  List<DashboardTransaction> _recentTransactions = [];

  static DashboardCache? _cachedDashboard;
  static DateTime? _dashboardCacheTime;
  static const Duration _cacheDuration = Duration(minutes: 2);

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData({bool force = false}) async {
    final isCacheValid = _cachedDashboard != null &&
        _dashboardCacheTime != null &&
        DateTime.now().difference(_dashboardCacheTime!) < _cacheDuration;

    if (!force && isCacheValid) {
      _applyCachedDashboard(_cachedDashboard!);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Fetch sales invoices
      final invoices = await _salesRepo.getSalesInvoices();
      final double salesSum = invoices.fold(
        0.0,
        (sum, item) => sum + item.totalAmount,
      );

      // 2. Fetch expenses data
      final expensesMap = await _expensesRepo.getExpensesData();
      final List<ExpenseVoucher> vouchers =
          (expensesMap['vouchers'] as List?)?.cast<ExpenseVoucher>() ?? [];
      final double expensesSum = vouchers.fold(
        0.0,
        (sum, item) => sum + item.totalPaid,
      );

      // 3. Fetch purchases
      final purchases = await _purchasesRepo.getPurchases();
      final double purchasesSum = purchases.fold(
        0.0,
        (sum, item) => sum + item.grandTotal,
      );

      // 4. Fetch dashboard summary from the correct backend endpoint (/reports/dashboard-summary)
      // This matches: CLIKS-BE/routes/reports.js → router.get('/dashboard-summary', ...)
      // and is consistent with reports_api_service.dart which also uses /reports/dashboard-summary
      double fetchedSalesSum = 0.0;
      double fetchedExpensesSum = 0.0;
      double fetchedPurchasesSum = 0.0;
      double fetchedProfit = 0.0;
      try {
        final plRes = await ApiService().get('/reports/dashboard-summary');
        if (plRes != null && plRes['success'] == true && plRes['data'] != null) {
          final data = plRes['data'] as Map<String, dynamic>;
          fetchedSalesSum = (data['total_sales'] as num?)?.toDouble() ?? 0.0;
          fetchedExpensesSum = (data['total_expenses'] as num?)?.toDouble() ?? 0.0;
          fetchedPurchasesSum = (data['total_purchases'] as num?)?.toDouble() ?? 0.0;
          fetchedProfit = fetchedSalesSum - fetchedPurchasesSum - fetchedExpensesSum;
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[Dashboard] Summary endpoint unavailable, using local aggregation: $e');
        }
        fetchedSalesSum = salesSum;
        fetchedExpensesSum = expensesSum;
        fetchedPurchasesSum = purchasesSum;
        fetchedProfit = salesSum - expensesSum - purchasesSum;
      }

      // 5. Merge and compile recent transactions sorted by date
      final List<DashboardTransaction> aggregatedTxs = [];

      for (var inv in invoices) {
        aggregatedTxs.add(
          DashboardTransaction(
            title:
                inv.clientName.isNotEmpty ? inv.clientName : "Client Invoice",
            subtitle: "Sales • ${inv.invoiceNo}",
            amount: inv.totalAmount,
            date: inv.dueDate,
            themeColor: greenTheme,
            icon: Icons.trending_up_rounded,
            isCredit: true,
          ),
        );
      }

      for (var exp in vouchers) {
        aggregatedTxs.add(
          DashboardTransaction(
            title: exp.merchant.isNotEmpty ? exp.merchant : exp.category,
            subtitle: "Expense • ${exp.voucherNo}",
            amount: exp.totalPaid,
            date: exp.date,
            themeColor: redTheme,
            icon: Icons.receipt_long_rounded,
            isCredit: false,
          ),
        );
      }

      for (var p in purchases) {
        aggregatedTxs.add(
          DashboardTransaction(
            title:
                p.supplierName.isNotEmpty ? p.supplierName : "Supplier Order",
            subtitle: "Purchase • ${p.id}",
            amount: p.grandTotal,
            date: p.purchaseDate,
            themeColor: amberTheme,
            icon: Icons.shopping_bag_outlined,
            isCredit: false,
          ),
        );
      }

      // Sort with latest first
      aggregatedTxs.sort((a, b) => b.date.compareTo(a.date));

      final cacheData = DashboardCache(
        totalSales: fetchedSalesSum,
        totalExpenses: fetchedExpensesSum,
        totalPurchases: fetchedPurchasesSum,
        netProfit: fetchedProfit,
        recentTransactions: aggregatedTxs.take(10).toList(),
      );
      _cachedDashboard = cacheData;
      _dashboardCacheTime = DateTime.now();

      _applyCachedDashboard(cacheData);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Dashboard] ERROR loading dashboard data: $e');
      }
      setState(() {
        _errorMessage =
            "Failed to load dashboard data. Please pull down to refresh.";
        _isLoading = false;
      });
    }
  }

  void _applyCachedDashboard(DashboardCache cache) {
    setState(() {
      _totalSales = cache.totalSales;
      _totalExpenses = cache.totalExpenses;
      _totalPurchases = cache.totalPurchases;
      _netProfit = cache.netProfit;
      _recentTransactions = cache.recentTransactions;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final Size size = MediaQuery.of(context).size;
    final bool isTablet = size.width > 600;

    return Container(
      color: bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Custom Translucent App Bar
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Builder(
                    builder:
                        (context) => IconButton(
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                          icon: const Icon(
                            Icons.sort_rounded,
                            color: primary,
                            size: 28,
                          ),
                        ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Books & Records",
                        style: TextStyle(
                          color: textMain,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      _loadDashboardData(force: true);
                    },
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: primary,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),

            // Body Content
            Expanded(
              child: RefreshIndicator(
                color: primary,
                onRefresh: () {
                  if (kDebugMode) print('DashboardScreen: Pull to refresh triggered');
                  return _loadDashboardData(force: true);
                },
                child:
                    _isLoading
                        ? const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(primary),
                          ),
                        )
                        : _errorMessage != null
                        ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: Colors.redAccent,
                                  size: 48,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: textSub,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    _loadDashboardData();
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: const Text("Retry"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primary,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20),

                              // Greeting Header
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Welcome back,",
                                    style: TextStyle(
                                      color: textSub,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    "BTC Enterprise",
                                    style: TextStyle(
                                      color: textMain,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Interactive Dynamic Wallet Card
                              _buildWalletCard(),
                              const SizedBox(height: 24),

                              // Quick Action Center
                              _buildQuickActions(context),
                              const SizedBox(height: 24),

                              // Section Header for Metrics
                              const Row(
                                children: [
                                  Text(
                                    "Performance Overview",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: textMain,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Adaptive Metrics Grid
                              _buildMetricsGrid(isTablet),
                              const SizedBox(height: 24),

                              // Operations / Transactions Feed Section
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Recent Books Operations",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: textMain,
                                    ),
                                  ),
                                  if (_recentTransactions.isNotEmpty)
                                    Text(
                                      "${_recentTransactions.length} items",
                                      style: const TextStyle(
                                        color: textSub,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildOperationsSection(),

                              // Space for floating bottom nav
                              const SizedBox(height: 120),
                            ],
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {
        'label': 'New Invoice',
        'icon': Icons.point_of_sale_rounded,
        'color': const Color(0xFF1B6B3A),
        'screenKey': 'pos_billing',
        'builder': () => const POSBillingScreen(),
      },
      {
        'label': 'Sales Orders',
        'icon': Icons.shopping_cart_rounded,
        'color': const Color(0xFF2563EB),
        'screenKey': 'sales_orders',
        'builder': () => const SalesOrdersScreen(),
      },
      {
        'label': 'Add Product',
        'icon': Icons.inventory_2_rounded,
        'color': const Color(0xFFEA580C),
        'screenKey': 'products',
        'builder': () => const ProductsScreen(),
      },
      {
        'label': 'Add Expense',
        'icon': Icons.trending_up_rounded,
        'color': const Color(0xFFDC2626),
        'screenKey': 'expenses_registry',
        'builder': () => const ExpensesScreen(initialTab: 'Registry'),
      },
      {
        'label': 'Attendance',
        'icon': Icons.watch_later_rounded,
        'color': const Color(0xFF0891B2),
        'screenKey': 'attendance',
        'builder': () => const AttendanceScreen(),
      },
      {
        'label': 'Suppliers',
        'icon': Icons.group_rounded,
        'color': const Color(0xFF7C3AED),
        'screenKey': 'suppliers',
        'builder': () => const SuppliersScreen(),
      },
      {
        'label': 'Fin-Pro Hub',
        'icon': Icons.business_center_rounded,
        'color': const Color(0xFF004AAD),
        'screenKey': 'fin_pro',
        'builder': () => const FinProScreen(),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Action Center",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: textMain,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 85,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              final action = actions[index];
              final Color themeColor = action['color'] as Color;
              return Container(
                margin: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ScreenManager.getScreen(
                          action['screenKey'] as String,
                          action['builder'] as Widget Function(),
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 110,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: themeColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            action['icon'] as IconData,
                            color: themeColor,
                            size: 16,
                          ),
                        ),
                        Text(
                          action['label'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: textMain,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWalletCard() {
    return BlocBuilder<SegregatedWalletBloc, SegregatedWalletState>(
      builder: (context, state) {
        double aggregateBalance = 0.0;
        int activeGoalWallets = 0;

        if (state is WalletsLoaded) {
          aggregateBalance = state.wallets.fold(
            0.0,
            (sum, w) => sum + w.currentAmount,
          );
          activeGoalWallets = state.wallets.length;
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primary, Color(0xFF0F4C2A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      "Enterprise Dynamic Balance",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.wallet_rounded,
                          color: accent,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "$activeGoalWallets Targets Active",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "₹${aggregateBalance.toStringAsFixed(2)}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _walletCardButton(
                      Icons.refresh_rounded,
                      "Sync Wallets",
                      Colors.white,
                      primary,
                      () {
                        context.read<SegregatedWalletBloc>().add(LoadWallets());
                      },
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

  Widget _walletCardButton(
    IconData icon,
    String label,
    Color bg,
    Color text,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: text, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: text,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(bool isTablet) {
    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: isTablet ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: [
        _metricCard(
          "Sales Invoices",
          "₹${_totalSales.toStringAsFixed(0)}",
          Icons.trending_up_rounded,
          greenTheme,
        ),
        _metricCard(
          "Purchases",
          "₹${_totalPurchases.toStringAsFixed(0)}",
          Icons.shopping_bag_outlined,
          amberTheme,
        ),
        _metricCard(
          "Expenses",
          "₹${_totalExpenses.toStringAsFixed(0)}",
          Icons.receipt_long_rounded,
          redTheme,
        ),
        _metricCard(
          "Net Profit",
          "₹${_netProfit.toStringAsFixed(0)}",
          Icons.insights_rounded,
          tealTheme,
        ),
      ],
    );
  }

  Widget _metricCard(String label, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                val,
                style: const TextStyle(
                  color: textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: textSub,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOperationsSection() {
    if (_recentTransactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, color: textSub, size: 40),
            SizedBox(height: 12),
            Text(
              "No Transaction Records",
              style: TextStyle(
                color: textMain,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            SizedBox(height: 4),
            Text(
              "Create sales invoices or log expenses to populate books.",
              textAlign: TextAlign.center,
              style: TextStyle(color: textSub, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _recentTransactions.length,
        separatorBuilder:
            (context, index) =>
                const Divider(height: 1, indent: 64, color: Color(0xFFF8FAFC)),
        itemBuilder: (context, index) {
          final tx = _recentTransactions[index];
          return Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: tx.themeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(tx.icon, color: tx.themeColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textMain,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tx.subtitle,
                        style: const TextStyle(
                          color: textSub,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "${tx.isCredit ? '+' : '-'}₹${tx.amount.toStringAsFixed(0)}",
                  style: TextStyle(
                    color: tx.isCredit ? greenTheme : textMain,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class DashboardTransaction {
  final String title;
  final String subtitle;
  final double amount;
  final DateTime date;
  final Color themeColor;
  final IconData icon;
  final bool isCredit;

  DashboardTransaction({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.themeColor,
    required this.icon,
    required this.isCredit,
  });
}

class DashboardCache {
  final double totalSales;
  final double totalExpenses;
  final double totalPurchases;
  final double netProfit;
  final List<DashboardTransaction> recentTransactions;

  DashboardCache({
    required this.totalSales,
    required this.totalExpenses,
    required this.totalPurchases,
    required this.netProfit,
    required this.recentTransactions,
  });
}
