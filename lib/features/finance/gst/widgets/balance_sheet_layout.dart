import 'package:flutter/material.dart';

class BalanceSheetLayout extends StatelessWidget {
  final double grossRevenue;
  final double totalExpenses;

  const BalanceSheetLayout({
    super.key,
    required this.grossRevenue,
    required this.totalExpenses,
  });

  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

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

  @override
  Widget build(BuildContext context) {
    final double cashAvailable = grossRevenue - totalExpenses;
    final double gstLiabilities = grossRevenue * 0.18;
    final double partnerCapital = cashAvailable - gstLiabilities;
    final double totalAssets = cashAvailable;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Assets Block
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "ASSETS",
                      style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "VALUED ACTIVE",
                        style: TextStyle(color: Color(0xFF2563EB), fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildBalanceSheetRow("Current Assets (Cash & Bank)", _formatCurrency(cashAvailable), false),
                _buildBalanceSheetRow("Fixed Assets (Hardware & Office)", _formatCurrency(0.0), false),
                _buildBalanceSheetRow("Trade Receivables", _formatCurrency(0.0), false),
                const Divider(height: 24, color: Color(0xFFF1F5F9)),
                _buildBalanceSheetRow("TOTAL ASSETS", _formatCurrency(totalAssets), true),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Liabilities & Equity Block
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "LIABILITIES & EQUITY",
                      style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "BALANCED H1",
                        style: TextStyle(color: Color(0xFFEF4444), fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildBalanceSheetRow("GST Compliance Liabilities (18%)", _formatCurrency(gstLiabilities), false),
                _buildBalanceSheetRow("Trade Payables", _formatCurrency(0.0), false),
                _buildBalanceSheetRow("Partner Capital Reserve", _formatCurrency(partnerCapital), false),
                const Divider(height: 24, color: Color(0xFFF1F5F9)),
                _buildBalanceSheetRow("TOTAL LIABILITIES & EQUITY", _formatCurrency(totalAssets), true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceSheetRow(String label, String value, bool isHeader) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isHeader ? textMain : const Color(0xFF475569),
                fontSize: 12,
                fontWeight: isHeader ? FontWeight.w900 : FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: isHeader ? const Color(0xFF1B6B3A) : textMain,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
