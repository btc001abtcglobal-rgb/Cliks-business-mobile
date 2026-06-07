import 'package:flutter/material.dart';

class DepartmentBudgetsLayout extends StatelessWidget {
  final List<Map<String, dynamic>> budgets;

  const DepartmentBudgetsLayout({
    super.key,
    required this.budgets,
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
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Department Budgets & Limits", style: TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text("Live operational cost allocation cap", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500)),
          const SizedBox(height: 20),

          if (budgets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  "No active budgets allocated.",
                  style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else
            ...budgets.map((b) {
              final double pct = double.tryParse(b["pct"]?.toString() ?? '') ?? 0.0;
              final double spent = double.tryParse(b["spent"]?.toString() ?? '') ?? 0.0;
              final double total = double.tryParse(b["total"]?.toString() ?? '') ?? 
                                   double.tryParse(b["budget_limit"]?.toString() ?? '') ?? 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(b["dept"]?.toString() ?? b["category_name"]?.toString() ?? 'Category', style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold)),
                        Text(
                          "${_formatCurrency(spent)} / ${_formatCurrency(total)}",
                          style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade100,
                        color: pct >= 1.0 ? Colors.red : pct > 0.7 ? Colors.amber : accentPink,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
