import 'package:flutter/material.dart';

class RecurringSubscriptionsLayout extends StatelessWidget {
  final List<Map<String, dynamic>> subscriptions;

  const RecurringSubscriptionsLayout({
    super.key,
    required this.subscriptions,
  });

  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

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
          const Text("Recurring Subscriptions", style: TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text("Autoposting active SaaS/Office subscriptions", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500)),
          const SizedBox(height: 20),

          if (subscriptions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  "No active recurring subscriptions detected.",
                  style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else
            ...subscriptions.map((s) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: Color(0xFFF3E8FF), shape: BoxShape.circle),
                      child: const Icon(Icons.sync_rounded, color: Colors.purple, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s["name"]?.toString() ?? 'SaaS Subscription', style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold)),
                          Text("${s["limit"] ?? 'Renews monthly'} • Owner: ${s["owner"] ?? 'Admin'}", style: const TextStyle(color: textSub, fontSize: 9)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(s["cost"]?.toString() ?? '₹0', style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
