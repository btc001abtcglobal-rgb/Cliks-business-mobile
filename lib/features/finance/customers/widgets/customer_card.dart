import 'package:flutter/material.dart';
import '../models/customer_model.dart';

class CustomerCard extends StatefulWidget {
  final CustomerModel customer;
  final VoidCallback onRewardTap;
  final VoidCallback onDeleteTap;
  final String Function(double) formatCurrency;

  const CustomerCard({
    super.key,
    required this.customer,
    required this.onRewardTap,
    required this.onDeleteTap,
    required this.formatCurrency,
  });

  @override
  State<CustomerCard> createState() => _CustomerCardState();
}

class _CustomerCardState extends State<CustomerCard> {
  bool _isExpanded = false;

  // --- Premium Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    final isActive = widget.customer.status.toLowerCase() == 'active';
    final hasBalance = widget.customer.outstandingBalance > 0.0;

    final statusColor = isActive ? const Color(0xFF10B981) : const Color(0xFF64748B);
    final statusBg = isActive ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9);

    final String initials = widget.customer.name.isEmpty
        ? 'CU'
        : widget.customer.name
            .trim()
            .split(' ')
            .map((e) => e.isNotEmpty ? e[0] : '')
            .take(2)
            .join()
            .toUpperCase();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Status Top Accent Line
            Container(height: 4.5, color: statusColor),
            InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Info Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: primaryPink.withValues(alpha: 0.08),
                              child: Text(
                                initials,
                                style: const TextStyle(color: primaryPink, fontSize: 13, fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.customer.name,
                                  style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.customer.phone,
                                  style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(10)),
                              child: Text(
                                widget.customer.status.toUpperCase(),
                                style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: textSub,
                              size: 18,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Ledger Metrics Grid
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade100),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "RECEIVABLE CREDIT",
                                  style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.formatCurrency(widget.customer.outstandingBalance),
                                  style: TextStyle(
                                    color: hasBalance ? const Color(0xFFEF4444) : textMain,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade100),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "LOYALTY LEDGER",
                                  style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${widget.customer.loyaltyPoints} pts",
                                  style: const TextStyle(
                                    color: Color(0xFFD97706),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Expandable Details (GSTIN, Billing, Shipping, Email)
                    if (_isExpanded) ...[
                      const SizedBox(height: 16),
                      const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 16),
                      if (widget.customer.gstin.isNotEmpty) ...[
                        _buildDetailRow("GSTIN Number", widget.customer.gstin),
                        const SizedBox(height: 8),
                      ],
                      if (widget.customer.email.isNotEmpty) ...[
                        _buildDetailRow("Email Ledger", widget.customer.email),
                        const SizedBox(height: 8),
                      ],
                      if (widget.customer.billingAddress.isNotEmpty) ...[
                        _buildDetailRow("Billing Address", widget.customer.billingAddress),
                        const SizedBox(height: 8),
                      ],
                      if (widget.customer.shippingAddress.isNotEmpty) ...[
                        _buildDetailRow("Shipping Location", widget.customer.shippingAddress),
                        const SizedBox(height: 8),
                      ],
                    ],

                    const SizedBox(height: 16),
                    const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 12),

                    // Card Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.customer.email.isEmpty ? "No email recorded" : widget.customer.email,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Row(
                          children: [
                            // Loyalty Reward action
                            _buildActionIcon(Icons.card_giftcard_rounded, widget.onRewardTap, tooltip: "Reward Loyalty"),
                            const SizedBox(width: 8),
                            // Delete action
                            _buildActionIcon(
                              Icons.delete_outline_rounded,
                              () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text("Remove Customer", style: TextStyle(fontWeight: FontWeight.bold)),
                                    content: Text("Are you sure you want to remove ${widget.customer.name}? This will clear local list reference."),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          widget.onDeleteTap();
                                        },
                                        child: const Text("Remove", style: TextStyle(color: Colors.redAccent)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              isDelete: true,
                              tooltip: "Delete Client",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.3),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildActionIcon(IconData icon, VoidCallback tap, {bool isDelete = false, required String tooltip}) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDelete ? const Color(0xFFFEF2F2) : const Color(0xFFF8FAFC),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 15,
            color: isDelete ? const Color(0xFFEF4444) : textSub,
          ),
        ),
      ),
    );
  }
}
