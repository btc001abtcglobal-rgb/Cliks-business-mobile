import 'package:flutter/material.dart';
import 'package:btc_business/core/services/api_service.dart';
import 'package:btc_business/features/people/network/repository/people_repository.dart';
import 'package:btc_business/features/people/network/screens/people_network_screen.dart';
import 'package:btc_business/features/wallet/segregated_wallet/screens/segregated_wallet_screen.dart';
import 'package:btc_business/features/finance/planned_payment/screens/payment_plan_screen.dart';
import 'package:btc_business/features/wallet/split_collect/screens/split_collect_screen.dart';
import 'package:btc_business/features/wallet/dashboard/screens/wallet_dashboard_screen.dart';

class PaymentsHubScreen extends StatefulWidget {
  const PaymentsHubScreen({super.key});

  static void clearCache() {
    _PaymentsHubScreenState._cachedPayments = null;
    _PaymentsHubScreenState._paymentsCacheTime = null;
  }

  @override
  State<PaymentsHubScreen> createState() => _PaymentsHubScreenState();
}

class _PaymentsHubScreenState extends State<PaymentsHubScreen> with AutomaticKeepAliveClientMixin {
  // --- Design Tokens (Sync with modern premium guidelines) ---
  static const Color primary = Color(0xFF1B6B3A);
  static const Color accent = Color(0xFF10B981);
  static const Color bg = Color(0xFFF8FAFC); // Slate-50 background
  static const Color surface = Colors.white;
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  // Custom high-fidelity material theme fallbacks
  static const Color greenTheme = Color(0xFF10B981);
  static const Color redTheme = Color(0xFFF43F5E);

  final ApiService _apiService = ApiService();
  final PeopleRepository _peopleRepo = PeopleRepository();

  bool _isLoading = true;
  String? _errorMessage;

  double _totalBalance = 0.0;
  List<Map<String, dynamic>> _peopleList = [];
  List<Map<String, dynamic>> _recentTransactions = [];

  static Map<String, dynamic>? _cachedPayments;
  static DateTime? _paymentsCacheTime;
  static const Duration _cacheDuration = Duration(minutes: 3);

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadPaymentsData();
  }

  Future<void> _loadPaymentsData({bool force = false}) async {
    final isCacheValid = _cachedPayments != null &&
        _paymentsCacheTime != null &&
        DateTime.now().difference(_paymentsCacheTime!) < _cacheDuration;

    if (!force && isCacheValid) {
      _applyCachedPayments(_cachedPayments!);
      return;
    }

    setState(() {
      _errorMessage = null;
    });

    try {
      // 1. Fetch payments reports
      final reports = await _apiService.get('/payments/reports');
      double balanceSum = 0.0;
      List<Map<String, dynamic>> transactions = [];
      if (reports != null && reports['success'] == true) {
        final Map<String, dynamic> data = Map<String, dynamic>.from(reports['data'] ?? {});
        final List<dynamic> accounts = data['accounts'] ?? [];
        for (var item in accounts) {
          balanceSum += double.tryParse(item['current_balance']?.toString() ?? '') ?? 0.0;
        }

        final List<dynamic> recs = data['receivables'] ?? [];
        final List<dynamic> pays = data['payables'] ?? [];
        final List<dynamic> merged = [...recs, ...pays];

        // Sort by dynamic ID descending (latest first)
        merged.sort((a, b) {
          final idA = int.tryParse(a['id']?.toString() ?? '') ?? 0;
          final idB = int.tryParse(b['id']?.toString() ?? '') ?? 0;
          return idB.compareTo(idA);
        });

        transactions = List<Map<String, dynamic>>.from(merged);
      }

      // 2. Fetch people directory
      final List<Map<String, dynamic>> directory = await _peopleRepo.getPeople();

      final cacheMap = {
        'totalBalance': balanceSum,
        'peopleList': directory,
        'recentTransactions': transactions,
      };

      _cachedPayments = cacheMap;
      _paymentsCacheTime = DateTime.now();

      if (!mounted) return;
      _applyCachedPayments(cacheMap);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = "Failed to synchronize payments reports: $e";
        _isLoading = false;
      });
    }
  }

  void _applyCachedPayments(Map<String, dynamic> cache) {
    setState(() {
      _totalBalance = cache['totalBalance'] as double;
      _peopleList = List<Map<String, dynamic>>.from(cache['peopleList']);
      _recentTransactions = List<Map<String, dynamic>>.from(cache['recentTransactions']);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final Size size = MediaQuery.of(context).size;
    final bool isWide = size.width > 600;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildPaymentsHeader(),
            Expanded(
              child: RefreshIndicator(
                color: primary,
                onRefresh: () => _loadPaymentsData(force: true),
                child: _isLoading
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
                                  const Icon(Icons.sync_problem_rounded, color: Colors.amber, size: 48),
                                  const SizedBox(height: 16),
                                  Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: textSub, fontSize: 13),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: _loadPaymentsData,
                                    icon: const Icon(Icons.sync_rounded),
                                    label: const Text("Synchronize"),
                                    style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white),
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
                                _buildMainBalanceCard(context),
                                const SizedBox(height: 28),
                                _buildSectionHeader("Financial Portfolios"),
                                const SizedBox(height: 12),
                                _buildCategoryGrid(isWide, context),
                                const SizedBox(height: 28),
                                _buildSectionHeaderWithAction(
                                  "Recent Contacts",
                                  "Manage Network",
                                  () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const PeopleNetworkScreen(),
                                      ),
                                    ).then((_) => _loadPaymentsData());
                                  },
                                ),
                                const SizedBox(height: 12),
                                _buildPeopleRow(context),
                                const SizedBox(height: 28),
                                _buildSectionHeader("Payments Ledger Log"),
                                const SizedBox(height: 12),
                                _buildTransactionHistory(context),
                                const SizedBox(height: 120), // Bottom nav padding
                              ],
                            ),
                          ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [primary, accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showAddPaymentSheet(context),
            customBorder: const CircleBorder(),
            child: const Icon(
              Icons.add_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: const _CustomFabLocation(),
    );
  }

  Widget _buildPaymentsHeader() {
    return Container(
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
          const Expanded(
            child: Center(
              child: Text(
                "Payments Hub",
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
            onPressed: () => _loadPaymentsData(force: true),
            icon: const Icon(Icons.sync_rounded, color: primary),
          ),
        ],
      ),
    );
  }

  Widget _buildMainBalanceCard(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 220,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primary, Color(0xFF0F4C2A), Color(0xFF022C22)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.25),
                blurRadius: 25,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Glossy Overlay background circle
              Positioned(
                top: -40,
                right: -40,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "CLIKS LIVE WALLET",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const WalletDashboardScreen(),
                              ),
                            ).then((_) => _loadPaymentsData());
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Text(
                                  "VAULT",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.chevron_right_rounded, color: Colors.white, size: 12),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Gold Card Chip representation
                    Container(
                      width: 40,
                      height: 30,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFD4AF37)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "TOTAL NET BANK BALANCE",
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹${_totalBalance.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "**** **** **** CLIKS",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontFamily: 'monospace',
                            letterSpacing: 1.5,
                          ),
                        ),
                        Icon(Icons.contactless_rounded, color: Colors.white38, size: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _headerAction(
              Icons.add_rounded,
              "Replenish Corporate Vault",
              primary.withValues(alpha: 0.08),
              primary,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WalletDashboardScreen(),
                  ),
                ).then((_) => _loadPaymentsData());
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _headerAction(IconData icon, String label, Color bg, Color text, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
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
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(bool isWide, BuildContext context) {
    final categories = [
      {
        "label": "People",
        "icon": Icons.people_rounded,
        "color": Colors.indigo,
      },
      {
        "label": "Wallet",
        "icon": Icons.account_balance_wallet_rounded,
        "color": Colors.blue,
      },
      {
        "label": "Transactions",
        "icon": Icons.receipt_long_rounded,
        "color": Colors.green,
      },
      {
        "label": "Split & Collect",
        "icon": Icons.splitscreen_rounded,
        "color": Colors.orange,
      },
      {
        "label": "Collect",
        "icon": Icons.event_note_rounded,
        "color": Colors.teal,
      },
      {
        "label": "Payment Requests",
        "icon": Icons.request_quote_rounded,
        "color": Colors.pink,
      },
      {
        "label": "Rewards",
        "icon": Icons.stars_rounded,
        "color": Colors.amber,
      },
      {
        "label": "Offers",
        "icon": Icons.local_offer_rounded,
        "color": Colors.deepOrange,
      },
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide ? 4 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return InkWell(
          onTap: () {
            final String label = cat["label"] as String;
            if (label == "People") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PeopleNetworkScreen(),
                ),
              ).then((_) => _loadPaymentsData());
            } else if (label == "Wallet") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SegregatedWalletScreen(),
                ),
              ).then((_) => _loadPaymentsData());
            } else if (label == "Transactions") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WalletDashboardScreen(),
                ),
              ).then((_) => _loadPaymentsData());
            } else if (label == "Split & Collect") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SplitCollectScreen(),
                ),
              ).then((_) => _loadPaymentsData());
            } else if (label == "Collect") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PaymentPlanScreen(),
                ),
              ).then((_) => _loadPaymentsData());
            } else if (label == "Payment Requests") {
              _showPaymentRequestsSheet(context);
            } else if (label == "Rewards") {
              _showRewardsSheet(context);
            } else if (label == "Offers") {
              _showOffersSheet(context);
            }
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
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
                Icon(
                  cat["icon"] as IconData,
                  color: cat["color"] as Color,
                  size: 20,
                ),
                Text(
                  cat["label"] as String,
                  style: const TextStyle(
                    color: textMain,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPeopleRow(BuildContext context) {
    if (_peopleList.isEmpty) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PeopleNetworkScreen(),
            ),
          ).then((_) => _loadPaymentsData());
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group_add_rounded, color: primary, size: 18),
              SizedBox(width: 8),
              Text(
                "Enlist First Contact Partner",
                style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 90,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        scrollDirection: Axis.horizontal,
        itemCount: _peopleList.length + 1,
        itemBuilder: (context, index) {
          if (index == _peopleList.length) {
            // "Add New" visual action
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PeopleNetworkScreen(),
                  ),
                ).then((_) => _loadPaymentsData());
              },
              child: const Padding(
                padding: EdgeInsets.only(right: 18),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Color(0xFFF1F5F9),
                      child: Icon(Icons.add_rounded, color: textSub, size: 22),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Add Contact",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: textSub,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final p = _peopleList[index];
          final String name = p["name"] ?? 'Partner';
          final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

          // Curate harmonic colors based on names
          final Color themeColor = Colors.primaries[name.hashCode % Colors.primaries.length];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PeopleNetworkScreen(
                    preSelectedContactId: name,
                  ),
                ),
              ).then((_) => _loadPaymentsData());
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: themeColor.withValues(alpha: 0.12),
                    child: Text(
                      initial,
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 60,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: textSub,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionHistory(BuildContext context) {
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
            Icon(Icons.payment_rounded, color: textSub, size: 40),
            SizedBox(height: 12),
            Text(
              "Empty Payments Ledger",
              style: TextStyle(color: textMain, fontWeight: FontWeight.bold, fontSize: 15),
            ),
            SizedBox(height: 4),
            Text(
              "Use the active bottom sheet button to trigger corporate transactions.",
              textAlign: TextAlign.center,
              style: TextStyle(color: textSub, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
        separatorBuilder: (context, index) => const Divider(height: 1, indent: 64, color: Color(0xFFF8FAFC)),
        itemBuilder: (context, index) {
          final item = _recentTransactions[index];
          final String type = item['type'] ?? 'pay';
          final bool isCredit = type == 'receive';
          final double amt = double.tryParse(item['amount']?.toString() ?? '0') ?? 0.0;
          final String party = item['party_name'] ?? 'General Outflow';
          final String mode = item['payment_mode'] ?? 'UPI';
          final String notes = item['notes'] ?? 'Matched';

          final Color themeColor = isCredit ? greenTheme : redTheme;

          return Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isCredit ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                    color: themeColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        party,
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
                        "$mode • $notes",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: textSub, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Text(
                  "${isCredit ? '+' : '-'}₹${amt.toStringAsFixed(0)}",
                  style: TextStyle(
                    color: isCredit ? greenTheme : textMain,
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

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: textMain,
        fontSize: 16,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildSectionHeaderWithAction(String title, String actionLabel, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionHeader(title),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  void _showRewardsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Loyalty Rewards", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textMain)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEA580C), Color(0xFFF59E0B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("ACTIVE LOYALTY POINTS BALANCE", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                    SizedBox(height: 8),
                    Text("2,850 Points", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                    SizedBox(height: 4),
                    Text("Equivalent to ₹285.00 cash credit value", style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text("HOW TO EARN POINTS", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: textSub, letterSpacing: 1)),
              const SizedBox(height: 12),
              _buildRewardRuleTile(Icons.shopping_bag_rounded, "Sales Invoices Settlement", "Earn 1.5% equivalent points on every cleared client receipt"),
              _buildRewardRuleTile(Icons.payment_rounded, "Prompt Vendor Settlement", "Settle purchase ledger bills within 7 days to trigger 100 bonus pts"),
              _buildRewardRuleTile(Icons.people_alt_rounded, "B2B Partner Referrals", "Earn 500 bonus points for onboarding verified enterprise contacts"),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Points redemption submitted to processing queue!"), backgroundColor: primary),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text("Redeem Stored Points", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRewardRuleTile(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: primary, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: textMain)),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(fontSize: 10.5, color: textSub, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOffersSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Promotions & Offers", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textMain)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text("ACTIVE ENTERPRISE COUPONS", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: textSub, letterSpacing: 1)),
              const SizedBox(height: 12),
              _buildCouponTile("FESTIVE10", "10% off sales invoice discount up to ₹1,500.00", "Valid until July 31, 2026"),
              _buildCouponTile("B2B500", "Flat ₹500.00 cashback on purchasing supplies value above ₹25,000.00", "Valid until June 30, 2026"),
              _buildCouponTile("PROMO18", "Exclusive GST waiver configuration for newly onboarded clients", "First 3 invoices"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCouponTile(String code, String desc, String validity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: primary)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 11.5, color: textMain, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(validity, style: const TextStyle(fontSize: 10, color: textSub, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded, color: textSub, size: 18),
            onPressed: () {
              // Mock copy
            },
          ),
        ],
      ),
    );
  }

  void _showPaymentRequestsSheet(BuildContext context) {
    final reqAmountController = TextEditingController();
    final reqPartyController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Payment Requests", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textMain)),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text("GENERATE NEW UPI COLLECT REQUEST", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: textSub, letterSpacing: 1)),
                const SizedBox(height: 12),
                TextField(
                  controller: reqPartyController,
                  decoration: InputDecoration(
                    labelText: "Client / Partner Name",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reqAmountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Amount (₹)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      final party = reqPartyController.text.trim();
                      final amount = reqAmountController.text.trim();
                      if (party.isEmpty || amount.isEmpty) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Collect request of ₹$amount generated and shared with $party!"), backgroundColor: primary),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("Generate Request", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddPaymentSheet(BuildContext context) {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController noteController = TextEditingController();

    String selectedType = "Outflow (Supplier)"; // Outflow (Supplier) or Inflow (Customer)
    String selectedAssociate = _peopleList.isNotEmpty ? _peopleList[0]['name'] : 'General Partner';
    String selectedMode = "UPI";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter sheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Create Vault Payment",
                      style: TextStyle(
                        color: textMain,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Directly update CLIKS ledger accounts records",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Amount Input
                    const Text(
                      "TRANSACTION AMOUNT",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(
                          color: textMain,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                        decoration: const InputDecoration(
                          hintText: "0.00",
                          prefixText: "₹ ",
                          prefixStyle: TextStyle(
                            color: primary,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Toggle: Outflow vs Inflow
                    const Text(
                      "TRANSACTION TYPE",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: ["Outflow (Supplier)", "Inflow (Customer)"].map((type) {
                        final bool isSelected = selectedType == type;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => sheetState(() => selectedType = type),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? primary : bg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? primary : const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  type,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : textMain,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Select Associate
                    const Text(
                      "SELECT ASSOCIATE PARTNER",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _peopleList.isEmpty
                        ? GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PeopleNetworkScreen(),
                                ),
                              ).then((_) => _loadPaymentsData());
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_circle_outline, color: primary, size: 16),
                                  SizedBox(width: 6),
                                  Text(
                                    "No associates found. Enlist partner first.",
                                    style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SizedBox(
                            height: 38,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: _peopleList.map((associate) {
                                final String name = associate['name'] ?? 'Partner';
                                final bool isSelected = selectedAssociate == name;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(name),
                                    selected: isSelected,
                                    onSelected: (val) {
                                      if (val) sheetState(() => selectedAssociate = name);
                                    },
                                    selectedColor: primary.withValues(alpha: 0.12),
                                    labelStyle: TextStyle(
                                      color: isSelected ? primary : textMain,
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                    backgroundColor: bg,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: isSelected ? primary : const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                    const SizedBox(height: 16),

                    // Payment Mode Dropdown
                    const Text(
                      "PAYMENT MODE",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: ["UPI", "Cash", "Bank Transfer", "Credit"].map((mode) {
                          final bool isSelected = selectedMode == mode;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(mode),
                              selected: isSelected,
                              onSelected: (val) {
                                if (val) sheetState(() => selectedMode = mode);
                              },
                              selectedColor: primary.withValues(alpha: 0.12),
                              labelStyle: TextStyle(
                                color: isSelected ? primary : textMain,
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              backgroundColor: bg,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isSelected ? primary : const Color(0xFFE2E8F0),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Notes
                    const Text(
                      "REFERENCE NOTES",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: noteController,
                        style: const TextStyle(color: textMain, fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: "Ref number or transaction note...",
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () async {
                          final amtStr = amountController.text.trim();
                          if (amtStr.isNotEmpty) {
                            final double? parsedAmt = double.tryParse(amtStr);
                            if (parsedAmt == null || parsedAmt <= 0) return;

                            Navigator.pop(context);
                            setState(() {
                              _isLoading = true;
                            });

                            try {
                              if (selectedType.startsWith("Outflow")) {
                                // supplier_name
                                await _apiService.post('/payments/pay', body: {
                                  'amount': parsedAmt,
                                  'supplier_name': selectedAssociate,
                                  'payment_mode': selectedMode,
                                  'notes': noteController.text.trim().isNotEmpty ? noteController.text.trim() : 'Vault Payout',
                                });
                              } else {
                                // customer_name
                                await _apiService.post('/payments/receive', body: {
                                  'amount': parsedAmt,
                                  'customer_name': selectedAssociate,
                                  'payment_mode': selectedMode,
                                  'notes': noteController.text.trim().isNotEmpty ? noteController.text.trim() : 'Vault Incoming',
                                });
                              }

                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Success: ₹${parsedAmt.toStringAsFixed(0)} logged to $selectedAssociate ($selectedMode)"),
                                  backgroundColor: primary,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Error committing payment transaction: $e"),
                                  backgroundColor: Colors.redAccent,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            }

                            _loadPaymentsData();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 1,
                        ),
                        child: const Text(
                          "Confirm Vault Transaction",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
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
}

class _CustomFabLocation extends FloatingActionButtonLocation {
  const _CustomFabLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final double x = geometry.scaffoldSize.width - geometry.floatingActionButtonSize.width - 20;
    final double y = geometry.scaffoldSize.height - geometry.floatingActionButtonSize.height - 110;
    return Offset(x, y);
  }
}
