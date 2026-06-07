import 'package:flutter/material.dart';
import '../models/financial_entry.dart';

class DayBookLayout extends StatelessWidget {
  final List<FinancialEntry> entries;

  const DayBookLayout({
    super.key,
    required this.entries,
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

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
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
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Chronological Journal",
                    style: TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Real-time compliant ledger records.",
                    style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.book_rounded, color: textSub, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 24),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final e = entries[index];
              final isIncome = e.type == 'income';
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Date & Timeline Track
                    SizedBox(
                      width: 70,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatDate(e.date),
                            style: const TextStyle(
                              color: textSub,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "LIVE",
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Center Timeline line & dot
                    Column(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: 2,
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Ledger Info details card
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.narrative,
                                    style: const TextStyle(
                                      color: textMain,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${e.category} • ${e.accountMode}",
                                    style: const TextStyle(
                                      color: textSub,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "${isIncome ? '+' : '-'}${_formatCurrency(e.amount)}",
                              style: TextStyle(
                                color: isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
