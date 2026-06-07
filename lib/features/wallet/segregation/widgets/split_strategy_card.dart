import 'package:flutter/material.dart';
import '../models/split_strategy.dart';

class SplitStrategyCard extends StatelessWidget {
  final SplitStrategy strategy;
  final VoidCallback onDelete;

  const SplitStrategyCard({
    super.key,
    required this.strategy,
    required this.onDelete,
  });

  static const Color cardBg = Colors.white;
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  final List<Color> _allocationPalette = const [
    Color(0xFF10B981), // Emerald
    Color(0xFF0EA5E9), // Sky Blue
    Color(0xFF6366F1), // Indigo
    Color(0xFFF59E0B), // Amber
    Color(0xFFEC4899), // Pink
    Color(0xFF8B5CF6), // Purple
    Color(0xFF14B8A6), // Teal
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.grey.shade50,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strategy.name,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: textMain),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          strategy.description.isEmpty ? 'No description provided' : strategy.description,
                          style: const TextStyle(color: textSub, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () {
                      _showDeleteConfirmation(context);
                    },
                  )
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            if (strategy.allocations.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: _buildAllocationHorizontalBar(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: List.generate(strategy.allocations.length, (index) {
                    final item = strategy.allocations[index];
                    final label = item.label;
                    final percentage = item.percentage;
                    final color = _allocationPalette[index % _allocationPalette.length];

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "$label ($percentage%)",
                          style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    );
                  }),
                ),
              )
            ] else
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "No allocation ratios specified.",
                  style: TextStyle(color: textSub, fontSize: 13, fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllocationHorizontalBar() {
    return Container(
      height: 24,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: List.generate(strategy.allocations.length, (index) {
            final item = strategy.allocations[index];
            final pct = item.percentage;
            final color = _allocationPalette[index % _allocationPalette.length];

            if (pct <= 0) return const SizedBox.shrink();

            return Expanded(
              flex: pct,
              child: Container(
                color: color,
                child: Center(
                  child: Text(
                    "$pct%",
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text("Delete Strategy", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to delete the '${strategy.name}' split rules strategy?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              onDelete();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
