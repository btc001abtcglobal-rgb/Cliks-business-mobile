import 'package:flutter/material.dart';
import 'package:btc_business/core/services/api_service.dart';

const Color primaryGreen = Color(0xFF1B6B3A);

const Color bg = Color(0xFFF8FAFC);
const Color textMain = Color(0xFF0F172A);
const Color textSub = Color(0xFF64748B);
const Color border = Color(0xFFE2E8F0);

// ================= FIN-PRO SCREEN =================
class FinProScreen extends StatelessWidget {
  const FinProScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text("Fin-Pro Capital Hub", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Capital Overview Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primaryGreen, Color(0xFF0D5237)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ACTIVE WORKING CAPITAL LIMIT", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  const SizedBox(height: 8),
                  const Text("₹18,50,000", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      _LimitCol(label: "Utilized", value: "₹4,20,000"),
                      _LimitCol(label: "Available", value: "₹14,30,000"),
                      _LimitCol(label: "Interest Rate", value: "8.5% p.a."),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text("FINANCING PRODUCTS", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 12),

            _ProductTile(
              title: "Klikremit Invoice Finance",
              desc: "Unlock cash tied up in outstanding customer invoices instantly. Settle up to 90% of value in 45 seconds.",
              icon: Icons.receipt_long_rounded,
              color: Colors.indigo,
            ),
            const SizedBox(height: 12),
            _ProductTile(
              title: "Supply Chain Overdraft",
              desc: "Unsecured revolving lines of credit to pay suppliers directly. Pay interest only on what you withdraw.",
              icon: Icons.account_balance_rounded,
              color: Colors.purple,
            ),
            const SizedBox(height: 12),
            _ProductTile(
              title: "Purchase Order Funding",
              desc: "Pre-shipment financing options to fulfill bulk customer orders without utilizing existing reserves.",
              icon: Icons.shopping_bag_rounded,
              color: Colors.amber.shade900,
            ),
          ],
        ),
      ),
    );
  }
}

class _LimitCol extends StatelessWidget {
  final String label;
  final String value;
  const _LimitCol({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _ProductTile extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;

  const _ProductTile({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(desc, style: const TextStyle(color: textSub, fontSize: 11, height: 1.4, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= SETTINGS SCREEN =================
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text("Settings", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text("ACCOUNT PREFERENCES", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          _SettingTile(icon: Icons.business_rounded, title: "Company Profile", subtitle: "Manage entity addresses, GSTIN registries & details"),
          _SettingTile(icon: Icons.lock_outline_rounded, title: "Security & Passcode", subtitle: "Reconfigure biometric log-in credentials & keys"),
          _SettingTile(icon: Icons.notifications_none_rounded, title: "Notification Toggles", subtitle: "SMS updates & transactional push configurations"),
          
          const SizedBox(height: 24),
          const Text("ACCOUNTING PREFERENCES", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          _SettingTile(icon: Icons.monetization_on_outlined, title: "Currencies & Formats", subtitle: "Indian Rupee (INR - ₹) - Standard Lac/Crore formatting"),
          _SettingTile(icon: Icons.percent_rounded, title: "Tax Slab Configuration", subtitle: "Set up default CGST, SGST, IGST and TDS slab matrices"),
          _SettingTile(icon: Icons.cloud_done_outlined, title: "Auto-Reconciliation Sync", subtitle: "Set dynamic thresholds and auto bank matching intervals"),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: ListTile(
        leading: Icon(icon, color: primaryGreen, size: 20),
        title: Text(title, style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900)),
        subtitle: Text(subtitle, style: const TextStyle(color: textSub, fontSize: 10.5, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.keyboard_arrow_right_rounded, color: textSub, size: 18),
      ),
    );
  }
}

// ================= HELPDESK SCREEN =================
class HelpdeskScreen extends StatelessWidget {
  const HelpdeskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text("Support Helpdesk", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.headset_mic_rounded, color: primaryGreen, size: 48),
                  const SizedBox(height: 16),
                  const Text("Need Corporate Assistance?", style: TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text("Our specialized support desk agents are available 24/7 to resolve technical discrepancies and financial flows processing validations.", textAlign: TextAlign.center, style: TextStyle(color: textSub, fontSize: 12, height: 1.45, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final ticketController = TextEditingController();
                        showDialog(
                          context: context,
                          builder: (dialogCtx) => AlertDialog(
                            title: const Text("Create Support Ticket", style: TextStyle(fontWeight: FontWeight.w900)),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Describe your support request below:", style: TextStyle(color: textSub, fontSize: 12)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: ticketController,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText: "Enter details...",
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogCtx),
                                child: const Text("Cancel"),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  final desc = ticketController.text.trim();
                                  if (desc.isEmpty) return;
                                  Navigator.pop(dialogCtx);
                                  
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (loadCtx) => const Center(child: CircularProgressIndicator(color: primaryGreen)),
                                  );

                                  try {
                                    final response = await ApiService().post('/support/tickets', body: {
                                      'title': 'Mobile Support Ticket',
                                      'description': desc,
                                      'category': 'Technical',
                                      'priority': 'Medium',
                                    });
                                    if (context.mounted) Navigator.pop(context); // pop loader
                                    
                                    if (context.mounted && response != null && response['success'] == true) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text("Support ticket submitted successfully!"),
                                          backgroundColor: primaryGreen,
                                        ),
                                      );
                                    } else {
                                      throw Exception("Server rejected submission");
                                    }
                                  } catch (e) {
                                    if (context.mounted) Navigator.pop(context); // pop loader
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text("Failed to submit support request: $e"),
                                          backgroundColor: Colors.redAccent,
                                        ),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: primaryGreen),
                                child: const Text("Submit Ticket", style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 16),
                      label: const Text("Initiate Chat Session", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text("FREQUENT TOPICS", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: const [
                  _HelpAccordion(title: "How do I download and reconcile GSTR-2A reports?"),
                  _HelpAccordion(title: "Configuring multi-currency billing templates"),
                  _HelpAccordion(title: "Resolving payroll foreign key database constraints exceptions"),
                  _HelpAccordion(title: "Mapping expense accounts to specialized sub-ledgers"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpAccordion extends StatelessWidget {
  final String title;
  const _HelpAccordion({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(color: textMain, fontSize: 11.5, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.add_rounded, color: primaryGreen, size: 18),
      ),
    );
  }
}

// ================= BARCODE GENERATOR SCREEN =================
class BarcodeScreen extends StatefulWidget {
  const BarcodeScreen({super.key});

  @override
  State<BarcodeScreen> createState() => _BarcodeScreenState();
}

class _BarcodeScreenState extends State<BarcodeScreen> {
  final TextEditingController _skuCtrl = TextEditingController(text: "SKU-MONITOR-091");
  bool _generated = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text("Barcode Generator", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("INPUT SKU / PRODUCT CODE", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _skuCtrl,
                    style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      fillColor: bg,
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _generated = _skuCtrl.text.trim().isNotEmpty;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text("Generate Barcode Code", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_generated)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    Text(_skuCtrl.text.trim().toUpperCase(), style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                    const SizedBox(height: 24),
                    // High-fidelity Mock Barcode Widget
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: textMain, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(35, (index) {
                          // Dynamic bar patterns
                          double width = (index % 3 == 0) ? 4.0 : (index % 5 == 0) ? 6.0 : 1.5;
                          if (index % 7 == 0) width = 8.0;
                          return Container(
                            height: 60,
                            width: width,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            color: textMain,
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text("Ready to print or catalog label tag sheet", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ================= MARKETING CENTER SCREEN =================
class MarketingScreen extends StatelessWidget {
  const MarketingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text("Marketing Center", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEC4899), Color(0xFFDB2777)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("MARKETING REACH SUMMARY", style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                SizedBox(height: 8),
                Text("Loyalty base: 1,420 Active Customers", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text("Total campaign clicks this month: 24,800", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text("MARKETING TOOLS", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          _MarketingToolTile(
            icon: Icons.card_giftcard_rounded,
            title: "Loyalty Programs & Points",
            desc: "Configure points multiplier, rules, and rewards programs",
            color: Colors.pink,
          ),
          const SizedBox(height: 12),
          _MarketingToolTile(
            icon: Icons.sms_rounded,
            title: "SMS Campaigns",
            desc: "Broadcast custom discount alerts and invoices templates",
            color: Colors.indigo,
          ),
          const SizedBox(height: 12),
          _MarketingToolTile(
            icon: Icons.campaign_rounded,
            title: "Promotions & Coupons",
            desc: "Generate custom alphanumeric coupons codes",
            color: Colors.amber.shade900,
          ),
        ],
      ),
    );
  }
}

class _MarketingToolTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;

  const _MarketingToolTile({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title, style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900)),
        subtitle: Text(desc, style: const TextStyle(color: textSub, fontSize: 10.5, fontWeight: FontWeight.w500)),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
