import 'package:flutter/material.dart';
import '../../../../../core/services/api_service.dart';
import '../../../dashboard/widgets/app_drawer.dart';

class PosProduct {
  final int id;
  final String name;
  final String sku;
  final double price;
  int stock;
  final String category;
  final double taxPercentage;

  PosProduct({
    required this.id,
    required this.name,
    required this.sku,
    required this.price,
    required this.stock,
    required this.category,
    required this.taxPercentage,
  });

  factory PosProduct.fromJson(Map<String, dynamic> json) {
    return PosProduct(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      price: (json['selling_price'] as num?)?.toDouble() ?? 0.0,
      stock: (json['quantity'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? 'General',
      taxPercentage: (json['tax_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'selling_price': price,
      'quantity': stock,
      'category': category,
      'tax_percentage': taxPercentage,
    };
  }
}

class PosCartItem {
  final PosProduct product;
  int quantity;
  // Controller keeps the qty text-field in sync with +/− button taps
  late TextEditingController qtyController;

  PosCartItem({
    required this.product,
    required this.quantity,
  }) {
    qtyController = TextEditingController(text: '$quantity');
  }

  void dispose() => qtyController.dispose();

  void updateQty(int newQty) {
    quantity = newQty;
    qtyController.text = '$newQty';
  }

  double get subtotal => product.price * quantity;
}

class POSBillingScreen extends StatefulWidget {
  const POSBillingScreen({super.key});

  @override
  State<POSBillingScreen> createState() => _POSBillingScreenState();
}

class _POSBillingScreenState extends State<POSBillingScreen> {
  // --- Design Colors matching screenshots ---
  static const Color primaryGreen = Color(0xFF0F9F70); // Green CTA
  static const Color primaryOrange = Color(0xFFD97706); // Amber Card CTA
  static const Color primaryIndigo = Color(0xFF4F46E5); // Indigo UPI CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  // --- State Variables ---
  final List<PosProduct> _products = [];
  final List<PosCartItem> _cart = [];
  String _searchQuery = '';
  String _activeCategory = 'All';
  int _todayOrders = 0;
  double _totalSalesSum = 0.0;

  // Billing configurations
  double _discountFlat = 0.0;
  double _gstRatePercent = 0.0;
  // Note: GST rate is per-product from product.taxPercentage; no global override

  final TextEditingController _discountController = TextEditingController(text: "0");
  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadTodaySummary();

    _discountController.addListener(() {
      final val = double.tryParse(_discountController.text.trim()) ?? 0.0;
      setState(() {
        _discountFlat = val;
      });
    });
  }

  Future<void> _loadProducts() async {
    try {
      final res = await ApiService().get('/products');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _products.clear();
          _products.addAll(list.map((e) => PosProduct.fromJson(e as Map<String, dynamic>)));
        });
      }
    } catch (e) {
      debugPrint("Error loading products: $e");
    }
  }

  Future<void> _loadTodaySummary() async {
    try {
      final res = await ApiService().get('/pos/today-summary');
      if (res is Map && res.containsKey('data')) {
        final data = res['data'] ?? {};
        setState(() {
          _todayOrders = data['today_orders'] as int? ?? 0;
          _totalSalesSum = (data['total_sales'] as num?)?.toDouble() ?? 0.0;
        });
      }
    } catch (e) {
      debugPrint("Error loading today summary: $e");
    }
  }

  @override
  void dispose() {
    _discountController.dispose();
    _customerController.dispose();
    super.dispose();
  }

  // --- Dynamic Math Computations ---
  double get _subtotal => _cart.fold(0.0, (sum, item) => sum + item.subtotal);
  double get _discountedSubtotal => (_subtotal - _discountFlat) < 0 ? 0.0 : (_subtotal - _discountFlat);
  double get _gstAmount {
    if (_subtotal == 0) return 0.0;
    double totalGst = 0.0;
    for (var item in _cart) {
      final double itemProportion = item.subtotal / _subtotal;
      final double itemDiscount = _discountFlat * itemProportion;
      final double itemDiscountedSubtotal = item.subtotal - itemDiscount;
      final double taxableAmount = itemDiscountedSubtotal < 0 ? 0.0 : itemDiscountedSubtotal;
      totalGst += taxableAmount * (item.product.taxPercentage / 100);
    }
    return totalGst;
  }
  double get _rawTotal => _discountedSubtotal + _gstAmount;
  double get _roundedTotal => _rawTotal.roundToDouble();
  double get _roundOffDiff => _roundedTotal - _rawTotal;

  // --- Modal sheet to Catalog new product dynamically ---
  void _openAddProductWizard() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: "100");
    final categoryCtrl = TextEditingController(text: "General");
    final skuCtrl = TextEditingController(text: "SKU-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.65,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Add Catalog Product", style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900)),
                            SizedBox(height: 3),
                            Text("Catalog a fresh POS checkout item", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold)),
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          _buildFormField("ITEM NAME *", nameCtrl, "e.g., Dell Monitor"),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: _buildFormField("PRICE (INR) *", priceCtrl, "50")),
                              const SizedBox(width: 12),
                              Expanded(child: _buildFormField("STOCK QUANTITY *", stockCtrl, "100")),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: _buildFormField("CATEGORY", categoryCtrl, "General")),
                              const SizedBox(width: 12),
                              Expanded(child: _buildFormField("SKU *", skuCtrl, "e.g., SKU-123")),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final double price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
                          final int stock = int.tryParse(stockCtrl.text.trim()) ?? 0;
                          final String sku = skuCtrl.text.trim();
                          final String category = categoryCtrl.text.trim();

                          final newProduct = PosProduct(
                            id: 0,
                            name: nameCtrl.text.trim(),
                            sku: sku,
                            price: price,
                            stock: stock,
                            category: category,
                            taxPercentage: 0.0,
                          );

                          final navigator = Navigator.of(context);
                          final messenger = ScaffoldMessenger.of(context);

                          try {
                            await ApiService().post('/products', body: newProduct.toJson());
                            _loadProducts();
                            navigator.pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Successfully cataloged ${nameCtrl.text.trim()} under $sku!'),
                                backgroundColor: primaryGreen,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          } catch (e) {
                            debugPrint("Error adding product: $e");
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Failed to add product to catalog: $e'),
                                backgroundColor: Colors.redAccent,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text("Log Item in Catalog", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Dynamic action triggering item additions to cart ---
  void _addProductToCart(PosProduct prod) {
    if (prod.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Insufficient stock for checkout!'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      final existingIndex = _cart.indexWhere((item) => item.product.sku == prod.sku);
      if (existingIndex >= 0) {
        if (_cart[existingIndex].quantity < prod.stock) {
          _cart[existingIndex].updateQty(_cart[existingIndex].quantity + 1);
        }
      } else {
        _cart.add(PosCartItem(product: prod, quantity: 1));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${prod.name} to Cart.'),
        duration: const Duration(milliseconds: 500),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // --- Reset/Complete Checkout workflow ---
  void _processPaymentSettle(String gateway) {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add products to the cart first!'),
          backgroundColor: Colors.amber,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final double settledAmt = _roundedTotal;

    final body = {
      'client_name': _customerController.text.trim().isNotEmpty ? _customerController.text.trim() : 'Walk-in Customer',
      'client_email': null,
      'amount': _subtotal,
      'tax_amount': _gstAmount,
      'total_amount': settledAmt,
      'paid_amount': settledAmt,
      'due_amount': 0.0,
      'discount_amount': _discountFlat,
      'round_off': _roundOffDiff,
      'payment_mode': gateway,
      'items': _cart.map((item) => {
        'id': item.product.id,
        'description': item.product.name,
        'quantity': item.quantity,
        'price': item.product.price,
        'tax_rate': item.product.taxPercentage,
        'total': item.subtotal,
        'source': 'products',
      }).toList(),
    };

    ApiService().post('/pos/checkout', body: body).then((_) {
      _loadProducts();
      _loadTodaySummary();
      setState(() {
        // Dispose qty controllers before clearing
        for (final item in _cart) {
          item.dispose();
        }
        _cart.clear();
        _discountController.text = "0";
        _customerController.clear();
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaction successfully settled via $gateway: Received ₹${settledAmt.toInt()}!'),
          backgroundColor: primaryGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }).catchError((e) {
      debugPrint("Error processing payment: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to process payment: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  Widget _buildFormField(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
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

  // --- Mobile Drawer Checkout Form sheet ---
  void _openMobileCartCheckoutSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (parentContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.85,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5)),
                  ],
                ),
                child: Column(
                  children: [
                    // Pull indicator
                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("POS Checkout Cart", style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900)),
                              Text("${_cart.length} items cataloged in queue", style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold)),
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
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),

                    // Cart Items list
                    Expanded(
                      child: _cart.isEmpty
                          ? const Center(
                              child: Text("Cart is empty", style: TextStyle(color: textSub, fontWeight: FontWeight.bold)),
                            )
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.all(24),
                              itemCount: _cart.length,
                              separatorBuilder: (context, idx) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                              itemBuilder: (context, idx) {
                                final item = _cart[idx];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.product.name, style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900)),
                                            const SizedBox(height: 2),
                                            Text("₹${item.product.price.toInt()} each", style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              setState(() {
                                                if (item.quantity > 1) {
                                                  item.updateQty(item.quantity - 1);
                                                } else {
                                                  item.dispose();
                                                  _cart.removeAt(idx);
                                                }
                                              });
                                              setModalState(() {});
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                                              child: const Icon(Icons.remove, size: 12),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 12),
                                            child: SizedBox(
                                              width: 50,
                                              child: TextFormField(
                                                controller: item.qtyController,
                                                keyboardType: TextInputType.number,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                                                decoration: const InputDecoration(
                                                  isDense: true,
                                                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                                                  border: OutlineInputBorder(),
                                                ),
                                                onChanged: (val) {
                                                  final parsed = int.tryParse(val) ?? 0;
                                                  if (parsed > 0 && parsed <= item.product.stock) {
                                                    setState(() {
                                                      item.quantity = parsed;
                                                    });
                                                    setModalState(() {});
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              if (item.quantity < item.product.stock) {
                                                setState(() {
                                                  item.updateQty(item.quantity + 1);
                                                });
                                                setModalState(() {});
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                                              child: const Icon(Icons.add, size: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 16),
                                      Text("₹${item.subtotal.toInt()}", style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),

                    // Checkout details inputs
                    Container(
                      color: bg,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  height: 38,
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
                                  child: TextField(
                                    controller: _customerController,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(
                                      hintText: "Assign CRM Customer",
                                      hintStyle: TextStyle(color: textSub, fontSize: 10),
                                      border: InputBorder.none,
                                      icon: Icon(Icons.person_outline_rounded, color: textSub, size: 14),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  height: 38,
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
                                  child: TextField(
                                    controller: _discountController,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(
                                      hintText: "Discount Value",
                                      hintStyle: TextStyle(color: textSub, fontSize: 10),
                                      border: InputBorder.none,
                                      icon: Icon(Icons.discount_outlined, color: textSub, size: 14),
                                    ),
                                    onChanged: (val) {
                                      final double discount = double.tryParse(val) ?? 0.0;
                                      setState(() {
                                        _discountFlat = discount;
                                      });
                                      setModalState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Math Totals
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Subtotal", style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.bold)),
                              Text("₹${_subtotal.toInt()}", style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("GST (per-item rates)", style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.bold)),
                              Text("₹${_gstAmount.toStringAsFixed(1)}", style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Payable Total", style: TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900)),
                              Text("₹${_roundedTotal.toInt()}", style: const TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900)),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Settle CTAs
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    _processPaymentSettle("CASH");
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryGreen,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    elevation: 0,
                                  ),
                                  child: const Text("Pay Cash", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    _processPaymentSettle("UPI");
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryIndigo,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    elevation: 0,
                                  ),
                                  child: const Text("UPI Pay", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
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
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 900;

    final filteredProducts = _products.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.sku.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCat = _activeCategory == 'All' || p.category == _activeCategory;
      return matchesSearch && matchesCat;
    }).toList();

    final categories = ['All', ..._products.map((p) => p.category).where((c) => c.isNotEmpty).toSet()];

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
        title: const Text("Retail POS Terminal", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
      ),
      body: Row(
        children: [
          // ================= LEFT PANEL: Catalog Catalog & Searches =================
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Responsive POS Header summary wrap panel (No Overflow!)
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.point_of_sale_rounded, color: primaryGreen, size: 20),
                          ),
                          const SizedBox(width: 10),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Retail POS System", style: TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900)),
                              Text("Speed Checkout #1", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text("TODAY: ", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900)),
                                Text("$_todayOrders ord", style: TextStyle(color: primaryGreen, fontSize: 10, fontWeight: FontWeight.w900)),
                                const SizedBox(width: 6),
                                const Text("| ", style: TextStyle(color: textSub, fontSize: 9)),
                                Text("₹${_totalSalesSum.toInt()}", style: TextStyle(color: primaryGreen, fontSize: 10, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Search Box and Category chips (responsive wrap/scroll)
                  if (!isMobile)
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            height: 40,
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: TextField(
                              onChanged: (val) => setState(() => _searchQuery = val),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              decoration: const InputDecoration(
                                hintText: "Search items, SKU...",
                                hintStyle: TextStyle(color: textSub, fontSize: 10),
                                border: InputBorder.none,
                                icon: Icon(Icons.search_rounded, color: textSub, size: 14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 40,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              children: categories.map((cat) => _buildCatChip(cat)).toList(),
                            ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    // Mobile Search
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      height: 42,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: "Search item SKU or name...",
                          hintStyle: TextStyle(color: textSub, fontSize: 11),
                          border: InputBorder.none,
                          icon: Icon(Icons.search_rounded, color: textSub, size: 16),
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Mobile Categories scrolling
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: categories.map((cat) => _buildCatChip(cat)).toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Product catalog grid (No Overflow!)
                  Expanded(
                    child: filteredProducts.isEmpty
                        ? const Center(child: Text("No products cataloged matching query", style: TextStyle(color: textSub, fontWeight: FontWeight.bold)))
                        : GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isMobile ? 2 : 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: isMobile ? 1.25 : 1.35,
                            ),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, idx) {
                              final p = filteredProducts[idx];
                              return InkWell(
                                onTap: () => _addProductToCart(p),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.category.toUpperCase(), style: const TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w900)),
                                      const SizedBox(height: 4),
                                      Expanded(
                                        child: Text(
                                          p.name,
                                          style: const TextStyle(color: textMain, fontSize: 11.5, fontWeight: FontWeight.w900, height: 1.2),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text("SKU: ${p.sku}", style: const TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                      const Spacer(),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("₹${p.price.toInt()}", style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900)),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: p.stock > 0 ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              p.stock > 0 ? "${p.stock} left" : "OUT OF STOCK",
                                              style: TextStyle(
                                                color: p.stock > 0 ? primaryGreen : Colors.red,
                                                fontSize: 8,
                                                fontWeight: FontWeight.w900,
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
                          ),
                  ),
                ],
              ),
            ),
          ),

          // ================= RIGHT PANEL: Cart & Billing computations (Only on widescreen!) =================
          if (!isMobile)
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(left: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer assignment field
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      height: 38,
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                      child: TextField(
                        controller: _customerController,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: "Assign Customer (Walk-in / CRM...)",
                          hintStyle: TextStyle(color: textSub, fontSize: 10),
                          border: InputBorder.none,
                          icon: Icon(Icons.person_outline_rounded, color: textSub, size: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Cart Title with reset triggers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("CART LIST (${_cart.length})", style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w900)),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => setState(() => _cart.clear()),
                              child: const Text("Hold", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 4),
                            TextButton(
                              onPressed: () => setState(() => _cart.clear()),
                              child: const Text("Clear All", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 1),

                    // Scrollable cart listing items
                    Expanded(
                      child: _cart.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.shopping_basket_outlined, color: textSub, size: 28),
                                  SizedBox(height: 8),
                                  Text("Cart list is empty", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )
                          : ListView.separated(
                              itemCount: _cart.length,
                              separatorBuilder: (context, idx) => const Divider(height: 1),
                              itemBuilder: (context, idx) {
                                final item = _cart[idx];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.product.name, style: const TextStyle(color: textMain, fontSize: 11.5, fontWeight: FontWeight.w900)),
                                            Text("₹${item.product.price.toInt()} x ${item.quantity}", style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              setState(() {
                                                if (item.quantity > 1) {
                                                  item.quantity--;
                                                } else {
                                                  _cart.removeAt(idx);
                                                }
                                              });
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                                              child: const Icon(Icons.remove, size: 10),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 10),
                                            child: SizedBox(
                                              width: 50,
                                              child: TextFormField(
                                                key: ValueKey(item.product.sku + '_qty'),
                                                initialValue: '${item.quantity}',
                                                keyboardType: TextInputType.number,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                                                decoration: const InputDecoration(
                                                  isDense: true,
                                                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                                                  border: OutlineInputBorder(),
                                                ),
                                                onChanged: (val) {
                                                  final parsed = int.tryParse(val) ?? 0;
                                                  if (parsed > 0 && parsed <= item.product.stock) {
                                                    setState(() {
                                                      item.quantity = parsed;
                                                    });
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              if (item.quantity < item.product.stock) {
                                                setState(() {
                                                  item.quantity++;
                                                });
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                                              child: const Icon(Icons.add, size: 10),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 14),
                                      Text("₹${item.subtotal.toInt()}", style: const TextStyle(color: textMain, fontSize: 11.5, fontWeight: FontWeight.w900)),
                                      IconButton(
                                        onPressed: () => setState(() => _cart.removeAt(idx)),
                                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 14),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(height: 1),

                    // Billing specifications options (Discount & Tax Fields)
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("DISCOUNT", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 4),
                              Container(
                                height: 36,
                                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: TextField(
                                  controller: _discountController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                  decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 8)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("GST TAX (%)", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 4),
                              Container(
                                height: 36,
                                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<double>(
                                    value: _gstRatePercent,
                                    isExpanded: true,
                                    style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                                    items: [0.0, 5.0, 12.0, 18.0, 28.0].map((t) {
                                      return DropdownMenuItem<double>(value: t, child: Text("${t.toInt()}%"));
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _gstRatePercent = val);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Billing Totals breakdowns
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Subtotal", style: TextStyle(color: textSub, fontSize: 10.5, fontWeight: FontWeight.bold)),
                        Text("₹${_subtotal.toInt()}", style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("GST (${_gstRatePercent.toInt()}%)", style: const TextStyle(color: textSub, fontSize: 10.5, fontWeight: FontWeight.bold)),
                        Text("₹${_gstAmount.toStringAsFixed(1)}", style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Round Off", style: TextStyle(color: textSub, fontSize: 10.5, fontWeight: FontWeight.bold)),
                        Text("${_roundOffDiff >= 0 ? '+' : ''}₹${_roundOffDiff.toStringAsFixed(2)}", style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Payable Amount", style: TextStyle(color: textMain, fontSize: 12.5, fontWeight: FontWeight.w900)),
                        Text("₹${_roundedTotal.toInt()}", style: const TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Checkout Action CTAs (No Overflow!)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _processPaymentSettle("CASH"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            child: const Text("\$ Cash (F1)", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _processPaymentSettle("UPI"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryIndigo,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            child: const Text("UPI (F2)", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _processPaymentSettle("CARD"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryOrange,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            child: const Text("Card (F3)", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      // --- Floating Cart bar for Mobile Mode ---
      bottomNavigationBar: (isMobile && _cart.isNotEmpty)
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -4)),
                ],
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("${_cart.length} ITEMS ADDED", style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text("Total: ₹${_roundedTotal.toInt()}", style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900)),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _openMobileCartCheckoutSheet,
                      icon: const Icon(Icons.shopping_cart_checkout_rounded, size: 16, color: Colors.white),
                      label: const Text("Review & Pay", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddProductWizard,
        backgroundColor: const Color(0xFFE5255C), // Premium hot pink accent FAB matching HR and Inventory screens
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildCatChip(String catName) {
    final bool isSelected = _activeCategory == catName;
    return InkWell(
      onTap: () => setState(() => _activeCategory = catName),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? primaryGreen : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          catName,
          style: TextStyle(
            color: isSelected ? primaryGreen : textSub,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
