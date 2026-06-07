import 'package:flutter/material.dart';

class ChooseTemplateSheet extends StatefulWidget {
  final String initialTemplate;
  final ValueChanged<String> onTemplateSelected;

  const ChooseTemplateSheet({
    super.key,
    required this.initialTemplate,
    required this.onTemplateSelected,
  });

  @override
  State<ChooseTemplateSheet> createState() => _ChooseTemplateSheetState();
}

class _ChooseTemplateSheetState extends State<ChooseTemplateSheet> {
  late String _selectedTemplate;

  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color bg = Color(0xFFF8FAFC);

  final List<Map<String, dynamic>> templates = [
    {
      'name': 'Premium Corporate',
      'desc': 'Sleek Navy Enterprise',
      'color': Color(0xFF1E3A8A),
      'icon': Icons.business_rounded
    },
    {
      'name': 'Executive Standard',
      'desc': 'Clean Compliance Layout',
      'color': Color(0xFF0F172A),
      'icon': Icons.gavel_rounded
    },
    {
      'name': 'Modern Pro',
      'desc': 'Minimalist Sans-Serif Layout',
      'color': Color(0xFFE5255C),
      'icon': Icons.auto_awesome_rounded
    },
    {
      'name': 'Master Box Grid',
      'desc': 'Detailed Ledger Grid',
      'color': Color(0xFF059669),
      'icon': Icons.grid_on_rounded
    },
    {
      'name': 'Pro Accent Top',
      'desc': 'Luxury Color Block Header',
      'color': Color(0xFF7C3AED),
      'icon': Icons.view_headline_rounded
    },
    {
      'name': 'Thermal Receipt (POS)',
      'desc': '80mm Compact Roll Receipt',
      'color': Color(0xFFD97706),
      'icon': Icons.receipt_long_rounded
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedTemplate = widget.initialTemplate;
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 24, offset: Offset(0, -8)),
        ],
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Invoice Templates",
                        style: TextStyle(color: textMain, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Select layout designs for PDF receipts and prints.",
                        style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: bg, shape: BoxShape.circle),
                    child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              physics: const BouncingScrollPhysics(),
              children: [
                const Text(
                  "CHOOSE PREMIUM TEMPLATE",
                  style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2),
                ),
                const SizedBox(height: 14),
                
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                  ),
                  itemCount: templates.length,
                  itemBuilder: (context, idx) {
                    final t = templates[idx];
                    final String name = t['name']!;
                    final String desc = t['desc']!;
                    final Color primaryColor = t['color']!;
                    final IconData iconData = t['icon']!;
                    
                    final bool isSel = _selectedTemplate == name;
                    
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedTemplate = name;
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSel ? primaryColor.withValues(alpha: 0.03) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSel ? primaryColor : Colors.grey.shade200,
                            width: isSel ? 2.0 : 1.2,
                          ),
                          boxShadow: isSel
                              ? [BoxShadow(color: primaryColor.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))]
                              : null,
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(iconData, color: primaryColor, size: 18),
                                ),
                                if (isSel)
                                  Icon(Icons.check_circle_rounded, color: primaryColor, size: 18),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: -0.2),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  desc,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 24),
                const Text(
                  "LIVE REAL-TIME PREVIEW",
                  style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2),
                ),
                const SizedBox(height: 12),

                // Interactive Live Sample View
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.remove_red_eye_rounded, color: primaryPink, size: 14),
                          const SizedBox(width: 8),
                          Text(
                            "SYNTHESIZED PREVIEW (${_selectedTemplate.toUpperCase()})",
                            style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          Color templateColor = primaryPink;
                          if (_selectedTemplate == 'Premium Corporate') {
                            templateColor = const Color(0xFF1E3A8A);
                          } else if (_selectedTemplate == 'Executive Standard') {
                            templateColor = const Color(0xFF0F172A);
                          } else if (_selectedTemplate == 'Modern Pro') {
                            templateColor = const Color(0xFFE5255C);
                          } else if (_selectedTemplate == 'Master Box Grid') {
                            templateColor = const Color(0xFF059669);
                          } else if (_selectedTemplate == 'Pro Accent Top') {
                            templateColor = const Color(0xFF7C3AED);
                          } else if (_selectedTemplate == 'Thermal Receipt (POS)') {
                            templateColor = const Color(0xFF374151);
                          }

                          final bool isThermal = _selectedTemplate == 'Thermal Receipt (POS)';
                          final bool isAccentTop = _selectedTemplate == 'Pro Accent Top';
                          final bool isGrid = _selectedTemplate == 'Master Box Grid';

                          final double blockRadius = isThermal ? 0.0 : 16.0;

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(blockRadius),
                              border: Border.all(
                                color: isGrid ? templateColor.withValues(alpha: 0.3) : Colors.grey.shade100,
                                width: isGrid ? 2.0 : 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(blockRadius),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Colored top banner if "Pro Accent Top" is selected
                                  if (isAccentTop)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      color: templateColor,
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "BTC Enterprise",
                                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
                                          ),
                                          Text(
                                            "TAX INVOICE",
                                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                                          ),
                                        ],
                                      ),
                                    ),

                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Regular header (hidden on Pro Accent Top since it uses solid top banner)
                                        if (!isAccentTop) ...[
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "BTC Enterprise",
                                                style: TextStyle(color: isThermal ? Colors.black87 : textMain, fontSize: 14, fontWeight: FontWeight.w900, fontFamily: isThermal ? 'monospace' : null),
                                              ),
                                              Text(
                                                isThermal ? 'RECEIPT' : 'TAX INVOICE',
                                                style: TextStyle(color: isThermal ? Colors.black87 : templateColor, fontSize: 12, fontWeight: FontWeight.w900, fontFamily: isThermal ? 'monospace' : null),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            "Global Solutions & Compliance",
                                            style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w500, fontFamily: isThermal ? 'monospace' : null),
                                          ),
                                          const SizedBox(height: 12),
                                        ],

                                        if (isThermal)
                                          const Text("------------------------------------------", style: TextStyle(color: Colors.grey, fontSize: 10))
                                        else
                                          const Divider(height: 1),
                                        const SizedBox(height: 12),

                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text("BILL TO", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w800, fontFamily: isThermal ? 'monospace' : null)),
                                                const SizedBox(height: 2),
                                                Text("Selvaa Ltd.", style: TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text("INVOICE NO.", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w800, fontFamily: isThermal ? 'monospace' : null)),
                                                Text("INV-2026-9081", style: TextStyle(color: isThermal ? Colors.black : templateColor, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                                Text("Date: ${_formatDate(DateTime.now())}", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),

                                        if (isThermal)
                                          const Text("------------------------------------------", style: TextStyle(color: Colors.grey, fontSize: 10))
                                        else
                                          const Divider(height: 20),

                                        // ITEM LIST HEADER
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(child: Text("ITEM", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w800, fontFamily: isThermal ? 'monospace' : null))),
                                            const SizedBox(width: 12),
                                            Text("QTY", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w800, fontFamily: isThermal ? 'monospace' : null)),
                                            const SizedBox(width: 24),
                                            Text("AMOUNT", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w800, fontFamily: isThermal ? 'monospace' : null)),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        if (isThermal)
                                          const Text("- - - - - - - - - - - - - - - - - - - - -", style: TextStyle(color: Colors.grey, fontSize: 10))
                                        else
                                          const Divider(height: 1, thickness: 0.5),
                                        const SizedBox(height: 8),

                                        // ITEMS LIST BLOCK
                                        Container(
                                          decoration: isGrid ? BoxDecoration(border: Border.all(color: templateColor.withValues(alpha: 0.15), width: 1.0), borderRadius: BorderRadius.circular(8)) : null,
                                          padding: isGrid ? const EdgeInsets.all(8) : EdgeInsets.zero,
                                          child: Column(
                                            children: [
                                              // ITEM 1
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text("Professional Consulting Support", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null), overflow: TextOverflow.ellipsis),
                                                        Text("HSN: 998311  |  Rate: 18%", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w500, fontFamily: isThermal ? 'monospace' : null)),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Text("1 Pcs", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                                  const SizedBox(width: 24),
                                                  Text("₹10,000.00", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              // ITEM 2
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text("GST Compliance Filing Audit", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null), overflow: TextOverflow.ellipsis),
                                                        Text("HSN: 998312  |  Rate: 18%", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w500, fontFamily: isThermal ? 'monospace' : null)),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Text("1 Pcs", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                                  const SizedBox(width: 24),
                                                  Text("₹2,500.00", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 12),
                                        if (isThermal)
                                          const Text("------------------------------------------", style: TextStyle(color: Colors.grey, fontSize: 10))
                                        else
                                          const Divider(height: 1, thickness: 0.5),
                                        const SizedBox(height: 12),

                                        // TOTALS BLOCK
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Subtotal", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500, fontFamily: isThermal ? 'monospace' : null)),
                                            Text("₹12,500.00", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: isThermal ? 'monospace' : null)),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("GST (CGST + SGST @ 9% each)", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500, fontFamily: isThermal ? 'monospace' : null)),
                                            Text("₹2,250.00", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: isThermal ? 'monospace' : null)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        if (isThermal)
                                          const Text("- - - - - - - - - - - - - - - - - - - - -", style: TextStyle(color: Colors.grey, fontSize: 10))
                                        else
                                          const Divider(height: 16),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Total Invoice Value", style: TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: isThermal ? 'monospace' : null)),
                                            Text("₹14,750.00", style: TextStyle(color: isThermal ? Colors.black : templateColor, fontSize: 13, fontWeight: FontWeight.w900, fontFamily: isThermal ? 'monospace' : null)),
                                          ],
                                        ),
                                        const SizedBox(height: 12),

                                        if (isThermal)
                                          const Text("------------------------------------------", style: TextStyle(color: Colors.grey, fontSize: 10))
                                        else
                                          const Divider(height: 20),

                                        // SIGNATURE AND BANK BLOCK
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text("PAYMENT METHOD: UPI/Bank", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold, fontFamily: isThermal ? 'monospace' : null)),
                                                const SizedBox(height: 2),
                                                Text("STATUS: PAID & SETTLED", style: TextStyle(color: const Color(0xFF10B981), fontSize: 9, fontWeight: FontWeight.w900, fontFamily: isThermal ? 'monospace' : null)),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(color: isThermal ? Colors.grey.shade100 : templateColor.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4)),
                                                  child: Text("BTC CERTIFIED", style: TextStyle(color: isThermal ? Colors.black87 : templateColor, fontSize: 7, fontWeight: FontWeight.w900, fontFamily: isThermal ? 'monospace' : null)),
                                                ),
                                                const SizedBox(height: 2),
                                                Text("Authorized Signatory", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w700, fontFamily: isThermal ? 'monospace' : null)),
                                              ],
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
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  widget.onTemplateSelected(_selectedTemplate);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: textMain,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  "Activate Design Template",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
