import 'package:flutter/material.dart';

class CustomerFilter extends StatelessWidget {
  final String activeTab;
  final String statusFilter;
  final ValueChanged<String> onTabChanged;
  final ValueChanged<String> onSearchQueryChanged;
  final ValueChanged<String> onStatusFilterChanged;

  // --- Design Tokens ---
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color primaryOrange = Color(0xFFD97706);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  const CustomerFilter({
    super.key,
    required this.activeTab,
    required this.statusFilter,
    required this.onTabChanged,
    required this.onSearchQueryChanged,
    required this.onStatusFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> statuses = ['All Accounts', 'Active', 'Inactive', 'With Balance'];

    return Column(
      children: [
        // Tabs Switching Selection Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildTabButton("Customer List", Icons.list_alt_rounded),
              const SizedBox(width: 8),
              _buildTabButton("Customer Reports", Icons.analytics_outlined),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Search Directory Input Field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              onChanged: onSearchQueryChanged,
              style: const TextStyle(fontSize: 13, color: textMain, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                hintText: "Search customer name or phone...",
                hintStyle: TextStyle(color: textSub, fontSize: 13),
                border: InputBorder.none,
                icon: Icon(Icons.search_rounded, color: textSub, size: 20),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Scrolling Filter Pills Integration
        if (activeTab == 'Customer List')
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: statuses.map((status) {
                final bool isSelected = statusFilter == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => onStatusFilterChanged(status),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? primaryOrange : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? primaryOrange : Colors.grey.shade200),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: primaryOrange.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: isSelected ? Colors.white : textSub,
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildTabButton(String tabTitle, IconData icon) {
    final bool isSelected = activeTab == tabTitle;
    return Expanded(
      child: InkWell(
        onTap: () => onTabChanged(tabTitle),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: isSelected ? primaryOrange.withValues(alpha: 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? primaryOrange : Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? primaryOrange : textSub),
              const SizedBox(width: 6),
              Text(
                tabTitle == "Customer List" ? "Clients Directory" : "Analytics Reports",
                style: TextStyle(
                  color: isSelected ? primaryOrange : textMain,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
