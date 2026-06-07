import 'package:flutter/material.dart';
import '../models/purchase_doc.dart';

class PurchaseDocumentCardItem extends StatelessWidget {
  final PurchaseDoc document;
  final VoidCallback onDelete;

  const PurchaseDocumentCardItem({
    super.key,
    required this.document,
    required this.onDelete,
  });

  static const Color primaryPink = Color(0xFFE5255C);
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryPurple = Color(0xFF8B5CF6);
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
    Color typeColor;
    switch (document.docType) {
      case 'PO':
        typeColor = primaryPink;
        break;
      case 'Bill':
        typeColor = primaryBlue;
        break;
      default:
        typeColor = primaryPurple;
    }

    final isCompleted = document.status == 'Completed';
    final statusColor = isCompleted ? const Color(0xFF10B981) : const Color(0xFFD97706);
    final statusBg = isCompleted ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB);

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
              color: typeColor,
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: typeColor.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.description_outlined, color: typeColor, size: 16),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            document.id,
                            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: statusColor.withValues(alpha: 0.1), width: 1),
                        ),
                        child: Text(
                          document.status.toUpperCase(),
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
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("SUPPLIER", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(document.supplierName, style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text("OUTWARD COST", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(_formatCurrency(document.grandTotal), style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 28, thickness: 1, color: Color(0xFFF1F5F9)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warehouse_rounded, size: 13, color: textSub),
                          const SizedBox(width: 6),
                          Text(
                            "Warehouse: ${document.warehouse}",
                            style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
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
                            _buildMiniActionIcon(Icons.print_rounded, () {}),
                            _buildMiniActionIcon(Icons.delete_outline_rounded, onDelete, isDelete: true),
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

  Widget _buildMiniActionIcon(IconData icon, VoidCallback tap, {bool isDelete = false}) {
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
            color: isDelete ? const Color(0xFFEF4444) : textSub,
          ),
        ),
      ),
    );
  }
}
