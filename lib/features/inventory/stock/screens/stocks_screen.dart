import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../../../../features/dashboard/widgets/app_drawer.dart';

class StockItem {
  final String productCode;
  final String name;
  final String sku;
  String warehouse;
  int currentStock;
  int availableStock;
  int damagedQty;
  final double avgCost;
  String alertStatus; // 'IN STOCK', 'LOW STOCK', 'OUT OF STOCK'

  StockItem({
    required this.productCode,
    required this.name,
    required this.sku,
    required this.warehouse,
    required this.currentStock,
    required this.availableStock,
    required this.damagedQty,
    required this.avgCost,
    required this.alertStatus,
  });

  factory StockItem.fromJson(Map<String, dynamic> json) {
    final int qty = (json['quantity'] as num?)?.toInt() ?? 0;
    final int lowThreshold = (json['low_stock_threshold'] as num?)?.toInt() ?? 5;
    
    String alertStatus = 'IN STOCK';
    if (qty == 0) {
      alertStatus = 'OUT OF STOCK';
    } else if (qty <= lowThreshold) {
      alertStatus = 'LOW STOCK';
    }

    return StockItem(
      productCode: (json['id']?.toString() ?? json['code']) as String? ?? '',
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      warehouse: json['warehouse_id'] as String? ?? 'Main Godown',
      currentStock: qty,
      availableStock: qty,
      damagedQty: 0,
      avgCost: (json['purchase_price'] as num?)?.toDouble() ?? 0.0,
      alertStatus: alertStatus,
    );
  }
}

class StocksScreen extends StatefulWidget {
  const StocksScreen({super.key});

  @override
  State<StocksScreen> createState() => _StocksScreenState();
}

class _StocksScreenState extends State<StocksScreen> {
  // --- Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color primaryPurple = Color(0xFF7C3AED); // Purple CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color greenToggle = Color(0xFF10B981);

  // --- State Variables ---
  final List<StockItem> _stocks = [];
  final List<String> _warehousesList = ['All', 'Main Godown', 'Secondary Godown'];
  String _searchQuery = '';
  String _activeTab = 'Stock Registry & Valuation'; // 'Stock Registry & Valuation', 'Inward & Outward Logs', 'Warehouse Transfers', 'Batches & Expiries'
  String _statusFilter = 'All';
  String _warehouseFilter = 'All';
  bool _isTableView = false; // Toggle between card view and high-fidelity database table layout!
  final int _inTransitTransfers = 0;

  @override
  void initState() {
    super.initState();
    _loadStocks();
  }

  Future<void> _loadStocks() async {
    try {
      final res = await ApiService().get('/products');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _stocks.clear();
          _stocks.addAll(list.map((e) => StockItem.fromJson(e as Map<String, dynamic>)));
        });
      }

      final wRes = await ApiService().get('/warehouses');
      if (wRes is Map && wRes.containsKey('data')) {
        final List wList = wRes['data'] ?? [];
        final List<String> loadedWarehouses = wList
            .map((e) => e['name'] as String? ?? '')
            .where((name) => name.isNotEmpty)
            .toList();
        if (loadedWarehouses.isNotEmpty) {
          setState(() {
            _warehousesList.clear();
            _warehousesList.add('All');
            _warehousesList.addAll(loadedWarehouses);
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading stocks: $e");
    }
  }

  // --- Formatting Helpers ---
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

  // --- Modal Wizard Dialog Sheet (Adjust Stock Counts) ---
  void _openAdjustStockWizard(BuildContext parentContext) {
    if (_stocks.isEmpty) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(
          content: Text('No stock items available to adjust. Please add products first.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final formKey = GlobalKey<FormState>();
    StockItem selectedItem = _stocks[0];
    String adjustmentType = "Add Stock (+)"; // "Add Stock (+)", "Reduce Stock (-)"
    final qtyController = TextEditingController(text: "10");
    final reasonController = TextEditingController(text: "Physical stock reconciliation audit");

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.70,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    // Header Area
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Adjust Stock Counts",
                                style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Update physical ledger parameters dynamically",
                                style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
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

                    // Scrollable Forms Contents area
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Select Product Dropdown
                              _buildDropdownField(
                                label: "SELECT PRODUCT *",
                                value: selectedItem.sku,
                                items: _stocks.map((s) => s.sku).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      selectedItem = _stocks.firstWhere((s) => s.sku == val);
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 16),

                              // Adjustment Type segmented row
                              const Text(
                                "ADJUSTMENT TYPE *",
                                style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setModalState(() => adjustmentType = "Add Stock (+)"),
                                      borderRadius: BorderRadius.circular(12),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        decoration: BoxDecoration(
                                          color: adjustmentType == "Add Stock (+)" ? greenToggle : Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: adjustmentType == "Add Stock (+)" ? greenToggle : const Color(0xFFE2E8F0),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          "Add Stock (+)",
                                          style: TextStyle(
                                            color: adjustmentType == "Add Stock (+)" ? Colors.white : textMain,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setModalState(() => adjustmentType = "Reduce Stock (-)"),
                                      borderRadius: BorderRadius.circular(12),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        decoration: BoxDecoration(
                                          color: adjustmentType == "Reduce Stock (-)" ? const Color(0xFFF3F4F6) : Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: adjustmentType == "Reduce Stock (-)" ? const Color(0xFFD1D5DB) : const Color(0xFFE2E8F0),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          "Reduce Stock (-)",
                                          style: TextStyle(
                                            color: textMain,
                                            fontSize: 12,
                                            fontWeight: adjustmentType == "Reduce Stock (-)" ? FontWeight.w900 : FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              _buildFormField("ADJUSTMENT QTY *", qtyController, "Enter Quantity"),
                              const SizedBox(height: 16),
                              _buildFormField("REASON / COMMENT *", reasonController, "e.g. Stock audit"),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),

                    // Submission bottom CTA
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final int adjQty = int.tryParse(qtyController.text.trim()) ?? 0;
                              
                              ApiService().get('/products/${selectedItem.productCode}').then((res) {
                                if (res is Map && res.containsKey('data')) {
                                  final Map<String, dynamic> productData = Map<String, dynamic>.from(res['data']);
                                  
                                  final int currentQty = (productData['quantity'] as num?)?.toInt() ?? 0;
                                  final int newQty = adjustmentType == "Add Stock (+)" 
                                      ? currentQty + adjQty 
                                      : (currentQty >= adjQty ? currentQty - adjQty : 0);

                                  productData['quantity'] = newQty;

                                  ApiService().put('/products/${selectedItem.productCode}', body: productData).then((_) {
                                    _loadStocks();
                                    if (!context.mounted) return;
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(parentContext).showSnackBar(
                                      SnackBar(
                                        content: Text('Successfully audit-adjusted ${selectedItem.name} to $newQty units!'),
                                        backgroundColor: primaryPurple,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  });
                                }
                              }).catchError((e) {
                                debugPrint("Error adjusting stock: $e");
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to adjust stock: $e'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Finalize Stock Audit Change",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                          ),
                        ),
                      ),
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

  // --- Modal Wizard Dialog Sheet (Warehouse Stock Transfer) ---
  void _openWarehouseTransferWizard(BuildContext parentContext) {
    if (_stocks.isEmpty) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(
          content: Text('No stock items available to transfer. Please add products first.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final formKey = GlobalKey<FormState>();
    StockItem selectedItem = _stocks[0];
    
    final availableWarehouses = _warehousesList.where((w) => w != 'All').toList();
    if (availableWarehouses.isEmpty) {
      availableWarehouses.add('Main Godown');
      availableWarehouses.add('Secondary Godown');
    }
    String fromWarehouse = availableWarehouses[0];
    String toWarehouse = availableWarehouses.length > 1 ? availableWarehouses[1] : availableWarehouses[0];
    
    final qtyController = TextEditingController(text: "15");
    final refController = TextEditingController(text: "MIG-TRF-12");

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.75,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    // Header Area
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Warehouse Stock Transfer",
                                style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Transfer stock across branch logistics hubs",
                                style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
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

                    // Scrollable Forms Contents area
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Select Product Dropdown
                              _buildDropdownField(
                                label: "SELECT PRODUCT *",
                                value: selectedItem.sku,
                                items: _stocks.map((s) => s.sku).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      selectedItem = _stocks.firstWhere((s) => s.sku == val);
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 16),

                              // From / To Warehouse Dropdowns Row
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDropdownField(
                                      label: "FROM WAREHOUSE *",
                                      value: fromWarehouse,
                                      items: availableWarehouses,
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(() => fromWarehouse = val);
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildDropdownField(
                                      label: "TO WAREHOUSE *",
                                      value: toWarehouse,
                                      items: availableWarehouses,
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(() => toWarehouse = val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              _buildFormField("QUANTITY TO MOVE *", qtyController, "15"),
                              const SizedBox(height: 16),
                              _buildFormField("TRANSFER REF / ID *", refController, "e.g. MIG-TRF-12"),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),

                    // Submission bottom CTA
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final int moveQty = int.tryParse(qtyController.text.trim()) ?? 0;


                              ApiService().get('/products/${selectedItem.productCode}').then((res) {
                                  if (res is Map && res.containsKey('data')) {
                                    final Map<String, dynamic> productData = Map<String, dynamic>.from(res['data']);
                                    
                                    final int currentQty = (productData['quantity'] as num?)?.toInt() ?? 0;
                                    final int newQty = currentQty >= moveQty ? currentQty - moveQty : 0;

                                    productData['quantity'] = newQty;
                                    productData['warehouse_id'] = toWarehouse;

                                    ApiService().put('/products/${selectedItem.productCode}', body: productData).then((_) {
                                      _loadStocks();
                                      if (!context.mounted) return;
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(parentContext).showSnackBar(
                                        SnackBar(
                                          content: Text('Successfully initiated dispatch of $moveQty units to $toWarehouse!'),
                                          backgroundColor: const Color(0xFF2563EB),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    });
                                  }
                                }).catchError((e) {
                                  debugPrint("Error transferring stock: $e");
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(parentContext).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to transfer stock: $e'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Initiate Transfer Release",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                          ),
                        ),
                      ),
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

  Widget _buildFormField(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: textSub,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TextFormField(
            controller: ctrl,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textMain),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: textSub,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<String>(
              initialValue: value,
              isExpanded: true,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 18),
              items: items.map((t) {
                return DropdownMenuItem(value: t, child: Text(t));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }



  void _showStockActionSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Audit & Logistics Dispatch",
                style: TextStyle(
                  color: textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _openAdjustStockWizard(parentContext);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: primaryPink.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryPink.withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(color: primaryPink, shape: BoxShape.circle),
                              child: const Icon(Icons.tune_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Adjust Stock",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Audit Counts",
                              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _openWarehouseTransferWizard(parentContext);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2563EB).withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(color: Color(0xFF2563EB), shape: BoxShape.circle),
                              child: const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Transfer Stock",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Move Logistics",
                              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic math computations matching seed data
    final double totalValuationSum = _stocks.fold(0.0, (sum, s) => sum + (s.currentStock * s.avgCost));
    final int lowStockSkuCount = _stocks.where((s) => s.alertStatus == 'LOW STOCK' || s.alertStatus == 'OUT OF STOCK').length;
    final int totalWarehousesCount = _stocks.map((s) => s.warehouse).toSet().length;

    // Dynamic Filter mapping
    final filteredStocks = _stocks.where((s) {
      final matchesQuery = _searchQuery.isEmpty ||
          s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.sku.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.warehouse.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All' || s.alertStatus == _statusFilter.toUpperCase();

      final matchesWarehouse = _warehouseFilter == 'All' || s.warehouse.toLowerCase() == _warehouseFilter.toLowerCase();

      return matchesQuery && matchesStatus && matchesWarehouse;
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
          "Stock Ledger",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showStockActionSheet(context),
        backgroundColor: primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.tune_rounded, color: Colors.white, size: 28),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildMetricsGrid(totalValuationSum, lowStockSkuCount, totalWarehousesCount, _inTransitTransfers),
            _buildSearchFilterSection(),
            if (_isTableView)
              _buildHighFidelityTableView(filteredStocks)
            else
              _buildStocksList(filteredStocks),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(double totalValuation, int lowStockCount, int warehouses, int transfers) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio: 1.45,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _buildMetricCard(
            "TOTAL VALUATION",
            _formatCurrency(totalValuation),
            const Color(0xFFEF4444),
            Icons.monetization_on_outlined,
          ),
          _buildMetricCard(
            "LOW STOCK ALERTS",
            "$lowStockCount Items",
            const Color(0xFFF59E0B),
            Icons.warning_amber_rounded,
          ),
          _buildMetricCard(
            "WAREHOUSES REGISTERED",
            "$warehouses Hubs",
            const Color(0xFF2563EB),
            Icons.warehouse_rounded,
          ),
          _buildMetricCard(
            "IN-TRANSIT STOCK",
            "$transfers Transfers",
            const Color(0xFF7C3AED),
            Icons.local_shipping_outlined,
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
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
                  style: const TextStyle(
                    color: textSub,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: themeColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: themeColor, size: 13),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: themeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    "LIVE TELEMETRY",
                    style: TextStyle(
                      color: textSub,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilterSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Horizontal scrolling tabs selector to ensure zero horizontal compression or overflows!
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildCapsuleTab('Stock Registry & Valuation', Icons.analytics_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Inward & Outward Logs', Icons.article_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Warehouse Transfers', Icons.swap_horiz_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Batches & Expiries', Icons.calendar_month_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search input row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                  ),
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: const TextStyle(fontSize: 12, color: textMain, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      hintText: "Search products or locations...",
                      hintStyle: TextStyle(color: textSub, fontSize: 11),
                      border: InputBorder.none,
                      icon: Icon(Icons.search_rounded, color: textSub, size: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Layout View Toggle Button!
              IconButton(
                onPressed: () {
                  setState(() {
                    _isTableView = !_isTableView;
                  });
                },
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                  ),
                  child: Icon(
                    _isTableView ? Icons.grid_view_rounded : Icons.table_chart_rounded,
                    size: 16,
                    color: primaryPink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Dynamic Filters Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _statusFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'In Stock', 'Low Stock', 'Out of Stock'].map((status) {
                        return DropdownMenuItem<String>(value: status, child: Text(status));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _statusFilter = val);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _warehousesList.contains(_warehouseFilter) ? _warehouseFilter : 'All',
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: _warehousesList.map((cat) {
                        return DropdownMenuItem<String>(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _warehouseFilter = val);
                      },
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

  Widget _buildCapsuleTab(String tabName, IconData icon) {
    final isSelected = _activeTab == tabName;
    return InkWell(
      onTap: () => setState(() => _activeTab = tabName),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryPink : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? primaryPink : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryPink.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : primaryPink,
            ),
            const SizedBox(width: 8),
            Text(
              tabName,
              style: TextStyle(
                color: isSelected ? Colors.white : textMain,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStocksList(List<StockItem> list) {
    if (_activeTab != 'Stock Registry & Valuation') {
      return _buildPlaceholderHistoryOrLogs();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "STOCK REGISTRY LEDGER",
            style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
              ),
              child: const Column(
                children: [
                  Icon(Icons.inventory_2_outlined, color: primaryPink, size: 28),
                  SizedBox(height: 12),
                  Text("No stock ledger items", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Stock counts will update as products are registered.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...list.map((s) => _buildStockCard(s)),
        ],
      ),
    );
  }

  Widget _buildStockCard(StockItem s) {
    final bool isLowStock = s.alertStatus == 'LOW STOCK';
    final bool isOutOfStock = s.alertStatus == 'OUT OF STOCK';

    final Color statusColor = isOutOfStock
        ? const Color(0xFFEF4444)
        : isLowStock
            ? const Color(0xFFF59E0B)
            : const Color(0xFF10B981);

    final Color statusBgColor = isOutOfStock
        ? const Color(0xFFFEE2E2)
        : isLowStock
            ? const Color(0xFFFEF3C7)
            : const Color(0xFFD1FAE5);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              color: statusColor,
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Status Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.name,
                              style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "SKU: ${s.sku} • Code: ${s.productCode}",
                              style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusBgColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s.alertStatus,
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

                  // Grid demographics
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("LOGISTICS HUB LOCATION", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(s.warehouse, style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("VALUATION (COST BASIS)", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(s.currentStock * s.avgCost),
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w900),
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
                            const Text("CURRENT / AVAILABLE STOCK", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${s.currentStock} Units / ${s.availableStock} Available",
                              style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("AVERAGE COST", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(s.avgCost),
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),

                  // Footer batch / warehouse & Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, size: 12, color: textSub),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                s.damagedQty > 0 ? "${s.damagedQty} damaged units reported" : "Zero damaged stock units",
                                style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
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
          ],
        ),
      ),
    );
  }

  // --- High Fidelity Desktop-Inspired Swipeable Database Sheet ---
  Widget _buildHighFidelityTableView(List<StockItem> list) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF8FAFC),
              child: const Row(
                children: [
                  Icon(Icons.table_chart_rounded, color: primaryPink, size: 16),
                  SizedBox(width: 8),
                  Text(
                    "STOCK LOGISTICAL REGISTRY (SWIPE LEFT/RIGHT)",
                    style: TextStyle(color: textMain, fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                dataRowMinHeight: 52,
                dataRowMaxHeight: 60,
                columns: const [
                  DataColumn(label: Text("PRODUCT DESCRIPTION", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("WAREHOUSE LOCATION", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("CURRENT STOCK", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("AVAILABLE STOCK", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("DAMAGED / EXPIRED", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("AVG COST", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("TOTAL VALUATION", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("ALERT STATUS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                ],
                rows: list.map((s) {
                  final bool isLowStock = s.alertStatus == 'LOW STOCK';
                  final bool isOutOfStock = s.alertStatus == 'OUT OF STOCK';

                  final Color statusColor = isOutOfStock
                      ? const Color(0xFFEF4444)
                      : isLowStock
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF10B981);

                  return DataRow(
                    cells: [
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textMain)),
                            Text("SKU: ${s.sku}", style: const TextStyle(color: textSub, fontSize: 9)),
                          ],
                        ),
                      ),
                      DataCell(Text(s.warehouse, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                      DataCell(Text("${s.currentStock} Units", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      DataCell(Text("${s.availableStock} Units", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      DataCell(Text("${s.damagedQty} Units", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500))),
                      DataCell(Text(_formatCurrency(s.avgCost), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      DataCell(Text(_formatCurrency(s.currentStock * s.avgCost), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.alertStatus,
                            style: TextStyle(color: statusColor, fontSize: 8, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderHistoryOrLogs() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(Icons.feed_rounded, color: primaryPink, size: 28),
          const SizedBox(height: 12),
          Text(
            "No entries recorded in $_activeTab yet.",
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            "Logistics, outward dispatches, and warehouse transfers report auto-generated logs here.",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
