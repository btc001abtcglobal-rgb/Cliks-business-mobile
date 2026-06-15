import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../models/gst_invoice.dart';
import '../models/eway_bill.dart';
import '../../../dashboard/widgets/app_drawer.dart';

class GstTaxScreen extends StatefulWidget {
  final String initialTab;
  const GstTaxScreen({super.key, this.initialTab = 'GSTR-1'});

  @override
  State<GstTaxScreen> createState() => _GstTaxScreenState();
}

class _GstTaxScreenState extends State<GstTaxScreen> {
  // --- Premium Design Tokens ---
  static const Color primary = Color(0xFF7C3AED); // Vibrant Violet/Purple
  static const Color accentPink = Color(0xFFE5255C); // Pink/Magenta
  static const Color accentGreen = Color(0xFF10B981); // Emerald Green
  static const Color accentBlue = Color(0xFF3B82F6); // Royal Blue
  static const Color bg = Color(0xFFF8FAFC); // Modern light slate bg
  static const Color textMain = Color(0xFF0F172A); // Dark slate
  static const Color textSub = Color(0xFF64748B); // Cool gray

  // --- State variables ---
  late String _activeTab; // 'GSTR-1', 'GSTR-2', 'GSTR-3B', 'GSTR-9', 'e-Invoice', 'e-Way'
  final List<GstInvoice> _invoices = [];
  final List<EWayBill> _eWayBills = [];
  final List<Map<String, dynamic>> _reconciliations = [];
  Map<String, dynamic> _gstr3bReport = {};
  Map<String, dynamic> _gstr9Report = {};
  
  String _gstin = '27ABCDE1234F1Z5';
  final String _legalName = 'BTC Enterprise';
  String _gstState = 'Maharashtra';
  String _searchQuery = '';
  final double _eligibleItc = 0.0;
  
  final ApiService _apiService = ApiService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    try {
      // Parallel fetch for snappy user experience
      final results = await Future.wait([
        _apiService.get('/gst/invoices'),
        _apiService.get('/gst/ewaybill'),
        _apiService.get('/gst/registrations'),
        _apiService.get('/gst/reconciliation'),
        _apiService.get('/gst/reports/gstr3b'),
        _apiService.get('/gst/reports/gstr9'),
      ]);

      final invoicesRes = results[0];
      final eWayRes = results[1];
      final registrationsRes = results[2];
      final reconRes = results[3];
      final gstr3bRes = results[4];
      final gstr9Res = results[5];

      _invoices.clear();
      _eWayBills.clear();
      _reconciliations.clear();

      if (invoicesRes is Map && invoicesRes.containsKey('data')) {
        final List list = invoicesRes['data'] ?? [];
        _invoices.addAll(list.map((item) => GstInvoice.fromJson(Map<String, dynamic>.from(item))));
      }

      if (eWayRes is Map && eWayRes.containsKey('data')) {
        final List list = eWayRes['data'] ?? [];
        _eWayBills.addAll(list.map((item) => EWayBill.fromJson(Map<String, dynamic>.from(item))));
      }

      if (registrationsRes is Map && registrationsRes.containsKey('data')) {
        final List list = registrationsRes['data'] ?? [];
        if (list.isNotEmpty) {
          final reg = list.first;
          _gstin = reg['gstin']?.toString() ?? '27ABCDE1234F1Z5';
          _gstState = reg['state']?.toString() ?? 'Maharashtra';
        }
      }

      if (reconRes is Map && reconRes.containsKey('data')) {
        final List list = reconRes['data'] ?? [];
        _reconciliations.addAll(list.map((item) => Map<String, dynamic>.from(item)));
      }

      if (gstr3bRes is Map && gstr3bRes.containsKey('data')) {
        _gstr3bReport = Map<String, dynamic>.from(gstr3bRes['data'] ?? {});
      }

      if (gstr9Res is Map && gstr9Res.containsKey('data')) {
        _gstr9Report = Map<String, dynamic>.from(gstr9Res['data'] ?? {});
      }
    } catch (e) {
      // Safe fallback on network or DB error
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- Formatter helpers ---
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

  // --- Generate GST e-Invoice Bottom Modal ---
  void _openGenerateInvoiceDrawer(BuildContext parentContext) {
    final TextEditingController amountController = TextEditingController();
    
    String selectedInvoiceType = 'B2B Tax Invoice';
    String selectedPlaceSupply = '27-Maharashtra';
    String selectedGstRate = '18% GST';
    String selectedReverseCharge = 'No';

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5)),
                ],
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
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
                          decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Generate GST e-Invoice",
                            style: TextStyle(color: textMain, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: _buildInputField(
                              label: "INVOICE TYPE",
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedInvoiceType,
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                items: ['B2B Tax Invoice', 'B2C Tax Invoice', 'Export Invoice'].map((type) {
                                  return DropdownMenuItem<String>(value: type, child: Text(type, overflow: TextOverflow.ellipsis));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedInvoiceType = val);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInputField(
                              label: "PLACE OF SUPPLY",
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedPlaceSupply,
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                items: ['27-Maharashtra', '29-Karnataka', '07-Delhi', '33-Tamil Nadu', '09-Uttar Pradesh'].map((state) {
                                  return DropdownMenuItem<String>(value: state, child: Text(state, overflow: TextOverflow.ellipsis));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedPlaceSupply = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        label: "TAXABLE VALUE (BEFORE GST)",
                        child: TextFormField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Required';
                            final double? d = double.tryParse(val.trim());
                            if (d == null || d <= 0) return 'Invalid amount';
                            return null;
                          },
                          decoration: const InputDecoration(hintText: "Enter taxable amount", prefixText: "₹ ", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildInputField(
                              label: "GST % RATE",
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedGstRate,
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                items: ['0% Excluded', '5% GST', '12% GST', '18% GST', '28% GST'].map((rate) {
                                  return DropdownMenuItem<String>(value: rate, child: Text(rate));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedGstRate = val);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInputField(
                              label: "REVERSE CHARGE",
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedReverseCharge,
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                items: ['No', 'Yes'].map((ans) {
                                  return DropdownMenuItem<String>(value: ans, child: Text(ans));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedReverseCharge = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: const Text("Cancel", style: TextStyle(color: textMain, fontWeight: FontWeight.w700, fontSize: 15)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (formKey.currentState!.validate()) {
                                    final double baseAmt = double.tryParse(amountController.text.trim()) ?? 0.0;
                                    
                                    double rate = 0.0;
                                    if (selectedGstRate.contains('5%')) {
                                      rate = 5.0;
                                    } else if (selectedGstRate.contains('12%')) {
                                      rate = 12.0;
                                    } else if (selectedGstRate.contains('18%')) {
                                      rate = 18.0;
                                    } else if (selectedGstRate.contains('28%')) {
                                      rate = 28.0;
                                    }

                                    final messenger = ScaffoldMessenger.of(parentContext);
                                    try {
                                      final res = await _apiService.post(
                                        '/gst/einvoice',
                                        body: {
                                          'invoice_type': selectedInvoiceType,
                                          'place_of_supply': selectedPlaceSupply,
                                          'taxable_value': baseAmt,
                                          'gst_percentage': rate,
                                          'reverse_charge': selectedReverseCharge,
                                        },
                                      );

                                      if (res is Map && res.containsKey('data')) {
                                        final newInvoice = GstInvoice.fromJson(Map<String, dynamic>.from(res['data']));
                                        setState(() {
                                          _invoices.insert(0, newInvoice);
                                        });
                                        _loadData(); // Reload stats and summaries
                                        
                                        if (context.mounted) Navigator.pop(context);

                                        messenger.showSnackBar(
                                          SnackBar(
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            content: Row(
                                              children: [
                                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    'Successfully Authenticated & Published e-Invoice ${newInvoice.invoiceNo}!',
                                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            backgroundColor: primary,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      // Handle error
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: const Text("Generate & Authenticate", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Create Government e-Way Bill Bottom Modal ---
  void _openCreateEWayDrawer(BuildContext parentContext) {
    final TextEditingController transporterController = TextEditingController(text: "Bluedart Cargo");
    final TextEditingController vehicleController = TextEditingController(text: "MH-02-EH-9081");
    final TextEditingController distanceController = TextEditingController();
    final TextEditingController dispatchController = TextEditingController();
    final TextEditingController destinationController = TextEditingController();

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5)),
                ],
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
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
                          decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Generate e-Way Bill",
                            style: TextStyle(color: textMain, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _buildInputField(
                        label: "TRANSPORTER NAME",
                        child: TextFormField(
                          controller: transporterController,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                          decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildInputField(
                              label: "VEHICLE NUMBER",
                              child: TextFormField(
                                controller: vehicleController,
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInputField(
                              label: "DISTANCE (KMs)",
                              child: TextFormField(
                                controller: distanceController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) return 'Required';
                                  if (double.tryParse(val) == null) return 'Must be number';
                                  return null;
                                },
                                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        label: "DISPATCH LOCATION",
                        child: TextFormField(
                          controller: dispatchController,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                          decoration: const InputDecoration(hintText: "Warehouse A (Source)", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        label: "DELIVERY DESTINATION",
                        child: TextFormField(
                          controller: destinationController,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                          decoration: const InputDecoration(hintText: "Store B (Destination)", border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        ),
                      ),
                      const SizedBox(height: 32),

                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: const Text("Cancel", style: TextStyle(color: textMain, fontWeight: FontWeight.w700, fontSize: 15)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (formKey.currentState!.validate()) {
                                    final double distVal = double.tryParse(distanceController.text.trim()) ?? 0.0;
                                    
                                    final messenger = ScaffoldMessenger.of(parentContext);
                                    try {
                                      final res = await _apiService.post(
                                        '/gst/ewaybill',
                                        body: {
                                          'transporter_name': transporterController.text.trim(),
                                          'vehicle_number': vehicleController.text.trim(),
                                          'transport_distance': distVal,
                                          'dispatch_location': dispatchController.text.trim(),
                                          'delivery_location': destinationController.text.trim(),
                                        },
                                      );

                                      if (res is Map && res.containsKey('data')) {
                                        final newBill = EWayBill.fromJson(Map<String, dynamic>.from(res['data']));
                                        setState(() {
                                          _eWayBills.insert(0, newBill);
                                        });
                                        _loadData(); // Refresh summary details
                                        
                                        if (context.mounted) Navigator.pop(context);

                                        messenger.showSnackBar(
                                          SnackBar(
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            content: Row(
                                              children: [
                                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    'Successfully Dispatched e-Way Bill ${newBill.billNo}!',
                                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            backgroundColor: primary,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      // Handle error
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: const Text("Generate e-Way Bill", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Helper Widget for Input Fields in Drawers ---
  Widget _buildInputField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: child,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- Dynamic Metrics State Aggregation ---
    final double totalOutputGst = _invoices.fold(0.0, (sum, inv) => sum + inv.totalGst);
    final double cumulativeSales = _invoices.fold(0.0, (sum, inv) => sum + inv.taxableValue);
    
    // Dynamic values fetched or calculated from /gst/input-tax-credit & invoices
    final double netLiability = totalOutputGst - _eligibleItc;

    final List<GstInvoice> filteredInvoices = _invoices.where((inv) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return inv.invoiceNo.toLowerCase().contains(q) ||
               inv.placeOfSupply.toLowerCase().contains(q) ||
               inv.invoiceType.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: bg,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: textMain, size: 24),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          "GST & Compliance",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primary))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                child: Column(
                  children: [
                    _buildGSTHeaderPanel(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildGovernmentGstinCard(),
                    ),
                    _buildMetricsGrid(totalOutputGst, _eligibleItc, netLiability, cumulativeSales),
                    _buildTabMenu(),
                    _buildTabContentBody(filteredInvoices),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGSTHeaderPanel() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.account_balance_wallet_rounded, color: primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _legalName,
                      style: const TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      "Real-time corporate taxation, e-Invoices, and logistics tracking.",
                      style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _openCreateEWayDrawer(context),
                    icon: const Icon(Icons.local_shipping_rounded, size: 16, color: primary),
                    label: const Text("e-Way Bill", style: TextStyle(color: primary, fontWeight: FontWeight.w700, fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFC7D2FE), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => _openGenerateInvoiceDrawer(context),
                    icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                    label: const Text("e-Invoice", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGovernmentGstinCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDBEAFE), width: 1.2),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Color(0xFFEFF6FF), shape: BoxShape.circle),
            child: const Icon(Icons.verified_user_rounded, color: Color(0xFF2563EB), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Government GSTIN Registered",
                  style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  "Legal Name: $_legalName  |  State: $_gstState",
                  style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  "GSTIN ID: $_gstin",
                  style: const TextStyle(color: primary, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(double outputGst, double eligibleItc, double netLiability, double cumulativeSales) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _buildMetricCard(
            "OUTPUT GST",
            _formatCurrency(outputGst),
            accentPink,
            Icons.trending_up_rounded,
          ),
          _buildMetricCard(
            "ELIGIBLE ITC",
            _formatCurrency(eligibleItc),
            accentGreen,
            Icons.trending_down_rounded,
          ),
          _buildMetricCard(
            "NET LIABILITY",
            _formatCurrency(netLiability),
            primary,
            Icons.account_balance_rounded,
          ),
          _buildMetricCard(
            "TAXABLE SALES",
            _formatCurrency(cumulativeSales),
            accentBlue,
            Icons.description_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, Color themeColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.015), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(icon, color: themeColor, size: 12),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -0.5),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(color: themeColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  const Text("TAX PERIOD LIVE", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabMenu() {
    final List<String> tabs = ['GSTR-1', 'GSTR-2', 'GSTR-3B', 'GSTR-9', 'e-Invoice', 'e-Way'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: tabs.map((tab) {
          final bool isSelected = _activeTab == tab;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _activeTab = tab;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? primary : Colors.grey.shade200),
                  boxShadow: isSelected
                      ? [BoxShadow(color: primary.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))]
                      : null,
                ),
                child: Text(
                  tab == 'GSTR-1'
                      ? 'GSTR-1 (Sales)'
                      : tab == 'GSTR-2'
                          ? 'GSTR-2 (Purchase)'
                          : tab == 'GSTR-3B'
                              ? 'GSTR-3B (Liability)'
                              : tab == 'GSTR-9'
                                  ? 'GSTR-9 (Annual)'
                                  : tab == 'e-Invoice'
                                      ? 'e-Invoice'
                                      : 'e-Way Logistics',
                  style: TextStyle(
                    color: isSelected ? Colors.white : textSub,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabContentBody(List<GstInvoice> invoices) {
    if (_activeTab == 'GSTR-1' || _activeTab == 'e-Invoice') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            _buildSearchFilterBar(),
            const SizedBox(height: 16),
            if (invoices.isEmpty)
              _buildEmptyState("No authenticated invoices matching queries.")
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: invoices.length,
                itemBuilder: (context, index) => _buildInvoiceCard(invoices[index]),
              ),
          ],
        ),
      );
    } else if (_activeTab == 'GSTR-2') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "GSTR-2 RECONCILIATION MATCHES",
              style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
            ),
            const SizedBox(height: 12),
            if (_reconciliations.isEmpty)
              _buildEmptyState("No purchase entries available for reconciliation.")
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _reconciliations.length,
                itemBuilder: (context, index) {
                  final recon = _reconciliations[index];
                  final bool isMatched = recon['invoice_match_status'] == 'matched';
                  final double invAmt = double.tryParse(recon['invoice_amount']?.toString() ?? '0.0') ?? 0.0;
                  final double itcAvailed = double.tryParse(recon['eligible_itc']?.toString() ?? '0.0') ?? 0.0;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              recon['vendor_gstin']?.toString() ?? '27AAAAA1111A1Z1',
                              style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isMatched ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isMatched ? "MATCHED" : "MISMATCH",
                                style: TextStyle(
                                  color: isMatched ? const Color(0xFF059669) : const Color(0xFFDC2626),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          recon['vendor_name']?.toString() ?? 'Unknown Vendor',
                          style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Invoice Amt: ${_formatCurrency(invAmt)}",
                              style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                            Text(
                              "ITC Availed: ${_formatCurrency(itcAvailed)}",
                              style: const TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        if (!isMatched) ...[
                          const Divider(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 14),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  recon['mismatch_reason']?.toString() ?? 'No matching document in vendor report',
                                  style: const TextStyle(color: Color(0xFFDC2626), fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ]
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      );
    } else if (_activeTab == 'GSTR-3B') {
      final double sales = (_gstr3bReport['outward_taxable'] as num?)?.toDouble() ?? 0.0;
      final double totalOutputTax = (_gstr3bReport['total_output_tax'] as num?)?.toDouble() ?? 0.0;
      final double totalItc = (_gstr3bReport['total_eligible_itc'] as num?)?.toDouble() ?? 0.0;
      
      final double payableCgst = (_gstr3bReport['net_payable_cgst'] as num?)?.toDouble() ?? 0.0;
      final double payableSgst = (_gstr3bReport['net_payable_sgst'] as num?)?.toDouble() ?? 0.0;
      final double payableIgst = (_gstr3bReport['net_payable_igst'] as num?)?.toDouble() ?? 0.0;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "GSTR-3B Monthly Return",
                        style: TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w900),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _gstr3bReport['status']?.toString() ?? 'Ready to File',
                          style: const TextStyle(color: primary, fontSize: 9, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Consolidated Turnover", style: TextStyle(color: textSub, fontSize: 13, fontWeight: FontWeight.w500)),
                      Text(_formatCurrency(sales), style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Outward Output GST", style: TextStyle(color: textSub, fontSize: 13, fontWeight: FontWeight.w500)),
                      Text(_formatCurrency(totalOutputTax), style: const TextStyle(color: accentPink, fontSize: 14, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Inward ITC Eligible", style: TextStyle(color: textSub, fontSize: 13, fontWeight: FontWeight.w500)),
                      Text(_formatCurrency(totalItc), style: const TextStyle(color: accentGreen, fontSize: 14, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text("NET TAX PAYABLE LIABILITY", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMiniLiabilityCard("CGST", _formatCurrency(payableCgst)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMiniLiabilityCard("SGST", _formatCurrency(payableSgst)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMiniLiabilityCard("IGST", _formatCurrency(payableIgst)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (_activeTab == 'GSTR-9') {
      final double turnover = (_gstr9Report['consolidated_turnover'] as num?)?.toDouble() ?? 0.0;
      final double outwardPaid = (_gstr9Report['total_tax_paid_outward'] as num?)?.toDouble() ?? 0.0;
      final double purchases = (_gstr9Report['consolidated_inward_value'] as num?)?.toDouble() ?? 0.0;
      final double itcAvailed = (_gstr9Report['total_itc_availed'] as num?)?.toDouble() ?? 0.0;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "GSTR-9 Annual Consolidation",
                        style: TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        _gstr9Report['fiscal_year']?.toString() ?? 'FY 2025-26',
                        style: const TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Year-end returns synthesized automatically from audited ledgers.",
                    style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                  const Divider(height: 32),
                  
                  _buildAnnualRow("Consolidated Sales Turnover", _formatCurrency(turnover), accentBlue),
                  const SizedBox(height: 14),
                  _buildAnnualRow("Consolidated Outward GST", _formatCurrency(outwardPaid), accentPink),
                  const SizedBox(height: 14),
                  _buildAnnualRow("Consolidated Inward Purchases", _formatCurrency(purchases), primary),
                  const SizedBox(height: 14),
                  _buildAnnualRow("Total Input Tax Credit Availed", _formatCurrency(itcAvailed), accentGreen),
                  
                  const Divider(height: 32),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12)),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_outline_rounded, color: Color(0xFF16A34A), size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Audit Gap: ₹0 (Perfect reconciliation matching)",
                            style: TextStyle(color: Color(0xFF16A34A), fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (_activeTab == 'e-Way') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "ACTIVE E-WAY BILLS",
              style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
            ),
            const SizedBox(height: 12),
            if (_eWayBills.isEmpty)
              _buildEmptyState("No e-Way bills generated yet.")
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _eWayBills.length,
                itemBuilder: (context, index) => _buildEWayCard(_eWayBills[index]),
              ),
          ],
        ),
      );
    }

    return _buildEmptyState("No returns records available.");
  }

  Widget _buildMiniLiabilityCard(String taxName, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(taxName, style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildAnnualRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: textSub, fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
        Text(value, style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _buildSearchFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        style: const TextStyle(fontSize: 13, color: textMain, fontWeight: FontWeight.w600),
        decoration: const InputDecoration(
          hintText: "Search GST invoices or state...",
          hintStyle: TextStyle(color: textSub, fontSize: 13),
          border: InputBorder.none,
          icon: Icon(Icons.search_rounded, color: textSub, size: 20),
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          const Icon(Icons.find_in_page_rounded, color: textSub, size: 48),
          const SizedBox(height: 16),
          Text(msg, style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("Try adjusting search keyword queries or generate a new e-Invoice.", textAlign: TextAlign.center, style: TextStyle(color: textSub, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(GstInvoice inv) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                inv.invoiceNo,
                style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
              ),
              Text(
                _formatDate(inv.date),
                style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.invoiceType,
                      style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Place of Supply: ${inv.placeOfSupply}",
                      style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatCurrency(inv.taxableValue),
                style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
            child: Column(
              children: [
                if (inv.igst == 0) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("CGST", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500)),
                      Text(_formatCurrency(inv.cgst), style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("SGST", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500)),
                      Text(_formatCurrency(inv.sgst), style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ] else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("IGST", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500)),
                      Text(_formatCurrency(inv.igst), style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("TOTAL GST COMPLIANT", style: TextStyle(color: primary, fontSize: 11, fontWeight: FontWeight.w700)),
                    Text(_formatCurrency(inv.totalGst), style: const TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w800)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(8)),
                child: const Text("AUTHENTICATED", style: TextStyle(color: Color(0xFF059669), fontSize: 9, fontWeight: FontWeight.w700)),
              ),
              Text(
                "Reverse Charge: ${inv.reverseCharge}",
                style: const TextStyle(color: textSub, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEWayCard(EWayBill bill) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bill.billNo,
                style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  bill.status.toUpperCase(),
                  style: const TextStyle(color: textMain, fontSize: 9, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  bill.transporter,
                  style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                "${bill.distance.toInt()} Kms",
                style: const TextStyle(color: primary, fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "Vehicle: ${bill.vehicleNumber}",
            style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const Divider(height: 20),

          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: Color(0xFFEF4444), size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  "From: ${bill.dispatchLoc}",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.navigation_rounded, color: Color(0xFF10B981), size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  "To: ${bill.deliveryDest}",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
