import 'package:flutter/material.dart';
import '../models/supplier_item.dart';

class SupplierCardItem extends StatelessWidget {
  final SupplierItem supplier;
  final VoidCallback onStatusToggle;
  final VoidCallback onViewLedger;

  const SupplierCardItem({
    super.key,
    required this.supplier,
    required this.onStatusToggle,
    required this.onViewLedger,
  });

  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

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
    final bool isOwed = supplier.openingBalance > 0;
    final bool isAdvance = supplier.openingBalance < 0;
    final balanceColor = isOwed
        ? const Color(0xFFEF4444)
        : isAdvance
            ? const Color(0xFF059669)
            : textSub;

    final isStatusActive = supplier.status == 'Active';
    final statusColor = isStatusActive ? const Color(0xFF10B981) : const Color(0xFF64748B);
    final statusBg = isStatusActive ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              color: isStatusActive ? const Color(0xFF10B981) : const Color(0xFF64748B),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              supplier.businessName,
                              style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Code: ${supplier.code} • ${supplier.supplierType}",
                              style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: statusColor.withValues(alpha: 0.1), width: 1),
                        ),
                        child: Text(
                          supplier.status.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("CONTACT PERSON", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              supplier.contactPerson,
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("MOBILE NUMBER", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              supplier.mobile,
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("GSTIN & STATE", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${supplier.gstin} (${supplier.stateOfSupply})",
                              style: const TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("PAYABLE BALANCE", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(supplier.openingBalance),
                              style: TextStyle(color: balanceColor, fontSize: 12, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_rounded, size: 12, color: textSub),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "${supplier.city}, ${supplier.pincode}",
                                style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                        ),
                        child: Row(
                          children: [
                            _buildMiniActionIcon(Icons.bar_chart_rounded, onViewLedger),
                            _buildMiniActionIcon(
                              supplier.status == 'Active' ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              onStatusToggle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniActionIcon(IconData icon, VoidCallback tap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 13,
            color: textSub,
          ),
        ),
      ),
    );
  }
}
