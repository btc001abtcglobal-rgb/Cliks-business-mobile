import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/split_expense.dart';

class SplitDetailSheet extends StatelessWidget {
  final SplitExpense expense;
  final VoidCallback onDelete;

  const SplitDetailSheet({
    super.key,
    required this.expense,
    required this.onDelete,
  });

  static const Color primary = Color(0xFF1B6B3A);
  static const Color secondary = Color(0xFF10B981);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Slide Bar Indicator
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Allocation Receipt",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primary),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  expense.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textMain),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, dd MMMM yyyy').format(expense.date),
                  style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                // Breakdown Metrics Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text("TOTAL BILL", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text("₹${expense.totalAmount}", style: const TextStyle(color: primary, fontSize: 14, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      Column(
                        children: [
                          const Text("PAYER", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(expense.paidBy, style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      Column(
                        children: [
                          const Text("PROTOCOL", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            expense.splitType.toUpperCase(),
                            style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "MEMBER BREAKDOWN",
                  style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
                const SizedBox(height: 12),
                // List Participants
                ...expense.participants.map((p) {
                  final pFirst = p.name.isNotEmpty ? p.name[0].toUpperCase() : "?";
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [secondary, primary]),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              pFirst,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: const TextStyle(color: textMain, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                p.isSettled ? "RECONCILED" : "PENDING",
                                style: TextStyle(
                                  color: p.isSettled ? Colors.green : Colors.amber.shade800,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "₹${p.shareAmount}",
                          style: const TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 14),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          p.isSettled ? Icons.check_circle_rounded : Icons.pending_rounded,
                          color: p.isSettled ? Colors.green : Colors.amber.shade800,
                          size: 16,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          // Bottom Action Drawer
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.grey.shade50,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onDelete();
                    },
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    label: const Text("Discard Entry", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text("Close Info", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
