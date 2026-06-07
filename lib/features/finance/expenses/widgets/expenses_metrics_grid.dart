import 'package:flutter/material.dart';

class ExpensesMetricsGrid extends StatelessWidget {
  final double opsCosts;
  final double itc;
  final int claimsCount;
  final int recurringsCount;

  const ExpensesMetricsGrid({
    super.key,
    required this.opsCosts,
    required this.itc,
    required this.claimsCount,
    this.recurringsCount = 0,
  });

  static const Color accentPink = Color(0xFFE5255C);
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
    return Padding(
      padding: const EdgeInsets.all(20),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _buildStatsMetricCard(
                    "TOTAL OPERATIONAL COSTS (MTD)",
                    _formatCurrency(opsCosts),
                    accentPink,
                    Icons.trending_down_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildStatsMetricCard(
                    "ACTIVE MONTHLY RECURRINGS",
                    "$recurringsCount Automations",
                    const Color(0xFF8B5CF6), // Purple
                    Icons.schedule_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  _buildStatsMetricCard(
                    "GST INPUT TAX CREDITS (ITC)",
                    _formatCurrency(itc),
                    const Color(0xFF3B82F6), // Blue
                    Icons.percent_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildStatsMetricCard(
                    "PENDING STAFF CLAIMS",
                    "$claimsCount Claims",
                    const Color(0xFF10B981), // Green
                    Icons.timer_rounded,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsMetricCard(String title, String value, Color themeColor, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 10, offset: const Offset(0, 4)),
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
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(icon, color: themeColor, size: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(color: themeColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              const Text("LIVE POSITION", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
