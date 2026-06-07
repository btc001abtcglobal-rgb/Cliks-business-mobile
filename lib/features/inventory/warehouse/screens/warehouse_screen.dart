import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../../../../features/dashboard/widgets/app_drawer.dart';

class WarehouseItem {
  final String id;
  final String code;
  final String name;
  final String type;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String managerName;
  final String managerMobile;
  double stockWorth;
  int itemsCount;
  String status; // 'Active', 'Full', 'Maintenance'

  WarehouseItem({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.managerName,
    required this.managerMobile,
    required this.stockWorth,
    required this.itemsCount,
    required this.status,
  });

  factory WarehouseItem.fromJson(Map<String, dynamic> json) {
    return WarehouseItem(
      id: json['id']?.toString() ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'Godown (Bulk Storage)',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      managerName: json['contact_person'] as String? ?? '',
      managerMobile: json['phone_number'] as String? ?? '',
      stockWorth: 0.0,
      itemsCount: 0,
      status: json['status'] as String? ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'code': code,
      'type': type,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'contact_person': managerName,
      'phone_number': managerMobile,
      'status': status,
    };
  }
}

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> {
  // --- Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color primaryPurple = Color(0xFF7C3AED); // Purple CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  // --- State Variables ---
  final List<WarehouseItem> _warehouses = [];
  final List<String> _productsList = ['MacBook Pro M3', 'iPhone 15 Pro 256GB', 'Logitech MX Master 3S'];
  String _searchQuery = '';
  String _activeTab = 'Registered Godowns & Locations'; // 'Registered Godowns & Locations', 'Warehouse Stock Registry', 'Goods Inward Historical logs', 'Inter-Warehouse Transfers'
  String _statusFilter = 'All';
  String _typeFilter = 'All';
  bool _isTableView = false; // Toggle between card view and swipeable ledger database!
  int _inwardReceiptsAudited = 2; // Starting dynamic seed count

  @override
  void initState() {
    super.initState();
    _loadWarehouses();
  }

  Future<void> _loadWarehouses() async {
    try {
      final res = await ApiService().get('/warehouses');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _warehouses.clear();
          _warehouses.addAll(list.map((e) => WarehouseItem.fromJson(e as Map<String, dynamic>)));
        });
      }

      final pRes = await ApiService().get('/products');
      if (pRes is Map && pRes.containsKey('data')) {
        final List pList = pRes['data'] ?? [];
        final List<String> loadedProducts = pList
            .map((e) => e['name'] as String? ?? '')
            .where((name) => name.isNotEmpty)
            .toList();
        if (loadedProducts.isNotEmpty) {
          setState(() {
            _productsList.clear();
            _productsList.addAll(loadedProducts);
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading warehouses: $e");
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

  // --- Modal Wizard Dialog Sheet (Goods Inward Receiving) ---
  void _openGoodsInwardWizard(BuildContext parentContext) {
    if (_warehouses.isEmpty) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(
          content: Text('No warehouses registered. Please add a warehouse facility first.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final formKey = GlobalKey<FormState>();
    final billRefController = TextEditingController(text: "BILL-90112");
    String selectedProduct = _productsList.isNotEmpty ? _productsList[0] : "MacBook Pro M3";
    final qtyController = TextEditingController(text: "10");
    WarehouseItem selectedWarehouse = _warehouses[0];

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
                                "Goods Inward Receipt",
                                style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Audit-log fresh incoming inventory bills",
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
                              _buildFormField("PURCHASE BILL / REF ID *", billRefController, "BILL-90112"),
                              const SizedBox(height: 16),

                              _buildDropdownField(
                                label: "PRODUCT NAME *",
                                value: selectedProduct,
                                items: _productsList,
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedProduct = val);
                                },
                              ),
                              const SizedBox(height: 16),

                              _buildFormField("RECEIVED QUANTITY *", qtyController, "0"),
                              const SizedBox(height: 16),

                              _buildDropdownField(
                                label: "RECEIVING DESTINATION WAREHOUSE *",
                                value: selectedWarehouse.name,
                                items: _warehouses.map((w) => w.name).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      selectedWarehouse = _warehouses.firstWhere((w) => w.name == val);
                                    });
                                  }
                                },
                              ),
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
                              final int qty = int.tryParse(qtyController.text.trim()) ?? 0;
                              final double valueInward = qty * (selectedProduct.contains("MacBook") ? 120000.0 : 10000.0);

                              setState(() {
                                _inwardReceiptsAudited++;
                                selectedWarehouse.stockWorth += valueInward;
                                selectedWarehouse.itemsCount += qty;
                              });

                              Navigator.pop(context);

                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Text('Successfully logged goods inward receipt for $qty $selectedProduct units under ${billRefController.text.trim()}!'),
                                  backgroundColor: const Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Log Good Inward Receipt",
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

  // --- Modal Wizard Dialog Sheet (Register New Warehouse Facility) ---
  void _openRegisterWarehouseWizard(BuildContext parentContext) {
    final formKey = GlobalKey<FormState>();
    final nextCode = "WH-FAC-0${_warehouses.length + 1}";

    final nameController = TextEditingController();
    final codeController = TextEditingController();
    String facilityType = "Godown (Bulk Storage)";
    final addressController = TextEditingController();
    final cityController = TextEditingController();
    final stateController = TextEditingController();
    final pincodeController = TextEditingController();
    final managerController = TextEditingController();
    final mobileController = TextEditingController();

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
                height: MediaQuery.of(context).size.height * 0.85,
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
                                "Register New Warehouse Facility",
                                style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Register branch logistical storage warehouses",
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
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("WAREHOUSE NAME *", nameController, "Delhi Godown"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("WAREHOUSE CODE *", codeController, nextCode),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              _buildDropdownField(
                                label: "FACILITY TYPE *",
                                value: facilityType,
                                items: ['Godown (Bulk Storage)', 'Cold Storage', 'Fulfillment Center', 'Distribution Depot'],
                                onChanged: (val) {
                                  if (val != null) setModalState(() => facilityType = val);
                                },
                              ),
                              const SizedBox(height: 16),

                              _buildFormField("ADDRESS *", addressController, "Plot No 40..."),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("CITY *", cityController, "City name"),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _buildFormField("STATE *", stateController, "State"),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _buildFormField("PINCODE *", pincodeController, "110020"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFormField("CONTACT MANAGER NAME *", managerController, "Sunil Verma"),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildFormField("CONTACT MOBILE NO *", mobileController, "+91 99100 98765"),
                                  ),
                                ],
                              ),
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
                              final newWarehouse = WarehouseItem(
                                id: '',
                                code: codeController.text.trim(),
                                name: nameController.text.trim(),
                                type: facilityType,
                                address: addressController.text.trim(),
                                city: cityController.text.trim(),
                                state: stateController.text.trim(),
                                pincode: pincodeController.text.trim(),
                                managerName: managerController.text.trim(),
                                managerMobile: mobileController.text.trim(),
                                stockWorth: 0.0,
                                itemsCount: 0,
                                status: "Active",
                              );

                                ApiService().post('/warehouses', body: newWarehouse.toJson()).then((_) {
                                  _loadWarehouses();
                                  if (!context.mounted) return;
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(parentContext).showSnackBar(
                                    SnackBar(
                                      content: Text('Successfully registered logistical facility for ${newWarehouse.name}!'),
                                      backgroundColor: primaryPink,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }).catchError((e) {
                                  debugPrint("Error registering warehouse: $e");
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(parentContext).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to register warehouse: $e'),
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
                            "Register Facility Profile",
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

  void _showWarehouseActionSheet(BuildContext parentContext) {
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
                "Warehouse Logistical Operations",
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
                        _openGoodsInwardWizard(parentContext);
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
                              child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Goods Inward",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Inward Logs",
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
                        _openRegisterWarehouseWizard(parentContext);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED).withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(color: Color(0xFF7C3AED), shape: BoxShape.circle),
                              child: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Register Godown",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Add Logistical Hub",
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
    final double totalStockWorthSum = _warehouses.fold(0.0, (sum, w) => sum + w.stockWorth);
    final int activeGodownsCount = _warehouses.where((w) => w.status == 'Active').length;

    // Dynamic Filter mapping
    final filteredWarehouses = _warehouses.where((w) {
      final matchesQuery = _searchQuery.isEmpty ||
          w.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          w.code.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          w.city.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All' || w.status.toLowerCase() == _statusFilter.toLowerCase();

      final matchesType = _typeFilter == 'All' || w.type.toLowerCase() == _typeFilter.toLowerCase();

      return matchesQuery && matchesStatus && matchesType;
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
          "Warehouse Ledger",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showWarehouseActionSheet(context),
        backgroundColor: primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildMetricsGrid(activeGodownsCount, totalStockWorthSum, 0, _inwardReceiptsAudited),
            _buildSearchFilterSection(),
            if (_isTableView)
              _buildHighFidelityTableView(filteredWarehouses)
            else
              _buildWarehousesList(filteredWarehouses),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(int activeGodowns, double worth, int pendingShipments, int auditedReceipts) {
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
            "ACTIVE GODOWNS",
            "$activeGodowns Active",
            const Color(0xFFEF4444),
            Icons.warehouse_rounded,
          ),
          _buildMetricCard(
            "TOTAL WAREHOUSE WORTH",
            _formatCurrency(worth),
            const Color(0xFF10B981),
            Icons.monetization_on_outlined,
          ),
          _buildMetricCard(
            "PENDING SHIPMENTS",
            "$pendingShipments Unsent",
            const Color(0xFF2563EB),
            Icons.local_shipping_outlined,
          ),
          _buildMetricCard(
            "INWARD AUDITED",
            "$auditedReceipts Records",
            const Color(0xFF7C3AED),
            Icons.task_outlined,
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
                _buildCapsuleTab('Registered Godowns & Locations', Icons.warehouse_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Warehouse Stock Registry', Icons.inventory_2_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Goods Inward Historical logs', Icons.receipt_long_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Inter-Warehouse Transfers', Icons.local_shipping_rounded),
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
                      items: ['All', 'Active', 'Full', 'Maintenance'].map((status) {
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
                      value: _typeFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'Godown (Bulk Storage)', 'Distribution Depot', 'Fulfillment Center'].map((cat) {
                        return DropdownMenuItem<String>(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _typeFilter = val);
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

  Widget _buildWarehousesList(List<WarehouseItem> list) {
    if (_activeTab != 'Registered Godowns & Locations') {
      return _buildPlaceholderLogs();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "REGISTERED WAREHOUSE LOCATIONS",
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
                  Icon(Icons.warehouse_outlined, color: primaryPink, size: 28),
                  SizedBox(height: 12),
                  Text("No warehouses registered", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Tap Register Godown above to catalog logistical branches.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...list.map((w) => _buildWarehouseCard(w)),
        ],
      ),
    );
  }

  Widget _buildWarehouseCard(WarehouseItem w) {
    final bool isActive = w.status == 'Active';

    final Color statusColor = isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final Color statusBgColor = isActive ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2);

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
                              w.name,
                              style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Code: ${w.code} • Facility Type: ${w.type}",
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
                          w.status.toUpperCase(),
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
                            const Text("LOGISTICS ADDRESS", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${w.address}, ${w.city} - ${w.pincode}",
                              style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("STOCK WORTH", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(w.stockWorth),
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
                            const Text("FACILITY MANAGER", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${w.managerName} (${w.managerMobile})",
                              style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("ITEMS CAPACITY", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${w.itemsCount} Catalog Units",
                              style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.end,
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
  Widget _buildHighFidelityTableView(List<WarehouseItem> list) {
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
                    "LOGISTICS FACILITIES REGISTRY (SWIPE LEFT/RIGHT)",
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
                  DataColumn(label: Text("FACILITY PROFILE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("LOGISTICS ADDRESS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("MANAGER CONTACT", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("VALUATION STOCK", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("FACILITY STATUS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                ],
                rows: list.map((w) {
                  final bool isActive = w.status == 'Active';
                  final Color statusColor = isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

                  return DataRow(
                    cells: [
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(w.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textMain)),
                            Text("Code: ${w.code} • ${w.type}", style: const TextStyle(color: textSub, fontSize: 9)),
                          ],
                        ),
                      ),
                      DataCell(Text("${w.address}, ${w.city} (${w.pincode})", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600))),
                      DataCell(Text("${w.managerName} (${w.managerMobile})", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      DataCell(Text("${_formatCurrency(w.stockWorth)} (${w.itemsCount} Units)", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            w.status.toUpperCase(),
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

  Widget _buildPlaceholderLogs() {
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
          const Icon(Icons.receipt_long_rounded, color: primaryPink, size: 28),
          const SizedBox(height: 12),
          Text(
            "No logs registered in $_activeTab yet.",
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            "Logging new goods inward receipts will auto-populate logs, audit sheets, and warehouse statistics.",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
