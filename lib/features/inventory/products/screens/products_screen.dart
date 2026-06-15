import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../../../../features/dashboard/widgets/app_drawer.dart';

class ProductItem {
  final String code;
  final String name;
  final String shortName;
  final String sku;
  final String category;
  final String brand;
  final String barcode;
  final String hsn;
  final double purchaseCost;
  final double retailSelling;
  final double wholesalePrice;
  final double dealerPrice;
  final double mrp;
  final double discountPercent;
  final String gstRate;
  final String taxType; // Tax Inclusive, Tax Exclusive
  final int openingQty;
  final int minQtyAlert;
  final int reorderLevel;
  final String primaryUnit;
  final String batchIdentifier;
  final DateTime? expiryDate;
  final String warehouse;
  final String rackLocation;
  final String productType; // 'Physical Product' or 'Service Offering'
  int stockCount;

  ProductItem({
    required this.code,
    required this.name,
    required this.shortName,
    required this.sku,
    required this.category,
    required this.brand,
    required this.barcode,
    required this.hsn,
    required this.purchaseCost,
    required this.retailSelling,
    required this.wholesalePrice,
    required this.dealerPrice,
    required this.mrp,
    required this.discountPercent,
    required this.gstRate,
    required this.taxType,
    required this.openingQty,
    required this.minQtyAlert,
    required this.reorderLevel,
    required this.primaryUnit,
    required this.batchIdentifier,
    this.expiryDate,
    required this.warehouse,
    required this.rackLocation,
    required this.productType,
    required this.stockCount,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      code: (json['id']?.toString() ?? json['code']) as String? ?? '',
      name: json['name'] as String? ?? '',
      shortName: json['shortName'] as String? ?? json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      category: json['category'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      barcode: json['barcode'] as String? ?? '',
      hsn: json['hsn'] as String? ?? '',
      purchaseCost: (json['purchase_price'] ?? json['purchaseCost'] as num?)?.toDouble() ?? 0.0,
      retailSelling: (json['selling_price'] ?? json['retailSelling'] as num?)?.toDouble() ?? 0.0,
      wholesalePrice: (json['wholesalePrice'] as num?)?.toDouble() ?? 0.0,
      dealerPrice: (json['dealerPrice'] as num?)?.toDouble() ?? 0.0,
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0.0,
      gstRate: json['gstRate'] as String? ?? "${json['tax_percentage'] ?? 18}% GST",
      taxType: json['taxType'] as String? ?? 'Tax Inclusive',
      openingQty: (json['openingQty'] as num?)?.toInt() ?? 0,
      minQtyAlert: (json['low_stock_threshold'] ?? json['minQtyAlert'] as num?)?.toInt() ?? 5,
      reorderLevel: (json['reorderLevel'] as num?)?.toInt() ?? 8,
      primaryUnit: json['primaryUnit'] as String? ?? 'Pcs (Pieces)',
      batchIdentifier: json['batch_number'] as String? ?? json['batchIdentifier'] as String? ?? '',
      expiryDate: json['expiry_date'] != null ? DateTime.parse(json['expiry_date'] as String) : (json['expiryDate'] != null ? DateTime.parse(json['expiryDate'] as String) : null),
      warehouse: json['warehouse_id'] as String? ?? json['warehouse'] as String? ?? 'Main Godown',
      rackLocation: json['rackLocation'] as String? ?? '',
      productType: json['productType'] as String? ?? 'Physical Product',
      stockCount: (json['quantity'] ?? json['stockCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sku': sku,
      'category': category,
      'quantity': stockCount,
      'low_stock_threshold': minQtyAlert,
      'purchase_price': purchaseCost,
      'selling_price': retailSelling,
      'barcode': barcode,
      'batch_number': batchIdentifier,
      'expiry_date': expiryDate?.toIso8601String(),
      'tax_percentage': double.tryParse(gstRate.replaceAll('% GST', '')) ?? 18.0,
      'warehouse_id': warehouse,
    };
  }
}

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  // --- Styling Tokens ---
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color primaryPurple = Color(0xFF7C3AED); // Purple Register CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color darkGreen = Color(0xFF0D5237); // Web dark green toggle color

  // --- State Variables ---
  final List<ProductItem> _products = [];
  String _searchQuery = '';
  String _activeTab = 'Products & Services List'; // 'Products & Services List', 'Movement History & Logs', 'Advanced Profit & Expiry'
  String _stockFilter = 'All';
  String _categoryFilter = 'All';
  bool _isTableView = false; // Toggle between list cards and exact high-fidelity database table layout!

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final res = await ApiService().get('/products');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _products.clear();
          _products.addAll(list.map((e) => ProductItem.fromJson(e as Map<String, dynamic>)));
        });
      }
    } catch (e) {
      debugPrint("Error loading products: $e");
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

  String _formatDate(DateTime? date) {
    if (date == null) return "dd/mm/yyyy";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  // --- Modal Wizard Dialog Sheet (Register Product) ---
  void _openRegisterProductWizard(BuildContext parentContext) {
    final nextCode = "PRO-39${71 + _products.length}";
    final formKey = GlobalKey<FormState>();

    // Initial controllers representing screenshots 2 & 3
    String productType = "Physical Product"; // Toggle button state

    final nameController = TextEditingController();
    final shortNameController = TextEditingController();
    final skuController = TextEditingController();

    final categoryController = TextEditingController();
    final brandController = TextEditingController();
    final barcodeController = TextEditingController();
    final hsnController = TextEditingController();

    final purchaseCostController = TextEditingController();
    final retailSellingController = TextEditingController();
    final wholesaleController = TextEditingController();
    final dealerController = TextEditingController();
    final mrpController = TextEditingController();
    final discountController = TextEditingController();

    String gstRate = "18% GST";
    String taxType = "Tax Inclusive";

    // Stock controls parameters
    final openingQtyController = TextEditingController();
    final minQtyController = TextEditingController();
    final reorderController = TextEditingController();
    String primaryUnit = "Pcs (Pieces)";

    final batchController = TextEditingController();
    DateTime? expiryDate = DateTime(2029, 05, 20);
    final warehouseController = TextEditingController();
    final rackController = TextEditingController();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final isPhysical = productType == "Physical Product";

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.90,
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "New Product Registration",
                                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: primaryPink.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        nextCode,
                                        style: const TextStyle(
                                          color: primaryPink,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "Products & Inventory Registry",
                                      style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ],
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
                              // Product type toggle Row
                              Row(
                                children: [
                                  _buildTypeButton("Physical Product", productType == "Physical Product", () {
                                    setModalState(() => productType = "Physical Product");
                                  }),
                                  const SizedBox(width: 10),
                                  _buildTypeButton("Service Offering", productType == "Service Offering", () {
                                    setModalState(() => productType = "Service Offering");
                                  }),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Group 1: Specifications
                              _buildFormGroupHeader("ITEM SPECIFICATIONS", Icons.label_important_outline_rounded),
                              _buildFormSection(
                                children: [
                                  _buildFormField("ITEM NAME *", nameController, "e.g. MacBook Pro M3"),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("SHORT DISPLAY NAME", shortNameController, "e.g. MacBook"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("SKU CODE *", skuController, "e.g. MAC-M3-8"),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              // Group 2: Classification
                              _buildFormGroupHeader("CLASSIFICATION & LABELS", Icons.category_rounded),
                              _buildFormSection(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("CATEGORY", categoryController, "Electronics"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("BRAND", brandController, "Apple"),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("BARCODE NUMBER", barcodeController, "Scan or Enter Barcode"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("HSN / SAC CODE", hsnController, "8471"),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              // Group 3: Pricing & Costing
                              _buildFormGroupHeader("PRICING & VALUATION (₹)", Icons.payments_rounded),
                              _buildFormSection(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("PURCHASE COST (₹) *", purchaseCostController, "0"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("RETAIL SELLING (₹) *", retailSellingController, "0"),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("WHOLESALE PRICE (₹)", wholesaleController, "0"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("DEALER PRICE (₹)", dealerController, "0"),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("MAX RETAIL PRICE (MRP) *", mrpController, "0"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("DISCOUNT %", discountController, "0"),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdownField(
                                          label: "GST RATE (%)",
                                          value: gstRate,
                                          items: ['18% GST', '12% GST', '5% GST', '0% GST'],
                                          onChanged: (val) {
                                            if (val != null) setModalState(() => gstRate = val);
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildDropdownField(
                                          label: "TAX TYPE",
                                          value: taxType,
                                          items: ['Tax Inclusive', 'Tax Exclusive'],
                                          onChanged: (val) {
                                            if (val != null) setModalState(() => taxType = val);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              // Group 4: Inventory (Visible ONLY if Physical Product is selected)
                              if (isPhysical) ...[
                                _buildFormGroupHeader("INVENTORY & STOCK CONTROLS", Icons.inventory_2_rounded),
                                _buildFormSection(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildFormField("OPENING QTY *", openingQtyController, "0"),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _buildFormField("MINIMUM QTY ALERT *", minQtyController, "5"),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildFormField("REORDER LEVEL *", reorderController, "8"),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _buildDropdownField(
                                            label: "PRIMARY UNIT",
                                            value: primaryUnit,
                                            items: ['Pcs (Pieces)', 'Box', 'Kg', 'Litres', 'Hours'],
                                            onChanged: (val) {
                                              if (val != null) setModalState(() => primaryUnit = val);
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 24, thickness: 1, color: Color(0xFFE2E8F0)),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildFormField("BATCH IDENTIFIER", batchController, "B-8902"),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                "EXPIRY DATE",
                                                style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                                              ),
                                              const SizedBox(height: 6),
                                              InkWell(
                                                onTap: () async {
                                                  final picked = await showDatePicker(
                                                    context: context,
                                                    initialDate: expiryDate ?? DateTime.now(),
                                                    firstDate: DateTime(2025),
                                                    lastDate: DateTime(2035),
                                                  );
                                                  if (picked != null) {
                                                    setModalState(() => expiryDate = picked);
                                                  }
                                                },
                                                child: Container(
                                                  height: 40,
                                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(12),
                                                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        _formatDate(expiryDate),
                                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textMain),
                                                      ),
                                                      const Icon(Icons.calendar_today_rounded, size: 13, color: textSub),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildFormField("WAREHOUSE", warehouseController, "Main Godown"),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _buildFormField("RACK LOCATION", rackController, "Rack 4"),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 20),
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
                              final double pCost = double.tryParse(purchaseCostController.text.trim()) ?? 0.0;
                              final double rSell = double.tryParse(retailSellingController.text.trim()) ?? 0.0;
                              final double wSell = double.tryParse(wholesaleController.text.trim()) ?? 0.0;
                              final double dSell = double.tryParse(dealerController.text.trim()) ?? 0.0;
                              final double maxRp = double.tryParse(mrpController.text.trim()) ?? 0.0;
                              final double disc = double.tryParse(discountController.text.trim()) ?? 0.0;

                              final int openQty = double.tryParse(openingQtyController.text.trim())?.toInt() ?? 0;
                              final int minAlert = double.tryParse(minQtyController.text.trim())?.toInt() ?? 0;
                              final int reorder = double.tryParse(reorderController.text.trim())?.toInt() ?? 0;

                              final newProduct = ProductItem(
                                code: nextCode,
                                name: nameController.text.trim(),
                                shortName: shortNameController.text.trim(),
                                sku: skuController.text.trim(),
                                category: categoryController.text.trim(),
                                brand: brandController.text.trim(),
                                barcode: barcodeController.text.trim().isEmpty ? 'N/A' : barcodeController.text.trim(),
                                hsn: hsnController.text.trim(),
                                purchaseCost: pCost,
                                retailSelling: rSell,
                                wholesalePrice: wSell,
                                dealerPrice: dSell,
                                mrp: maxRp,
                                discountPercent: disc,
                                gstRate: gstRate,
                                taxType: taxType,
                                openingQty: openQty,
                                minQtyAlert: minAlert,
                                reorderLevel: reorder,
                                primaryUnit: primaryUnit,
                                batchIdentifier: batchController.text.trim().isEmpty ? 'N/A' : batchController.text.trim(),
                                expiryDate: isPhysical ? expiryDate : null,
                                warehouse: warehouseController.text.trim().isEmpty ? 'N/A' : warehouseController.text.trim(),
                                rackLocation: rackController.text.trim().isEmpty ? 'N/A' : rackController.text.trim(),
                                productType: productType,
                                stockCount: isPhysical ? openQty : 0,
                              );

                              ApiService().post('/products', body: newProduct.toJson()).then((_) {
                                _loadProducts();
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Successfully registered ${newProduct.name}!'),
                                    backgroundColor: primaryPurple,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }).catchError((e) {
                                debugPrint("Error creating product: $e");
                                if (!parentContext.mounted) return;
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to register product: $e'),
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
                            "Register Product",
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

  Widget _buildTypeButton(String label, bool isSelected, VoidCallback tap) {
    return Expanded(
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? darkGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? darkGreen : const Color(0xFFE2E8F0),
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : textMain,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormGroupHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: primaryPink, size: 16),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: textMain,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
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

  @override
  Widget build(BuildContext context) {
    // Dynamic math computations matching seed data
    final double stockValuationSum = _products.where((p) => p.productType == 'Physical Product').fold(0.0, (sum, p) => sum + (p.stockCount * p.purchaseCost));
    final int lowStockSkuCount = _products.where((p) => p.productType == 'Physical Product' && p.stockCount <= p.minQtyAlert).length;
    final int totalSkus = _products.length;
    final int totalPhysicalUnitsSum = _products.where((p) => p.productType == 'Physical Product').fold(0, (sum, p) => sum + p.stockCount);

    // Dynamic Filter mapping
    final filteredProducts = _products.where((p) {
      final matchesQuery = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.sku.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.barcode.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStock = _stockFilter == 'All' ||
          (_stockFilter == 'In Stock' && p.stockCount > p.minQtyAlert) ||
          (_stockFilter == 'Low Stock' && p.productType == 'Physical Product' && p.stockCount <= p.minQtyAlert);

      final matchesCategory = _categoryFilter == 'All' || p.category.toLowerCase() == _categoryFilter.toLowerCase();

      return matchesQuery && matchesStock && matchesCategory;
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
          "Products",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openRegisterProductWizard(context),
        backgroundColor: primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_to_photos_rounded, color: Colors.white, size: 26),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildMetricsGrid(stockValuationSum, lowStockSkuCount, totalSkus, totalPhysicalUnitsSum),
            _buildSearchFilterSection(),
            if (_isTableView)
              _buildHighFidelityTableView(filteredProducts)
            else
              _buildProductsList(filteredProducts),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(double costValuation, int lowStockCount, int skus, int units) {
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
            "STOCK VALUATION (COST)",
            _formatCurrency(costValuation),
            const Color(0xFFEF4444),
            Icons.stacked_line_chart_rounded,
          ),
          _buildMetricCard(
            "LOW STOCK SKU ALERTS",
            lowStockCount.toString(),
            const Color(0xFFF59E0B),
            Icons.warning_amber_rounded,
          ),
          _buildMetricCard(
            "TOTAL CATALOG SKUS",
            skus.toString(),
            const Color(0xFF2563EB),
            Icons.layers_outlined,
          ),
          _buildMetricCard(
            "TOTAL PHYSICAL UNITS",
            units.toString(),
            const Color(0xFF7C3AED),
            Icons.token_outlined,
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
                _buildCapsuleTab('Products & Services List', Icons.list_alt_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Movement History & Logs', Icons.history_rounded),
                const SizedBox(width: 8),
                _buildCapsuleTab('Advanced Profit & Expiry', Icons.trending_up_rounded),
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
                      hintText: "Search by name, SKU or barcode...",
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
                      value: _stockFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'In Stock', 'Low Stock'].map((status) {
                        return DropdownMenuItem<String>(value: status, child: Text(status));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _stockFilter = val);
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
                      value: _categoryFilter,
                      style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                      items: ['All', 'Electronics', 'Services'].map((cat) {
                        return DropdownMenuItem<String>(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _categoryFilter = val);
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

  Widget _buildProductsList(List<ProductItem> list) {
    if (_activeTab != 'Products & Services List') {
      return _buildPlaceholderHistoryOrExpiryTabs();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "PRODUCTS & SERVICES DIRECTORY",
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
                  Text("No products registered", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Tap Add Product / Service above to catalog items.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...list.map((p) => _buildProductCard(p)),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductItem p) {
    final bool isPhysical = p.productType == 'Physical Product';
    final bool isLowStock = isPhysical && p.stockCount <= p.minQtyAlert;

    final Color statusColor = isLowStock
        ? const Color(0xFFEF4444)
        : !isPhysical
            ? const Color(0xFF7C3AED)
            : const Color(0xFF10B981);

    final Color statusBgColor = isLowStock
        ? const Color(0xFFFEE2E2)
        : !isPhysical
            ? const Color(0xFFF3E8FF)
            : const Color(0xFFD1FAE5);

    final String statusText = isLowStock
        ? "LOW STOCK"
        : !isPhysical
            ? "SERVICE"
            : "IN STOCK";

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
                              p.name,
                              style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "SKU: ${p.sku} • HSN: ${p.hsn}",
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
                          statusText,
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
                            const Text("CLASSIFICATION", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text("${p.category} (${p.brand})", style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("STOCK LEVEL", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              isPhysical ? "${p.stockCount} / ${p.minQtyAlert} ${p.primaryUnit}" : "Unlimited Service",
                              style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w900),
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
                            const Text("COST / SELLING PRICE", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${_formatCurrency(p.purchaseCost)} / ${_formatCurrency(p.retailSelling)}",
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
                            const Text("TAX COMPLIANCE", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                              "${p.gstRate} (${p.taxType})",
                              style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.bold),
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
                            const Icon(Icons.warehouse_rounded, size: 12, color: textSub),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                isPhysical ? "Batch: ${p.batchIdentifier} @ ${p.warehouse}" : "Digital Cloud Deliverable",
                                style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Stock increment adjust CTA
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                        ),
                        child: Row(
                          children: [
                            _buildMiniActionIcon(Icons.add_rounded, () {
                              if (isPhysical) {
                                final int newQty = p.stockCount + 1;
                                final updatedPayload = p.toJson();
                                updatedPayload['quantity'] = newQty;
                                ApiService().put('/products/${p.code}', body: updatedPayload).then((_) {
                                  setState(() {
                                    p.stockCount = newQty;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Incremented ${p.name} stock level to $newQty!'),
                                      backgroundColor: const Color(0xFF10B981),
                                      duration: const Duration(seconds: 1),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }).catchError((e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to update stock: $e'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                });
                              }
                            }),
                            _buildMiniActionIcon(Icons.remove_rounded, () {
                              if (isPhysical && p.stockCount > 0) {
                                final int newQty = p.stockCount - 1;
                                final updatedPayload = p.toJson();
                                updatedPayload['quantity'] = newQty;
                                ApiService().put('/products/${p.code}', body: updatedPayload).then((_) {
                                  setState(() {
                                    p.stockCount = newQty;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Decremented ${p.name} stock level to $newQty!'),
                                      backgroundColor: const Color(0xFFEF4444),
                                      duration: const Duration(seconds: 1),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }).catchError((e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to update stock: $e'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                });
                              }
                            }),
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

  Widget _buildMiniActionIcon(IconData icon, VoidCallback tap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 13,
            color: textSub,
          ),
        ),
      ),
    );
  }

  // --- High Fidelity Desktop-Inspired Swipeable Database Sheet ---
  Widget _buildHighFidelityTableView(List<ProductItem> list) {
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
                    "DATABASE INTERACTIVE LEDGER (SWIPE LEFT/RIGHT)",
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
                  DataColumn(label: Text("PRODUCT DETAILS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("CLASSIFICATION", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("STOCK LEVEL", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("PURCHASE / SALES (₹)", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("GST & HSN", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                  DataColumn(label: Text("STATUS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9.5, color: textSub))),
                ],
                rows: list.map((p) {
                  final isPhysical = p.productType == 'Physical Product';
                  final isLowStock = isPhysical && p.stockCount <= p.minQtyAlert;

                  final statusColor = isLowStock
                      ? const Color(0xFFEF4444)
                      : !isPhysical
                          ? const Color(0xFF7C3AED)
                          : const Color(0xFF10B981);

                  return DataRow(
                    cells: [
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textMain)),
                            Text("SKU: ${p.sku} (${p.code})", style: const TextStyle(color: textSub, fontSize: 9)),
                          ],
                        ),
                      ),
                      DataCell(Text("${p.category} (${p.brand})", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600))),
                      DataCell(Text(isPhysical ? "${p.stockCount} ${p.primaryUnit}" : "Unlimited Service", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor))),
                      DataCell(Text("${_formatCurrency(p.purchaseCost)} / ${_formatCurrency(p.retailSelling)}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      DataCell(Text("${p.gstRate} (HSN: ${p.hsn})", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isLowStock ? "LOW STOCK" : !isPhysical ? "SERVICE" : "IN STOCK",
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

  Widget _buildPlaceholderHistoryOrExpiryTabs() {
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
          const Icon(Icons.bar_chart_rounded, color: primaryPink, size: 28),
          const SizedBox(height: 12),
          Text(
            "No logs registered in $_activeTab yet.",
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            "Audit movement ledgers and expire alarms automatically as stocks fluctuate.",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
