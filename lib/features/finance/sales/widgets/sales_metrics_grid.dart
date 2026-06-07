import 'package:flutter/material.dart';

class SalesMetricsGrid extends StatelessWidget {
  final double totalInvoiced;
  final double paidRevenue;
  final double outstandingBalance;
  final int activeClients;

  const SalesMetricsGrid({
    super.key,
    required this.totalInvoiced,
    required this.paidRevenue,
    required this.outstandingBalance,
    required this.activeClients,
  });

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Row(
        children: [
          _buildMetricGradientCard(
            "TOTAL INVOICED",
            _formatCurrency(totalInvoiced),
            [const Color(0xFF7C3AED), const Color(0xFFA78BFA)],
            Icons.trending_up_rounded,
          ),
          _buildMetricGradientCard(
            "PAID REVENUE",
            _formatCurrency(paidRevenue),
            [const Color(0xFF059669), const Color(0xFF34D399)],
            Icons.check_circle_outline_rounded,
          ),
          _buildMetricGradientCard(
            "OUTSTANDING BALANCE",
            _formatCurrency(outstandingBalance),
            [const Color(0xFFD97706), const Color(0xFFFBBF24)],
            Icons.error_outline_rounded,
          ),
          _buildMetricGradientCard(
            "ACTIVE CLIENTS",
            activeClients.toString(),
            [const Color(0xFF2563EB), const Color(0xFF38BDF8)],
            Icons.people_outline_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricGradientCard(String title, String val, List<Color> colors, IconData icon) {
    return Container(
      width: 165,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors[0].withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Icon(icon, color: Colors.white, size: 14),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            val,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Updated real-time",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 8,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
