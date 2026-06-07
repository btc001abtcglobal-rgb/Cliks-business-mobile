import 'dart:math';
import 'package:flutter/material.dart';
import 'package:btc_business/core/services/api_service.dart';

class WalletTransaction {
  final String id;
  final DateTime dateTime;
  final String description;
  final bool isInflow; // true for IN, false for OUT
  final double amount;

  WalletTransaction({
    required this.id,
    required this.dateTime,
    required this.description,
    required this.isInflow,
    required this.amount,
  });
}

class WalletDashboardScreen extends StatefulWidget {
  const WalletDashboardScreen({super.key});

  @override
  State<WalletDashboardScreen> createState() => _WalletDashboardScreenState();
}

class _WalletDashboardScreenState extends State<WalletDashboardScreen> {
  // --- Design Tokens ---
  static const Color primary = Color(0xFF1B6B3A);
  static const Color accent = Color(0xFF10B981);
  static const Color bg = Color(0xFFF8FAFC); // Slate-50 background
  static const Color surface = Colors.white;
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  // Custom high-fidelity material theme colors
  static const Color greenTheme = Color(0xFF10B981);
  static const Color redTheme = Color(0xFFF43F5E);
  static const Color tealTheme = Color(0xFF14B8A6);

  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;

  double _currentBalance = 0.0;
  List<WalletTransaction> _allTransactions = [];

  String _searchQuery = '';
  String _activeFilter = 'All'; // 'All', 'Inflow', 'Outflow'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWalletData() async {
    setState(() {
      _errorMessage = null;
    });

    try {
      final reports = await _apiService.get('/payments/reports');
      double balanceSum = 0.0;
      final List<WalletTransaction> transactions = [];

      if (reports != null && reports['success'] == true) {
        final Map<String, dynamic> data = Map<String, dynamic>.from(reports['data'] ?? {});

        // 1. Calculate balance across accounts
        final List<dynamic> accounts = data['accounts'] ?? [];
        for (var item in accounts) {
          balanceSum += double.tryParse(item['current_balance']?.toString() ?? '') ?? 0.0;
        }

        // 2. Map recent receivables (inflows)
        final List<dynamic> recs = data['receivables'] ?? [];
        for (var item in recs) {
          transactions.add(WalletTransaction(
            id: "TX-${item['id'] ?? Random().nextInt(10000)}",
            dateTime: DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now(),
            description: "${item['party_name'] ?? 'Corporate Inflow'} • ${item['notes'] ?? 'Matched'}",
            isInflow: true,
            amount: double.tryParse(item['amount']?.toString() ?? '') ?? 0.0,
          ));
        }

        // 3. Map recent payables (outflows)
        final List<dynamic> pays = data['payables'] ?? [];
        for (var item in pays) {
          transactions.add(WalletTransaction(
            id: "TX-${item['id'] ?? Random().nextInt(10000)}",
            dateTime: DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now(),
            description: "${item['party_name'] ?? 'Supplier Outflow'} • ${item['notes'] ?? 'Payout'}",
            isInflow: false,
            amount: double.tryParse(item['amount']?.toString() ?? '') ?? 0.0,
          ));
        }

        // Sort by date descending (latest first)
        transactions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      }

      setState(() {
        _currentBalance = balanceSum;
        _allTransactions = transactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to synchronize wallet balance: $e";
        _isLoading = false;
      });
    }
  }

  // --- Custom Formatters ---
  String _formatCurrency(double amount) {
    String numStr = amount.toStringAsFixed(2);
    List<String> parts = numStr.split('.');
    String integerPart = parts[0];
    String decimalPart = parts[1];

    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    String formattedInteger = integerPart.replaceAllMapped(reg, (Match m) => '${m[1]},');
    return '₹ $formattedInteger.$decimalPart';
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String day = dt.day.toString().padLeft(2, '0');
    String month = months[dt.month - 1];
    String year = dt.year.toString();
    int hour = dt.hour;
    String period = 'AM';
    if (hour >= 12) {
      period = 'PM';
      if (hour > 12) hour -= 12;
    }
    if (hour == 0) hour = 12;
    String hourStr = hour.toString().padLeft(2, '0');
    String minuteStr = dt.minute.toString().padLeft(2, '0');
    return '$day $month $year • $hourStr:$minuteStr $period';
  }

  // --- Add Money Action (Commits to backend SQLite) ---
  Future<void> _addMoney(double amount, String note) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _apiService.post('/payments/receive', body: {
        'amount': amount,
        'customer_name': 'Corporate Top-up',
        'payment_mode': 'UPI',
        'notes': note.isNotEmpty ? note : 'Replenish corporate wallet',
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Successfully top-up ${_formatCurrency(amount)} to Business Wallet!',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          backgroundColor: primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to perform top-up: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }

    _loadWalletData();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final bool isWide = size.width > 720;

    // Filter transactions based on search query & active filter tab
    final filteredTransactions = _allTransactions.where((t) {
      final query = _searchQuery.toLowerCase();
      final matchesSearch = t.id.toLowerCase().contains(query) ||
          t.description.toLowerCase().contains(query);
      
      if (!matchesSearch) return false;
      if (_activeFilter == 'Inflow') return t.isInflow;
      if (_activeFilter == 'Outflow') return !t.isInflow;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: textMain, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Business Corporate Wallet",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadWalletData,
            icon: const Icon(Icons.sync_rounded, color: primary),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primary,
          onRefresh: _loadWalletData,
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
                              onPressed: _loadWalletData,
                              icon: const Icon(Icons.sync_rounded),
                              label: const Text("Sync Ledger"),
                              style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    )
                  : isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Column: Stored Balance Modern Hub & Operations
                            Expanded(
                              flex: 4,
                              child: SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 40),
                                child: Column(
                                  children: [
                                    _buildModernBalanceHub(),
                                    const SizedBox(height: 12),
                                    _buildPrimaryActionRow(context),
                                  ],
                                ),
                              ),
                            ),
                            // Sleek Vertical Divider
                            Container(
                              width: 1,
                              color: Colors.grey.shade200,
                              margin: const EdgeInsets.symmetric(vertical: 24),
                            ),
                            // Right Column: Transaction Search, Filters & Feed Items
                            Expanded(
                              flex: 6,
                              child: SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                                child: _buildHistorySection(filteredTransactions),
                              ),
                            ),
                          ],
                        )
                      : SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 60),
                          child: Column(
                            children: [
                              _buildModernBalanceHub(),
                              const SizedBox(height: 8),
                              _buildPrimaryActionRow(context),
                              const SizedBox(height: 32),
                              _buildHistorySection(filteredTransactions),
                            ],
                          ),
                        ),
        ),
      ),
    );
  }

  Widget _buildModernBalanceHub() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with modern title & a pulsing status light
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    color: primary,
                    size: 16,
                  ),
                  SizedBox(width: 8),
                  Text(
                    "STORED VALUE ACCOUNT",
                    style: TextStyle(
                      color: textSub,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              // Pulse Green Active Light
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5), // Soft green background
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: accent, // Pulse indicator
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      "Secure Live",
                      style: TextStyle(
                        color: Color(0xFF065F46),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Large main balance typography
          const Text(
            "Dynamic Aggregate Balance",
            style: TextStyle(
              color: textSub,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatCurrency(_currentBalance),
            style: const TextStyle(
              color: textMain,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 20),
          // Account stats divider
          Container(
            height: 1,
            color: const Color(0xFFF1F5F9),
          ),
          const SizedBox(height: 16),
          // Account quick information rows (clean details)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildModernHubStat("Portfolio Type", "Bank Ledger"),
              _buildModernHubStat("Currency", "INR (₹)"),
              _buildModernHubStat("Transactions Count", "${_allTransactions.length}"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernHubStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: textSub,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: textMain,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryActionRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTap: () => _showAddMoneyBottomSheet(context),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primary, accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                color: Colors.white,
                size: 22,
              ),
              SizedBox(width: 10),
              Text(
                "Add Money to Stored Wallet",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySection(List<WalletTransaction> filteredTransactions) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Transaction Ledger History",
            style: TextStyle(
              color: textMain,
              fontSize: 17,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          // Glassmorphic search input
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              style: const TextStyle(color: textMain, fontSize: 14),
              decoration: const InputDecoration(
                hintText: "Search descriptions or IDs...",
                hintStyle: TextStyle(color: textSub, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, color: textSub, size: 20),
                prefixIconConstraints: BoxConstraints(minWidth: 32, minHeight: 20),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Segmented Filter Tabs ChoiceChips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Inflow', 'Outflow'].map((filter) {
                final bool isSelected = _activeFilter == filter;
                Color chipColor = primary;
                if (filter == 'Inflow') chipColor = greenTheme;
                if (filter == 'Outflow') chipColor = redTheme;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (filter != 'All')
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? Colors.white : chipColor,
                            ),
                          ),
                        Text(filter),
                      ],
                    ),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _activeFilter = filter;
                        });
                      }
                    },
                    selectedColor: primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : textMain,
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                      fontSize: 12,
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? primary : const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          // Transaction feed or empty layout
          if (filteredTransactions.isEmpty)
            _buildEmptyState()
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: filteredTransactions.length,
              itemBuilder: (context, index) {
                final transaction = filteredTransactions[index];
                return _buildTransactionItem(transaction);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, color: Colors.grey.shade300, size: 48),
          const SizedBox(height: 16),
          const Text(
            "No Dynamic Match Found",
            style: TextStyle(
              color: textMain,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "No record matches for \"$_searchQuery\"",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textSub,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(WalletTransaction t) {
    final Color iconColor = t.isInflow ? greenTheme : redTheme;
    final Color iconBg = t.isInflow ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          // Circular directional badge
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              t.isInflow ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: iconColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          // Metadata descriptions
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textMain,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(t.dateTime),
                  style: const TextStyle(
                    color: textSub,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.id,
                  style: const TextStyle(
                    color: textSub,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Contrasting cash amount
          Text(
            '${t.isInflow ? "+" : "-"} ${_formatCurrency(t.amount).replaceAll("₹ ", "₹")}',
            style: TextStyle(
              color: iconColor,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // --- Add Money Modal (Bottom Sheet) ---
  void _showAddMoneyBottomSheet(BuildContext parentContext) {
    final TextEditingController amountController = TextEditingController(text: "500.00");
    final TextEditingController noteController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Add Money to Stored Vault",
                            style: TextStyle(
                              color: textMain,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Load Amount Input
                      const Text(
                        "LOAD CORPORATE AMOUNT (INR)",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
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
                        child: TextFormField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            color: textMain,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter an amount';
                            }
                            final double? amt = double.tryParse(value.trim());
                            if (amt == null || amt <= 0) {
                              return 'Please enter a valid amount greater than 0';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            prefixText: "₹ ",
                            prefixStyle: TextStyle(
                              color: primary,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                            border: InputBorder.none,
                            hintText: "0.00",
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Quick select amount chips
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [500.0, 1000.0, 5000.0, 10000.0].map((quickAmt) {
                          final double currentInput = double.tryParse(amountController.text) ?? 0.0;
                          final bool isSelected = currentInput == quickAmt;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    amountController.text = quickAmt.toStringAsFixed(2);
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? primary.withValues(alpha: 0.1) : Colors.white,
                                    border: Border.all(
                                      color: isSelected ? primary : const Color(0xFFE2E8F0),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "+₹${quickAmt.toInt()}",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: isSelected ? primary : textMain,
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Brief Note Input
                      const Text(
                        "BRIEF TOP-UP NOTES / DESCRIPTION",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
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
                        child: TextFormField(
                          controller: noteController,
                          textCapitalization: TextCapitalization.sentences,
                          style: const TextStyle(
                            color: textMain,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(
                            hintText: "e.g. Corporate bank load, cash sync",
                            hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 13),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Confirm Load Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final double loadedAmt = double.parse(amountController.text.trim());
                              final String note = noteController.text.trim();
                              Navigator.pop(context);
                              _addMoney(loadedAmt, note);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Confirm Secure Vault Load",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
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
}
