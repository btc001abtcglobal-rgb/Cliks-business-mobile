import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../../../dashboard/widgets/app_drawer.dart';

class OrderItem {
  String name;
  String sku;
  String hsn;
  int quantity;
  double price;
  double discount;
  double gst;
  double total;

  OrderItem({
    required this.name,
    this.sku = '',
    this.hsn = '',
    this.quantity = 1,
    this.price = 0.0,
    this.discount = 0.0,
    this.gst = 18.0,
    this.total = 0.0,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      hsn: json['hsn'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      gst: (json['gst'] as num?)?.toDouble() ?? 18.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sku': sku,
      'hsn': hsn,
      'quantity': quantity,
      'price': price,
      'discount': discount,
      'gst': gst,
      'total': total,
    };
  }
}

class SalesOrder {
  final int id;
  final String orderNumber;
  final String customer;
  final String customerPhone;
  final String customerGstin;
  final String billingAddress;
  final String shippingAddress;
  final DateTime date;
  final DateTime? deliveryDate;
  final String status; // Draft, Confirmed, Invoiced, Cancelled
  final double advanceAmount;
  final double shippingCharge;
  final double subtotal;
  final double totalDiscount;
  final double totalTax;
  final double grandTotal;
  final double pendingAmount;
  final String shippingMethod;
  final String trackingNumber;
  final DateTime? dispatchDate;
  final List<OrderItem> items;

  SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customer,
    required this.customerPhone,
    required this.customerGstin,
    required this.billingAddress,
    required this.shippingAddress,
    required this.date,
    this.deliveryDate,
    required this.status,
    required this.advanceAmount,
    required this.shippingCharge,
    required this.subtotal,
    required this.totalDiscount,
    required this.totalTax,
    required this.grandTotal,
    required this.pendingAmount,
    required this.shippingMethod,
    required this.trackingNumber,
    this.dispatchDate,
    required this.items,
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    final List itemsJson = json['items'] ?? [];
    final itemsList = itemsJson
        .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return SalesOrder(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderNumber: json['order_number'] as String? ?? '',
      customer: json['customer'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      customerGstin: json['customer_gstin'] as String? ?? '',
      billingAddress: json['billing_address'] as String? ?? '',
      shippingAddress: json['shipping_address'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      deliveryDate: json['delivery_date'] != null
          ? DateTime.tryParse(json['delivery_date'] as String)
          : null,
      status: json['status'] as String? ?? 'Draft',
      advanceAmount: (json['advance_amount'] as num?)?.toDouble() ?? 0.0,
      shippingCharge: (json['shipping_charge'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      totalDiscount: (json['total_discount'] as num?)?.toDouble() ?? 0.0,
      totalTax: (json['total_tax'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (json['grand_total'] as num?)?.toDouble() ?? 0.0,
      pendingAmount: (json['pending_amount'] as num?)?.toDouble() ?? 0.0,
      shippingMethod: json['shipping_method'] as String? ?? '',
      trackingNumber: json['tracking_number'] as String? ?? '',
      dispatchDate: json['dispatch_date'] != null
          ? DateTime.tryParse(json['dispatch_date'] as String)
          : null,
      items: itemsList,
    );
  }
}

class SalesOrdersScreen extends StatefulWidget {
  const SalesOrdersScreen({super.key});

  @override
  State<SalesOrdersScreen> createState() => _SalesOrdersScreenState();
}

class _SalesOrdersScreenState extends State<SalesOrdersScreen> {
  // --- Beautiful Styling Palette ---
  static const Color primaryOrange = Color(0xFFD97706);
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color infoBlue = Color(0xFF2563EB);
  static const Color accentViolet = Color(0xFF7C3AED);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  // --- State Variables ---
  final List<SalesOrder> _orders = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _statusFilter = 'All Status';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final res = await ApiService().get('/orders');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        if (mounted) {
          setState(() {
            _orders.clear();
            _orders.addAll(list.map((e) => SalesOrder.fromJson(Map<String, dynamic>.from(e))));
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading orders: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  // --- API Action Hooks ---
  Future<void> _deleteOrder(int orderId) async {
    try {
      await ApiService().delete('/orders/$orderId');
      _loadOrders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Sales Order deleted successfully!'),
          backgroundColor: primaryPink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete order: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _convertToInvoice(int orderId) async {
    try {
      await ApiService().post('/orders/$orderId/convert-to-invoice');
      _loadOrders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Successfully converted Sales Order to Tax Invoice!'),
          backgroundColor: accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to convert: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // --- Bottom Sheet Wizard for Create & Edit ---
  void _openOrderWizard(BuildContext parentContext, {SalesOrder? existingOrder}) {
    final formKey = GlobalKey<FormState>();

    // Field Controllers - Clean dynamic fields with NO preloaded mock values
    final customerCtrl = TextEditingController(text: existingOrder?.customer ?? '');
    final phoneCtrl = TextEditingController(text: existingOrder?.customerPhone ?? '');
    final gstinCtrl = TextEditingController(text: existingOrder?.customerGstin ?? '');
    final billingCtrl = TextEditingController(text: existingOrder?.billingAddress ?? '');
    final shippingCtrl = TextEditingController(text: existingOrder?.shippingAddress ?? '');
    final shippingChargeCtrl = TextEditingController(text: existingOrder?.shippingCharge.toString() ?? '0');
    final advanceCtrl = TextEditingController(text: existingOrder?.advanceAmount.toString() ?? '0');
    final shippingMethodCtrl = TextEditingController(text: existingOrder?.shippingMethod ?? 'Courier');
    final trackingCtrl = TextEditingController(text: existingOrder?.trackingNumber ?? '');

    DateTime orderDate = existingOrder?.date ?? DateTime.now();
    DateTime? deliveryDate = existingOrder?.deliveryDate;
    String status = existingOrder?.status ?? 'Draft';

    final List<OrderItem> formItems = existingOrder != null
        ? existingOrder.items.map((i) => OrderItem(
              name: i.name,
              sku: i.sku,
              hsn: i.hsn,
              quantity: i.quantity,
              price: i.price,
              discount: i.discount,
              gst: i.gst,
              total: i.total,
            )).toList()
        : [
            OrderItem(name: '', quantity: 1, price: 0.0, gst: 18.0) // Blank placeholder - zero mock values
          ];

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Recalculate totals dynamically
            double subtotal = 0.0;
            double totalDiscount = 0.0;
            double totalTax = 0.0;

            final double shipCharge = double.tryParse(shippingChargeCtrl.text.trim()) ?? 0.0;
            final double advAmt = double.tryParse(advanceCtrl.text.trim()) ?? 0.0;

            for (var item in formItems) {
              final raw = item.price * item.quantity;
              final discAmount = raw * (item.discount / 100.0);
              final itemTax = (raw - discAmount) * (item.gst / 100.0);
              item.total = raw - discAmount + itemTax;

              subtotal += raw;
              totalDiscount += discAmount;
              totalTax += itemTax;
            }

            final double grandTotal = subtotal - totalDiscount + totalTax + shipCharge;
            final double pendingAmt = grandTotal >= advAmt ? grandTotal - advAmt : 0.0;

            return Container(
              height: MediaQuery.of(context).size.height * 0.90,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 25, offset: Offset(0, -10)),
                ],
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                children: [
                  // Upper Slide bar
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        existingOrder == null ? "Create Sales Order" : "Update Sales Order",
                        style: const TextStyle(
                          color: textMain,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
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
                  const SizedBox(height: 16),

                  // Form & Items Scroll
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Customer details row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    "CUSTOMER NAME *",
                                    customerCtrl,
                                    "e.g. Acme Corp",
                                    validator: (v) => v == null || v.trim().isEmpty ? 'Name required' : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    "PHONE NUMBER",
                                    phoneCtrl,
                                    "e.g. +91 9876543210",
                                    keyboardType: TextInputType.phone,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    "CUSTOMER GSTIN",
                                    gstinCtrl,
                                    "e.g. 27ABCDE1234F1Z5",
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "ORDER DATE *",
                                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                                      ),
                                      const SizedBox(height: 6),
                                      InkWell(
                                        onTap: () async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: orderDate,
                                            firstDate: DateTime(2020),
                                            lastDate: DateTime(2030),
                                            builder: (context, child) {
                                              return Theme(
                                                data: Theme.of(context).copyWith(
                                                  colorScheme: const ColorScheme.light(
                                                    primary: primaryOrange,
                                                    onPrimary: Colors.white,
                                                    onSurface: textMain,
                                                  ),
                                                ),
                                                child: child!,
                                              );
                                            },
                                          );
                                          if (picked != null) {
                                            setModalState(() => orderDate = picked);
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                          decoration: BoxDecoration(
                                            color: bg,
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: Colors.grey.shade200),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _formatDate(orderDate),
                                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textMain),
                                              ),
                                              const Icon(Icons.calendar_today_rounded, size: 14, color: textSub),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "EXPECTED DELIVERY DATE",
                                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                                      ),
                                      const SizedBox(height: 6),
                                      InkWell(
                                        onTap: () async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: deliveryDate ?? DateTime.now().add(const Duration(days: 7)),
                                            firstDate: DateTime(2020),
                                            lastDate: DateTime(2030),
                                            builder: (context, child) {
                                              return Theme(
                                                data: Theme.of(context).copyWith(
                                                  colorScheme: const ColorScheme.light(
                                                    primary: primaryOrange,
                                                    onPrimary: Colors.white,
                                                    onSurface: textMain,
                                                  ),
                                                ),
                                                child: child!,
                                              );
                                            },
                                          );
                                          if (picked != null) {
                                            setModalState(() => deliveryDate = picked);
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                          decoration: BoxDecoration(
                                            color: bg,
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: Colors.grey.shade200),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                deliveryDate != null ? _formatDate(deliveryDate!) : "Select Date",
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: deliveryDate != null ? textMain : textSub),
                                              ),
                                              const Icon(Icons.calendar_today_rounded, size: 14, color: textSub),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField("SHIPPING METHOD", shippingMethodCtrl, "Courier, Road, Air..."),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField("BILLING ADDRESS", billingCtrl, "Client legal address"),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField("SHIPPING ADDRESS", shippingCtrl, "Client delivery address"),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField("TRACKING ID / NUMBER", trackingCtrl, "e.g. TRK98822001"),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "ORDER STATUS",
                                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                        decoration: BoxDecoration(
                                          color: bg,
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(color: Colors.grey.shade200),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButtonFormField<String>(
                                            initialValue: status,
                                            decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                                            style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                                            items: ['Draft', 'Confirmed', 'Completed', 'Cancelled']
                                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                                .toList(),
                                            onChanged: (val) {
                                              if (val != null) {
                                                setModalState(() => status = val);
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    "SHIPPING CHARGE (₹)",
                                    shippingChargeCtrl,
                                    "0",
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => setModalState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    "ADVANCE DEPOSIT PAID (₹)",
                                    advanceCtrl,
                                    "0",
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => setModalState(() {}),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Items Header Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "LINE PRODUCTS & SERVICES",
                                  style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.3),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    setModalState(() {
                                      formItems.add(OrderItem(name: '', quantity: 1, price: 0.0, gst: 18.0));
                                    });
                                  },
                                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16, color: primaryPink),
                                  label: const Text(
                                    "Add Item",
                                    style: TextStyle(color: primaryPink, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Dynamic list of products
                            ...formItems.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final item = entry.value;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withValues(alpha: 0.015), blurRadius: 10, offset: const Offset(0, 4)),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Line Item #${idx + 1}",
                                          style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w800),
                                        ),
                                        if (formItems.length > 1)
                                          IconButton(
                                            onPressed: () {
                                              setModalState(() {
                                                formItems.removeAt(idx);
                                              });
                                            },
                                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    _buildTextField(
                                      "PRODUCT NAME / DESCRIPTION *",
                                      TextEditingController(text: item.name)..selection = TextSelection.collapsed(offset: item.name.length),
                                      "Enter Product details",
                                      onChanged: (val) => item.name = val,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTextField(
                                            "SKU CODE",
                                            TextEditingController(text: item.sku)..selection = TextSelection.collapsed(offset: item.sku.length),
                                            "SKU",
                                            onChanged: (val) => item.sku = val,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _buildTextField(
                                            "HSN CODE",
                                            TextEditingController(text: item.hsn)..selection = TextSelection.collapsed(offset: item.hsn.length),
                                            "HSN",
                                            onChanged: (val) => item.hsn = val,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTextField(
                                            "QTY",
                                            TextEditingController(text: item.quantity.toString())..selection = TextSelection.collapsed(offset: item.quantity.toString().length),
                                            "1",
                                            keyboardType: TextInputType.number,
                                            onChanged: (val) => setModalState(() => item.quantity = int.tryParse(val) ?? 1),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _buildTextField(
                                            "UNIT PRICE (₹)",
                                            TextEditingController(text: item.price.toString())..selection = TextSelection.collapsed(offset: item.price.toString().length),
                                            "0.00",
                                            keyboardType: TextInputType.number,
                                            onChanged: (val) => setModalState(() => item.price = double.tryParse(val) ?? 0.0),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTextField(
                                            "DISCOUNT (%)",
                                            TextEditingController(text: item.discount.toString())..selection = TextSelection.collapsed(offset: item.discount.toString().length),
                                            "0.00",
                                            keyboardType: TextInputType.number,
                                            onChanged: (val) => setModalState(() => item.discount = double.tryParse(val) ?? 0.0),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                "GST RATE (%)",
                                                style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800),
                                              ),
                                              const SizedBox(height: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                decoration: BoxDecoration(
                                                  color: bg,
                                                  borderRadius: BorderRadius.circular(14),
                                                  border: Border.all(color: Colors.grey.shade200),
                                                ),
                                                child: DropdownButtonHideUnderline(
                                                  child: DropdownButtonFormField<double>(
                                                    initialValue: item.gst,
                                                    decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                                                    style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                                                    items: [0.0, 5.0, 12.0, 18.0, 28.0]
                                                        .map((g) => DropdownMenuItem(value: g, child: Text("${g.toInt()}%")))
                                                        .toList(),
                                                    onChanged: (val) {
                                                      if (val != null) {
                                                        setModalState(() => item.gst = val);
                                                      }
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
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        "Total: ${_formatCurrency(item.total)}",
                                        style: const TextStyle(color: accentGreen, fontWeight: FontWeight.w900, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: 16),

                            // Premium Real-Time Totals Panel
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                children: [
                                  _buildSummaryRow("Items Subtotal", subtotal),
                                  const SizedBox(height: 10),
                                  _buildSummaryRow("Total Deductions", totalDiscount, isNegative: true),
                                  const SizedBox(height: 10),
                                  _buildSummaryRow("GST Tax Amount", totalTax),
                                  const SizedBox(height: 10),
                                  _buildSummaryRow("Shipping Charges", shipCharge),
                                  const Divider(height: 24, color: Color(0xFFCBD5E1)),
                                  _buildSummaryRow("Grand Total", grandTotal, isBold: true),
                                  const SizedBox(height: 10),
                                  _buildSummaryRow("Advance Deposits", advAmt, isNegative: true),
                                  const SizedBox(height: 10),
                                  _buildSummaryRow("Net Pending Amount", pendingAmt, isBold: true, customColor: primaryOrange),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Submit Action Button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    final payload = {
                                      'customer': customerCtrl.text.trim(),
                                      'customer_phone': phoneCtrl.text.trim(),
                                      'customer_gstin': gstinCtrl.text.trim(),
                                      'billing_address': billingCtrl.text.trim(),
                                      'shipping_address': shippingCtrl.text.trim(),
                                      'date': orderDate.toIso8601String().split('T')[0],
                                      'delivery_date': deliveryDate?.toIso8601String().split('T')[0],
                                      'status': status,
                                      'advance_amount': advAmt,
                                      'shipping_charge': shipCharge,
                                      'subtotal': subtotal,
                                      'total_discount': totalDiscount,
                                      'total_tax': totalTax,
                                      'grand_total': grandTotal,
                                      'pending_amount': pendingAmt,
                                      'shipping_method': shippingMethodCtrl.text.trim(),
                                      'tracking_number': trackingCtrl.text.trim(),
                                      'items': formItems.map((e) => e.toJson()).toList(),
                                    };

                                    final scaffoldMessenger = ScaffoldMessenger.of(parentContext);
                                    final navigator = Navigator.of(context);

                                    final Future request = existingOrder == null
                                        ? ApiService().post('/orders', body: payload)
                                        : ApiService().put('/orders/${existingOrder.id}', body: payload);

                                    request.then((_) {
                                      _loadOrders();
                                      navigator.pop();
                                      scaffoldMessenger.showSnackBar(
                                        SnackBar(
                                          content: Text(existingOrder == null
                                              ? 'Sales Order logged successfully!'
                                              : 'Sales Order updated successfully!'),
                                          backgroundColor: accentGreen,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      );
                                    }).catchError((e) {
                                      scaffoldMessenger.showSnackBar(
                                        SnackBar(
                                          content: Text('Failed to save order: $e'),
                                          backgroundColor: Colors.redAccent,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    });
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryOrange,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: Text(
                                  existingOrder == null ? "Finalize Sales Order" : "Update Sales Order",
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Modal Helpers ---
  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textMain),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            validator: validator,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, double val,
      {bool isBold = false, bool isNegative = false, Color? customColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isBold ? textMain : textSub,
            fontSize: isBold ? 12 : 11,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.bold,
          ),
        ),
        Text(
          "${isNegative ? '-' : ''}${_formatCurrency(val)}",
          style: TextStyle(
            color: customColor ?? (isBold ? textMain : (isNegative ? Colors.redAccent : textMain)),
            fontSize: isBold ? 13 : 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  // --- Main Layout Widgets ---
  @override
  Widget build(BuildContext context) {
    // Dynamically calculate metrics strictly from loaded orders
    final activeOrders = _orders.where((o) => o.status != 'Cancelled').toList();
    final double totalValuation = activeOrders.fold(0.0, (sum, o) => sum + o.grandTotal);
    final int confirmedCount = _orders.where((o) => o.status == 'Confirmed').length;
    final int pendingCount = _orders.where((o) => o.status == 'Draft' || o.status == 'Confirmed').length;
    final int invoicedCount = _orders.where((o) => o.status == 'Invoiced' || o.status == 'Completed').length;

    // Filter implementation
    final filtered = _orders.where((o) {
      final matchesSearch = _searchQuery.isEmpty ||
          o.customer.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          o.orderNumber.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All Status' || o.status.toLowerCase() == _statusFilter.toLowerCase();

      return matchesSearch && matchesStatus;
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
          "Sales Orders Engine",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        color: primaryOrange,
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: primaryOrange))
                  : CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildMetricsGrid(totalValuation, confirmedCount, pendingCount, invoicedCount),
                              _buildSearchAndFilters(),
                            ],
                          ),
                        ),
                        filtered.isEmpty
                            ? SliverFillRemaining(
                                hasScrollBody: false,
                                child: _buildEmptyState(),
                              )
                            : SliverPadding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, idx) => _buildOrderCard(filtered[idx]),
                                    childCount: filtered.length,
                                  ),
                                ),
                              ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(double valuation, int confirmed, int pending, int invoiced) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio: 1.45,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _buildMetricCard(
            "TOTAL SALES VALUATION",
            _formatCurrency(valuation),
            accentGreen,
            Icons.monetization_on_outlined,
          ),
          _buildMetricCard(
            "CONFIRMED ORDERS",
            "$confirmed Orders",
            infoBlue,
            Icons.check_circle_outline_rounded,
          ),
          _buildMetricCard(
            "PENDING BACKLOG",
            "$pending Orders",
            primaryOrange,
            Icons.pending_actions_rounded,
          ),
          _buildMetricCard(
            "INVOICED / COMPLETED",
            "$invoiced Orders",
            accentViolet,
            Icons.receipt_long_rounded,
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
                  style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.1), shape: BoxShape.circle),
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
                style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -0.5),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(color: themeColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  const Text("LIVE TELEMETRY", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Search row
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textMain),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded, color: textSub, size: 18),
                      hintText: "Search customer, SO number...",
                      hintStyle: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _openOrderWizard(context),
                  icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  label: const Text("New Order", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryOrange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontal capsules scroll
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: ['All Status', 'Draft', 'Confirmed', 'Completed', 'Cancelled']
                  .map((status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(status),
                          selected: _statusFilter == status,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _statusFilter = status);
                            }
                          },
                          labelStyle: TextStyle(
                            color: _statusFilter == status ? Colors.white : textSub,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                          selectedColor: primaryOrange,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: _statusFilter == status ? primaryOrange : Colors.grey.shade200,
                              width: 1,
                            ),
                          ),
                          elevation: 0,
                          pressElevation: 0,
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
              child: Icon(Icons.folder_open_rounded, color: Colors.grey.shade400, size: 48),
            ),
            const SizedBox(height: 16),
            const Text("No Active Sales Orders Found", style: TextStyle(color: textMain, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 6),
            const Text("Create new customer orders to populate your active telemetry dashboard.",
                style: TextStyle(color: textSub, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(SalesOrder order) {
    Color statusColor;
    switch (order.status.toLowerCase()) {
      case 'draft':
        statusColor = textSub;
        break;
      case 'confirmed':
        statusColor = infoBlue;
        break;
      case 'completed':
      case 'invoiced':
        statusColor = accentGreen;
        break;
      case 'cancelled':
        statusColor = primaryPink;
        break;
      default:
        statusColor = primaryOrange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 12, offset: const Offset(0, 4)),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: statusColor, width: 5.5)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upper line
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.orderNumber,
                    style: const TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      order.status.toUpperCase(),
                      style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Customer details
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, color: textSub, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    order.customer,
                    style: const TextStyle(color: textMain, fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Dates
              Row(
                children: [
                  const Icon(Icons.date_range_rounded, color: textSub, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    "Order: ${_formatDate(order.date)}",
                    style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  if (order.deliveryDate != null) ...[
                    const SizedBox(width: 12),
                    const Icon(Icons.local_shipping_outlined, color: textSub, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      "Delivery: ${_formatDate(order.deliveryDate!)}",
                      style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ]
                ],
              ),
              const SizedBox(height: 12),

              // Snippet items count & Grand Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${order.items.length} ${order.items.length == 1 ? 'Item' : 'Items'} Listed",
                    style: const TextStyle(color: textSub, fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _formatCurrency(order.grandTotal),
                    style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const Divider(height: 24, color: Color(0xFFF1F5F9)),

              // Actions layout row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      // Print/Invoice Conversion CTA
                      if (order.status.toLowerCase() != 'invoiced' && order.status.toLowerCase() != 'completed')
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: TextButton.icon(
                            onPressed: () => _convertToInvoice(order.id),
                            icon: const Icon(Icons.receipt_long_rounded, size: 14, color: accentGreen),
                            label: const Text(
                              "Convert Invoice",
                              style: TextStyle(color: accentGreen, fontSize: 11, fontWeight: FontWeight.w900),
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: accentGreen.withValues(alpha: 0.08),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Standard circle controls
                  Row(
                    children: [
                      // Edit circle
                      InkWell(
                        onTap: () => _openOrderWizard(context, existingOrder: order),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                          child: const Icon(Icons.edit_outlined, color: textSub, size: 16),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Delete circle
                      InkWell(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Confirm Deletion", style: TextStyle(fontWeight: FontWeight.w900, color: textMain)),
                              content: Text("Are you sure you want to delete sales order ${order.orderNumber}?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: textSub, fontWeight: FontWeight.bold))),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _deleteOrder(order.id);
                                  },
                                  child: const Text("Delete", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
