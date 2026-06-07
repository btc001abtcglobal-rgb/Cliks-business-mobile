import 'package:flutter/material.dart';

class GstStatusBlock extends StatelessWidget {
  final double gstPayable;
  final VoidCallback onAddEntryTap;

  const GstStatusBlock({
    super.key,
    required this.gstPayable,
    required this.onAddEntryTap,
  });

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
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFDBEAFE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF2563EB), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "GST PAYABLE (18% FLAT INDEX)",
                    style: TextStyle(
                      color: Color(0xFF1E3A8A),
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatCurrency(gstPayable),
                    style: const TextStyle(
                      color: Color(0xFF1D4ED8),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onAddEntryTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text(
                    "Entry",
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
