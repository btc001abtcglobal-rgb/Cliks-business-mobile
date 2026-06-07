import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class SplitPartner {
  final String contactId;
  final String name;
  double allocatedValue; // Can be percentage, shares, or exact rupees depending on protocol
  double calculatedAmount; // Actual amount in INR
  bool isPaid;

  SplitPartner({
    required this.contactId,
    required this.name,
    required this.allocatedValue,
    required this.calculatedAmount,
    this.isPaid = false,
  });
}

class SplitTicket {
  final String id;
  final String narrative;
  final double totalAmount;
  final String primaryPayerId; // 'You' or Contact Name
  final DateTime date;
  final String protocol; // 'Equally', 'Exact', 'Percent', 'Shares'
  final List<SplitPartner> partners;
  bool isResolved;

  SplitTicket({
    required this.id,
    required this.narrative,
    required this.totalAmount,
    required this.primaryPayerId,
    required this.date,
    required this.protocol,
    required this.partners,
    this.isResolved = false,
  });
}

class ReceivablesScreen extends StatefulWidget {
  const ReceivablesScreen({super.key});

  @override
  State<ReceivablesScreen> createState() => _ReceivablesScreenState();
}

class _ReceivablesScreenState extends State<ReceivablesScreen> {
  // --- Cliks Theme Colors ---
  static const Color primary = Color(0xFF1B6B3A); // Deep Green
  static const Color bg = Color(0xFFF9FAFB);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  // --- State Variables ---
  String _selectedTab = 'All Partners'; // 'All Partners', 'History'
  String _searchQuery = '';
  final List<SplitTicket> _tickets = [];

  // Mock Contacts list to select when adding partners
  final List<Map<String, String>> _availableContacts = [
    {"id": "c1", "name": "Hari"},
    {"id": "c2", "name": "Acme Corp"},
    {"id": "c3", "name": "Delhi Dist"},
    {"id": "c4", "name": "Reliance"},
  ];

  @override
  void initState() {
    super.initState();
    // Pre-populate with high-fidelity split tickets matching web dashboard screenshot
    _tickets.addAll([
      SplitTicket(
        id: const Uuid().v4(),
        narrative: "Agency Costs",
        totalAmount: 150000.0,
        primaryPayerId: "You",
        date: DateTime.now().subtract(const Duration(days: 1)),
        protocol: "Equally",
        partners: [
          SplitPartner(contactId: "You", name: "You", allocatedValue: 33.3, calculatedAmount: 50000.0, isPaid: true),
          SplitPartner(contactId: "c1", name: "Hari", allocatedValue: 33.3, calculatedAmount: 50000.0, isPaid: false),
          SplitPartner(contactId: "c3", name: "Delhi Dist", allocatedValue: 33.3, calculatedAmount: 50000.0, isPaid: true),
        ],
      ),
      SplitTicket(
        id: const Uuid().v4(),
        narrative: "Team Dinner Bill",
        totalAmount: 120000.0,
        primaryPayerId: "Reliance",
        date: DateTime.now().subtract(const Duration(days: 4)),
        protocol: "Percent",
        isResolved: true,
        partners: [
          SplitPartner(contactId: "c4", name: "Reliance", allocatedValue: 40.0, calculatedAmount: 48000.0, isPaid: true),
          SplitPartner(contactId: "You", name: "You", allocatedValue: 60.0, calculatedAmount: 72000.0, isPaid: true),
        ],
      ),
    ]);
  }

  // --- Currency Formatting ---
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

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  // --- Initiate Collective Split Drawer ---
  void _openInitiateSplitDrawer(BuildContext parentContext) {
    final TextEditingController narrativeController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    final TextEditingController dateController = TextEditingController();
    
    DateTime selectedDate = DateTime.now();
    dateController.text = _formatDate(selectedDate);

    String primaryPayer = 'You'; // 'You' or contact name
    String activeProtocol = 'Equally'; // 'Equally', 'Exact', 'Percent', 'Shares'
    
    // Tracks partners added in this sheet
    final List<Map<String, dynamic>> selectedPartners = [
      {"contact": {"id": "You", "name": "You"}, "value": 1.0, "amount": 0.0}
    ];

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            double totalAmount = double.tryParse(amountController.text.trim()) ?? 0.0;

            // Recalculates partner portions based on active protocol
            void recalculatePortions() {
              if (totalAmount <= 0) return;
              if (activeProtocol == 'Equally') {
                double portion = totalAmount / selectedPartners.length;
                for (var p in selectedPartners) {
                  p["amount"] = portion;
                  p["value"] = 1.0;
                }
              } else if (activeProtocol == 'Percent') {
                for (var p in selectedPartners) {
                  double pct = p["value"] as double;
                  p["amount"] = (pct / 100.0) * totalAmount;
                }
              } else if (activeProtocol == 'Shares') {
                double totalShares = selectedPartners.fold(0.0, (sum, p) => sum + (p["value"] as double));
                if (totalShares > 0) {
                  for (var p in selectedPartners) {
                    double sh = p["value"] as double;
                    p["amount"] = (sh / totalShares) * totalAmount;
                  }
                }
              } else if (activeProtocol == 'Exact') {
                for (var p in selectedPartners) {
                  p["amount"] = p["value"] as double;
                }
              }
            }

            // Running validation checks
            double currentSum = selectedPartners.fold(0.0, (sum, p) {
              if (activeProtocol == 'Exact') return sum + (p["value"] as double);
              if (activeProtocol == 'Percent') return sum + (p["value"] as double);
              return sum;
            });

            bool isValid = true;
            String warningText = '';
            if (totalAmount > 0) {
              if (activeProtocol == 'Percent' && currentSum != 100.0) {
                isValid = false;
                warningText = 'Total percentage must equal 100% (Current: ${currentSum.toStringAsFixed(1)}%)';
              } else if (activeProtocol == 'Exact' && currentSum != totalAmount) {
                isValid = false;
                warningText = 'Allocated sum must equal total ${amountController.text} (Current: ${_formatCurrency(currentSum)})';
              }
            }

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Initiate Collective Split",
                              style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                                child: const Icon(Icons.close_rounded, size: 18, color: textSub),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Payment Narrative & Amount Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "PAYMENT NARRATIVE",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: TextFormField(
                                      controller: narrativeController,
                                      textCapitalization: TextCapitalization.sentences,
                                      style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                      validator: (val) => val == null || val.trim().isEmpty ? 'Narrative required' : null,
                                      decoration: const InputDecoration(hintText: "Agency Costs, Dinner", border: InputBorder.none),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "AMOUNT (₹)",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    child: TextFormField(
                                      controller: amountController,
                                      keyboardType: TextInputType.number,
                                      style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                      onChanged: (val) {
                                        setModalState(() {
                                          totalAmount = double.tryParse(val.trim()) ?? 0.0;
                                          recalculatePortions();
                                        });
                                      },
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) return 'Required';
                                        final double? d = double.tryParse(val.trim());
                                        if (d == null || d <= 0) return 'Invalid';
                                        return null;
                                      },
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "0.00"),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Primary Payer & Date Picker Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "PRIMARY PAYER",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      initialValue: primaryPayer,
                                      decoration: const InputDecoration(border: InputBorder.none),
                                      style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                                      items: ['You', 'Hari', 'Acme Corp', 'Delhi Dist', 'Reliance'].map((payer) {
                                        return DropdownMenuItem<String>(
                                          value: payer,
                                          child: Text(
                                            payer == 'You' ? 'You (Main Account)' : payer,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => primaryPayer = val);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "DATE",
                                    style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: () async {
                                      final DateTime? picked = await showDatePicker(
                                        context: context,
                                        initialDate: selectedDate,
                                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                        lastDate: DateTime.now().add(const Duration(days: 365)),
                                      );
                                      if (picked != null) {
                                        setModalState(() {
                                          selectedDate = picked;
                                          dateController.text = _formatDate(picked);
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              dateController.text,
                                              style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const Icon(Icons.calendar_month_rounded, color: primary, size: 16),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Protocol segment headers
                        const Text(
                          "SPLIT PROTOCOL",
                          style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildProtocolTab(activeProtocol, 'Equally', Icons.group_rounded, (tab) {
                              setModalState(() {
                                activeProtocol = tab;
                                recalculatePortions();
                              });
                            }),
                            const SizedBox(width: 8),
                            _buildProtocolTab(activeProtocol, 'Exact', Icons.tag_rounded, (tab) {
                              setModalState(() {
                                activeProtocol = tab;
                                for (var p in selectedPartners) {
                                  p["value"] = totalAmount / selectedPartners.length;
                                }
                                recalculatePortions();
                              });
                            }),
                            const SizedBox(width: 8),
                            _buildProtocolTab(activeProtocol, 'Percent', Icons.percent_rounded, (tab) {
                              setModalState(() {
                                activeProtocol = tab;
                                double basePct = 100.0 / selectedPartners.length;
                                for (var p in selectedPartners) {
                                  p["value"] = basePct;
                                }
                                recalculatePortions();
                              });
                            }),
                            const SizedBox(width: 8),
                            _buildProtocolTab(activeProtocol, 'Shares', Icons.pie_chart_rounded, (tab) {
                              setModalState(() {
                                activeProtocol = tab;
                                for (var p in selectedPartners) {
                                  p["value"] = 1.0;
                                }
                                recalculatePortions();
                              });
                            }),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Partners Breakdown Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "PARTNERS ALLOCATION",
                              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                final alreadyAdded = selectedPartners.map((sp) => sp["contact"]["id"] as String).toList();
                                final nextContact = _availableContacts.firstWhere(
                                  (ac) => !alreadyAdded.contains(ac["id"]),
                                  orElse: () => {"id": "none", "name": "none"},
                                );

                                if (nextContact["id"] == "none") {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("All business contacts have already been added to split!")),
                                  );
                                  return;
                                }

                                setModalState(() {
                                  selectedPartners.add({
                                    "contact": nextContact,
                                    "value": activeProtocol == 'Shares' ? 1.0 : activeProtocol == 'Percent' ? 0.0 : 0.0,
                                    "amount": 0.0
                                  });
                                  recalculatePortions();
                                });
                              },
                              icon: const Icon(Icons.person_add_alt_rounded, size: 14, color: primary),
                              label: const Text("Add Partner", style: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        if (warningText.isNotEmpty)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Colors.red, size: 16),
                                const SizedBox(width: 8),
                                Expanded(child: Text(warningText, style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold))),
                              ],
                            ),
                          ),

                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade100),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: selectedPartners.length,
                            itemBuilder: (context, index) {
                              final p = selectedPartners[index];
                              final contact = p["contact"] as Map<String, String>;
                              final String name = contact["name"]!;

                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  border: index < selectedPartners.length - 1 ? Border(bottom: BorderSide(color: Colors.grey.shade100)) : null,
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: primary.withValues(alpha: 0.1),
                                      child: Text(name[0].toUpperCase(), style: const TextStyle(color: primary, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(name == 'You' ? 'You (Payer)' : name, style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                                    ),
                                    if (activeProtocol != 'Equally')
                                      Container(
                                        width: 80,
                                        height: 36,
                                        margin: const EdgeInsets.only(right: 12),
                                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        child: TextFormField(
                                          initialValue: p["value"].toString(),
                                          keyboardType: TextInputType.number,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textMain),
                                          onChanged: (val) {
                                            double? d = double.tryParse(val.trim());
                                            if (d != null) {
                                              setModalState(() {
                                                p["value"] = d;
                                                recalculatePortions();
                                              });
                                            }
                                          },
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            suffixText: activeProtocol == 'Percent' ? '%' : activeProtocol == 'Shares' ? ' sh' : '',
                                            suffixStyle: const TextStyle(fontSize: 10, color: textSub),
                                          ),
                                        ),
                                      ),
                                    Text(
                                      _formatCurrency(p["amount"] as double),
                                      style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                                    ),
                                    if (name != 'You') ...[
                                      const SizedBox(width: 8),
                                      IconButton(
                                        onPressed: () {
                                          setModalState(() {
                                            selectedPartners.removeAt(index);
                                            recalculatePortions();
                                          });
                                        },
                                        icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 16),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 32),

                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Colors.grey.shade200, width: 1.5),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                  child: const Text("Cancel", style: TextStyle(color: textMain, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: !isValid || totalAmount <= 0
                                      ? null
                                      : () {
                                          if (formKey.currentState!.validate()) {
                                            final List<SplitPartner> partnersList = selectedPartners.map((p) {
                                              final contact = p["contact"] as Map<String, String>;
                                              return SplitPartner(
                                                contactId: contact["id"]!,
                                                name: contact["name"]!,
                                                allocatedValue: p["value"] as double,
                                                calculatedAmount: p["amount"] as double,
                                                isPaid: contact["id"] == 'You',
                                              );
                                            }).toList();

                                            final newTicket = SplitTicket(
                                              id: const Uuid().v4(),
                                              narrative: narrativeController.text.trim(),
                                              totalAmount: totalAmount,
                                              primaryPayerId: primaryPayer,
                                              date: selectedDate,
                                              protocol: activeProtocol,
                                              partners: partnersList,
                                            );

                                            setState(() {
                                              _tickets.insert(0, newTicket);
                                            });

                                            Navigator.pop(context);

                                            ScaffoldMessenger.of(parentContext).showSnackBar(
                                              SnackBar(
                                                content: Row(
                                                  children: [
                                                    const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: Text(
                                                        'Committed Split Ticket "${newTicket.narrative}" for ${_formatCurrency(totalAmount)}!',
                                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                backgroundColor: primary,
                                                behavior: SnackBarBehavior.floating,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                              ),
                                            );
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primary,
                                    disabledBackgroundColor: Colors.grey.shade200,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    elevation: 0,
                                  ),
                                  child: const Text("Commit Split", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProtocolTab(String current, String tab, IconData icon, Function(String) onTap) {
    final bool isSelected = current == tab;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(tab),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? primary.withValues(alpha: 0.1) : Colors.white,
            border: Border.all(color: isSelected ? primary : Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: isSelected ? primary : textSub, size: 16),
              const SizedBox(height: 4),
              Text(tab, style: TextStyle(color: isSelected ? primary : textSub, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  // --- Split Details Dialog Sheet ---
  void _openSplitDetailsDialog(BuildContext parentContext, SplitTicket ticket) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final double paidAmount = ticket.partners.where((p) => p.isPaid).fold(0.0, (sum, p) => sum + p.calculatedAmount);
            final double progressPct = paidAmount / ticket.totalAmount;

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ticket.narrative,
                                style: const TextStyle(
                                  color: textMain,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Created on ${_formatDate(ticket.date)}  |  Protocol: ${ticket.protocol}",
                                style: const TextStyle(
                                  color: textSub,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "TOTAL BILL SUM",
                                style: TextStyle(
                                  color: textSub,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatCurrency(ticket.totalAmount),
                                style: const TextStyle(
                                  color: textMain,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                "PRIMARY PAYER",
                                style: TextStyle(
                                  color: textSub,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  ticket.primaryPayerId == 'You' ? 'You' : ticket.primaryPayerId,
                                  style: const TextStyle(
                                    color: primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "SETTLEMENT PROGRESS",
                          style: TextStyle(
                            color: textSub,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          "${(progressPct * 100).toInt()}% cleared",
                          style: const TextStyle(
                            color: primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progressPct,
                        backgroundColor: Colors.grey.shade100,
                        color: primary,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      "PARTNERS SETTLEMENT STATUS",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: ticket.partners.length,
                      itemBuilder: (context, index) {
                        final p = ticket.partners[index];
                        final bool canMarkPaid = !p.isPaid && ticket.primaryPayerId == 'You';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade100),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: primary.withValues(alpha: 0.1),
                                child: Text(
                                  p.name[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name == 'You' ? 'You (Payer)' : p.name,
                                      style: const TextStyle(
                                        color: textMain,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      ticket.protocol == 'Percent'
                                          ? '${p.allocatedValue}% portion'
                                          : ticket.protocol == 'Shares'
                                              ? '${p.allocatedValue} shares portion'
                                              : 'Divided equally',
                                      style: const TextStyle(color: textSub, fontSize: 9.5),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _formatCurrency(p.calculatedAmount),
                                style: const TextStyle(
                                  color: textMain,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (p.isPaid)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    "PAID",
                                    style: TextStyle(
                                      color: Color(0xFF10B981),
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                )
                              else if (canMarkPaid)
                                SizedBox(
                                  height: 28,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        p.isPaid = true;
                                        bool allPaid = ticket.partners.every((pr) => pr.isPaid);
                                        if (allPaid) {
                                          ticket.isResolved = true;
                                        }
                                      });
                                      setModalState(() {});
                                      _showConfettiResolution(parentContext, p.name, p.calculatedAmount);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primary,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                    ),
                                    child: const Text(
                                      "Collect",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    "UNPAID",
                                    style: TextStyle(
                                      color: Color(0xFFEF4444),
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 28),

                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    title: const Text(
                                      "Delete Split Ticket?",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: textMain),
                                    ),
                                    content: Text("Are you sure you want to delete the \"${ticket.narrative}\" split ticket?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("Cancel"),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            _tickets.removeWhere((t) => t.id == ticket.id);
                                          });
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                        },
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                        child: const Text("Delete"),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 16),
                            label: const Text(
                              "Discard Ticket",
                              style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                "Close Details",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showConfettiResolution(BuildContext parentContext, String name, double amount) {
    showDialog(
      context: parentContext,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Color(0xFFECFDF5), shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 48),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Portion Collected!",
                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(
                  "Successfully marked \"$name's\" portion of ${_formatCurrency(amount)} as paid and settled in the split registry.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: textSub, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text("Awesome", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<SplitTicket> activeTickets = _tickets.where((t) {
      if (_selectedTab == 'All Partners') return !t.isResolved;
      return t.isResolved;
    }).toList();

    final List<SplitTicket> filteredTickets = activeTickets.where((t) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return t.narrative.toLowerCase().contains(q) || t.primaryPayerId.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    double cumulativeReceivable = 0.0;
    int associatesOwedCount = 0;
    for (var t in _tickets) {
      if (!t.isResolved && t.primaryPayerId == 'You') {
        for (var p in t.partners) {
          if (!p.isPaid && p.name != 'You') {
            cumulativeReceivable += p.calculatedAmount;
            associatesOwedCount++;
          }
        }
      }
    }

    double outboundLiabilities = 0.0;
    for (var t in _tickets) {
      if (!t.isResolved && t.primaryPayerId != 'You') {
        for (var p in t.partners) {
          if (!p.isPaid && p.name == 'You') {
            outboundLiabilities += p.calculatedAmount;
          }
        }
      }
    }

    final int totalSplitsCount = _tickets.length;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: textMain, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Receivables Hub",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderBanner(),
            _buildStatsGrid(cumulativeReceivable, associatesOwedCount, outboundLiabilities, totalSplitsCount),
            _buildTabsAndSearch(),
            _buildTicketsList(filteredTickets),
            const SizedBox(height: 120),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openInitiateSplitDrawer(context),
        backgroundColor: primary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
        label: const Text(
          "Split Bill",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.splitscreen_rounded, color: primary, size: 28),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Receivables Center",
                      style: TextStyle(
                        color: textMain,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Divide collaborative payments, shared invoice expenses, and group billing with associates instantly.",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 12,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => _openInitiateSplitDrawer(context),
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
              label: const Text(
                "New Split Ticket",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(
    double receivable,
    int associatesCount,
    double liabilities,
    int splitsCount,
  ) {
    final double netSettlement = receivable - liabilities;
    final bool isPositive = netSettlement >= 0;

    final Color startColor = isPositive ? const Color(0xFF0F766E) : const Color(0xFF991B1B);
    final Color endColor = isPositive ? const Color(0xFF115E59) : const Color(0xFF7F1D1D);
    final Color highlightColor = isPositive ? const Color(0xFF2DD4BF) : const Color(0xFFF87171);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: (isPositive ? const Color(0xFF0F766E) : const Color(0xFF991B1B)).withValues(alpha: 0.15),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [startColor, endColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "NET SETTLEMENT POSITION",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                          color: highlightColor,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isPositive ? "Net Collect" : "Net Pay",
                          style: TextStyle(
                            color: highlightColor,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              Text(
                (isPositive ? "+" : "-") + _formatCurrency(netSettlement.abs()),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(color: Colors.white24, height: 1),
              const SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_downward_rounded,
                                color: Color(0xFF2DD4BF),
                                size: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "YOU COLLECT",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 8.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatCurrency(receivable),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "From $associatesCount partners",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    height: 48,
                    color: Colors.white24,
                  ),
                  const SizedBox(width: 16),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_upward_rounded,
                                color: Color(0xFFFB7185),
                                size: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "YOU OWE",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 8.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatCurrency(liabilities),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          liabilities > 0 ? "Pending liabilities" : "Zero liabilities",
                          style: TextStyle(
                            color: liabilities > 0 ? const Color(0xFFFB7185) : Colors.white.withValues(alpha: 0.4),
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabsAndSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: ['All Partners', 'History'].map((tab) {
                final bool isSelected = _selectedTab == tab;
                return Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedTab = tab;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : [],
                      ),
                      child: Text(
                        tab,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? textMain : textSub,
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade100),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      hintText: "Lookup partner narrative or bills...",
                      hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 13),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const Icon(Icons.search_rounded, color: textSub, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketsList(List<SplitTicket> tickets) {
    if (tickets.isEmpty) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.splitscreen_rounded, color: primary, size: 28),
            ),
            const SizedBox(height: 16),
            const Text(
              "No Active Partners Found",
              textAlign: TextAlign.center,
              style: TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const Text(
              "When splitting combined billing across external agencies or partners, their receivable analytics will populate dynamically.",
              textAlign: TextAlign.center,
              style: TextStyle(color: textSub, fontSize: 11, height: 1.4, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        final t = tickets[index];
        final double paid = t.partners.where((p) => p.isPaid).fold(0.0, (sum, p) => sum + p.calculatedAmount);
        final double progress = paid / t.totalAmount;
        final bool isOwedToYou = t.primaryPayerId == 'You';

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.015),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _openSplitDetailsDialog(context, t),
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isOwedToYou ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isOwedToYou ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                          color: isOwedToYou ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.narrative,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: textMain,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Text(
                                "Payer: ${t.primaryPayerId == 'You' ? 'You' : t.primaryPayerId}",
                                style: const TextStyle(
                                  color: textSub,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatCurrency(t.totalAmount),
                            style: const TextStyle(
                              color: textMain,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isOwedToYou ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isOwedToYou ? "YOU COLLECT" : "YOU OWE",
                              style: TextStyle(
                                  color: isOwedToYou ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 12, color: textSub),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _formatDate(t.date),
                                  style: const TextStyle(
                                    color: textMain,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 14,
                          color: Colors.grey.shade300,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.splitscreen_rounded, size: 13, color: textSub),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  "${t.protocol} (${t.partners.length} parts)",
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: textMain,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        t.isResolved ? "Fully Resolved" : "Resolution Status",
                        style: TextStyle(
                          color: t.isResolved ? const Color(0xFF10B981) : Colors.grey.shade400,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${(progress * 100).toInt()}% cleared",
                        style: const TextStyle(color: primary, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.grey.shade100,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
