import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import '../../../dashboard/widgets/app_drawer.dart';

class ReturnProductItem {
  String itemName;
  String batchNo;
  String serialNo;
  int qty;
  double costPrice;

  ReturnProductItem({
    required this.itemName,
    required this.batchNo,
    required this.serialNo,
    required this.qty,
    required this.costPrice,
  });

  factory ReturnProductItem.fromJson(Map<String, dynamic> json) {
    return ReturnProductItem(
      itemName: json['product_name'] as String? ?? '',
      batchNo: json['batch_number'] as String? ?? '',
      serialNo: json['serial_number'] as String? ?? '',
      qty: (json['return_quantity'] as num?)?.toInt() ?? 1,
      costPrice: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_name': itemName,
      'batch_number': batchNo,
      'serial_number': serialNo,
      'return_quantity': qty,
      'price': costPrice,
      'total': costPrice * qty,
    };
  }
}

class SalesReturn {
  final String returnRef;
  final String originalInv;
  final String customerName;
  final DateTime returnDate;
  final String refundMode;
  final String reason;
  final String warehouse;
  final List<ReturnProductItem> products;
  final double grandTotal;
  final String status; // Pending, Approved, Draft
  final bool isCustomer; // True for Customer Sales Return, False for Supplier Purchase Return

  SalesReturn({
    required this.returnRef,
    required this.originalInv,
    required this.customerName,
    required this.returnDate,
    required this.refundMode,
    required this.reason,
    required this.warehouse,
    required this.products,
    required this.grandTotal,
    required this.status,
    required this.isCustomer,
  });

  factory SalesReturn.fromJson(Map<String, dynamic> json) {
    final List itemsJson = json['items'] ?? [];
    final products = itemsJson
        .map((e) => ReturnProductItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return SalesReturn(
      returnRef: json['return_number'] as String? ?? '',
      originalInv: (json['invoice_id'] ?? json['purchase_id'])?.toString() ?? '',
      customerName: (json['customer_name'] ?? json['supplier_name']) as String? ?? '',
      returnDate: DateTime.tryParse(json['return_date'] as String? ?? '') ?? DateTime.now(),
      refundMode: json['refund_mode'] as String? ?? 'Cash',
      reason: json['reason_code'] as String? ?? '',
      warehouse: json['warehouse_id'] as String? ?? 'Main Godown',
      products: products,
      grandTotal: (json['refund_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Pending',
      isCustomer: json['return_type'] == 'sales',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'return_number': returnRef,
      'return_type': isCustomer ? 'sales' : 'purchase',
      'return_date': returnDate.toIso8601String(),
      'status': status,
      'invoice_id': isCustomer ? originalInv : null,
      'purchase_id': isCustomer ? null : originalInv,
      'customer_name': isCustomer ? customerName : null,
      'supplier_name': isCustomer ? null : customerName,
      'refund_amount': grandTotal,
      'refund_mode': refundMode,
      'reason_code': reason,
      'warehouse_id': warehouse,
      'items': products.map((e) => e.toJson()).toList(),
    };
  }
}

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  // --- Beautiful Design Tokens ---
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color tabMagenta = Color(0xFFDB2777);
  static const Color darkEmerald = Color(0xFF0D9488);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  // --- State Variables ---
  final List<SalesReturn> _returns = [];
  String _searchQuery = '';
  String _activeTab = 'Sales Returns (Customers)'; 
  String _statusFilter = 'All Status';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiService().get('/returns');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        setState(() {
          _returns.clear();
          _returns.addAll(
            list.map((e) => SalesReturn.fromJson(Map<String, dynamic>.from(e))),
          );
        });
      }
    } catch (e) {
      debugPrint("Error loading returns: $e");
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

  // --- "Log Return Document" Drawer Form (Unified for Customer & Supplier returns - ZERO Mock Data) ---
  void _openReturnWizard(BuildContext parentContext, {required bool isCustomer}) {
    final docRef = isCustomer ? "SRN-${8779 + _returns.length}" : "PRN-${6945 + _returns.length}";
    final originalDocController = TextEditingController(); // Clear preloaded mock IDs
    final nameController = TextEditingController();        // Clear preloaded mock names
    final reasonController = TextEditingController();      // Clear preloaded mock reasons
    final warehouseController = TextEditingController(text: "Main Godown");

    DateTime returnDate = DateTime.now();
    String refundMode = 'Cash';

    final List<ReturnProductItem> formProducts = [
      ReturnProductItem(
        itemName: '',
        batchNo: '',
        serialNo: '',
        qty: 1,
        costPrice: 0.0,
      ), // Dynamic empty template
    ];

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            double grandTotal = 0.0;
            for (var prod in formProducts) {
              grandTotal += prod.costPrice * prod.qty;
            }

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.90,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 25, offset: Offset(0, -8)),
                  ],
                ),
                child: Column(
                  children: [
                    // Top Drag Indicator
                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2.5)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Header Row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isCustomer ? "Log Sales Return" : "Log Purchase Return",
                                  style: const TextStyle(color: textMain, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isCustomer ? "Customer Credit Note • $docRef" : "Supplier Debit Note • $docRef",
                                  style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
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
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),

                    // Scrollable form contents
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildInputField(
                                      label: isCustomer ? "ORIGINAL INVOICE ID *" : "ORIGINAL BILL ID *",
                                      child: TextFormField(
                                        controller: originalDocController,
                                        validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                                        decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 12), hintText: "e.g. INV-1001"),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildInputField(
                                      label: isCustomer ? "CUSTOMER NAME *" : "SUPPLIER NAME *",
                                      child: TextFormField(
                                        controller: nameController,
                                        validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                                        decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 12), hintText: "e.g. Rajesh Kumar"),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildInputField(
                                      label: "RETURN DATE",
                                      child: InkWell(
                                        onTap: () async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: returnDate,
                                            firstDate: DateTime(2025),
                                            lastDate: DateTime(2030),
                                            builder: (context, child) {
                                              return Theme(
                                                data: Theme.of(context).copyWith(
                                                  colorScheme: const ColorScheme.light(
                                                    primary: primaryPink,
                                                    onPrimary: Colors.white,
                                                    onSurface: textMain,
                                                  ),
                                                ),
                                                child: child!,
                                              );
                                            },
                                          );
                                          if (picked != null) {
                                            setModalState(() => returnDate = picked);
                                          }
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _formatDate(returnDate),
                                                style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                                              ),
                                              const Icon(Icons.calendar_today_rounded, size: 14, color: textSub),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildInputField(
                                      label: "REFUND MODE",
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButtonFormField<String>(
                                          initialValue: refundMode,
                                          decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                                          style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                                          items: ['Cash', 'Bank', 'UPI', 'Credit Note']
                                              .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                                              .toList(),
                                          onChanged: (val) {
                                            if (val != null) {
                                              setModalState(() => refundMode = val);
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildInputField(
                                      label: "REASON FOR RETURN",
                                      child: TextFormField(
                                        controller: reasonController,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                                        decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 12), hintText: "e.g. Defective stock"),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildInputField(
                                      label: "RETURN WAREHOUSE",
                                      child: TextFormField(
                                        controller: warehouseController,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                                        decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 12)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "RETURN PRODUCTS LIST",
                                    style: TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      setModalState(() {
                                        formProducts.add(
                                          ReturnProductItem(
                                            itemName: '',
                                            batchNo: '',
                                            serialNo: '',
                                            qty: 1,
                                            costPrice: 0.0,
                                          ),
                                        );
                                      });
                                    },
                                    icon: const Icon(Icons.add_rounded, size: 14, color: Colors.white),
                                    label: const Text("Add Product", style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w900)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: darkEmerald,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              ...formProducts.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final item = entry.value;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.itemName,
                                              style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(hintText: "Enter Item Name...", isDense: true, border: InputBorder.none),
                                              onChanged: (val) => item.itemName = val,
                                            ),
                                          ),
                                          Text(
                                            _formatCurrency(item.costPrice * item.qty),
                                            style: const TextStyle(color: darkEmerald, fontSize: 13, fontWeight: FontWeight.w900),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            onPressed: () {
                                              if (formProducts.length > 1) {
                                                setModalState(() {
                                                  formProducts.removeAt(idx);
                                                });
                                              }
                                            },
                                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 12, color: Color(0xFFF1F5F9)),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.batchNo,
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "Batch No", isDense: true, border: InputBorder.none),
                                              onChanged: (val) => item.batchNo = val,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.serialNo,
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "Serial No", isDense: true, border: InputBorder.none),
                                              onChanged: (val) => item.serialNo = val,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          SizedBox(
                                            width: 35,
                                            child: TextFormField(
                                              initialValue: item.qty.toString(),
                                              keyboardType: TextInputType.number,
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "Qty", isDense: true, border: InputBorder.none),
                                              onChanged: (val) {
                                                final q = int.tryParse(val) ?? 1;
                                                setModalState(() => item.qty = q);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.costPrice.toString(),
                                              keyboardType: TextInputType.number,
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "Price (₹)", isDense: true, border: InputBorder.none),
                                              onChanged: (val) {
                                                final p = double.tryParse(val) ?? 0.0;
                                                setModalState(() => item.costPrice = p);
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              const SizedBox(height: 20),

                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Grand Total Refund Value:",
                                      style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                                    ),
                                    Text(
                                      _formatCurrency(grandTotal),
                                      style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Actions submission row
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final newReturn = SalesReturn(
                                returnRef: docRef,
                                originalInv: originalDocController.text.trim(),
                                customerName: nameController.text.trim(),
                                returnDate: returnDate,
                                refundMode: refundMode,
                                reason: reasonController.text.trim(),
                                warehouse: warehouseController.text.trim(),
                                products: formProducts,
                                grandTotal: grandTotal,
                                status: "Pending",
                                isCustomer: isCustomer,
                              );

                              try {
                                final res = await ApiService().post('/returns', body: newReturn.toJson());
                                if (res is Map && res['success'] == true) {
                                  _loadData();

                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(parentContext).showSnackBar(
                                      SnackBar(
                                        content: Text('Successfully logged Return Document ${newReturn.returnRef}!'),
                                        backgroundColor: darkEmerald,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    );
                                  }
                                }
                              } catch (e) {
                                debugPrint("Error creating return: $e");
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isCustomer ? primaryPink : primaryBlue,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text("Complete Return Document", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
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

  void _showReturnSelectionSheet(BuildContext parentContext) {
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
                "Create New Return Document",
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
                        _openReturnWizard(parentContext, isCustomer: true);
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
                              child: const Icon(Icons.assignment_return_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Customer Return",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Sales Credit Note",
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
                        _openReturnWizard(parentContext, isCustomer: false);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: primaryBlue.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryBlue.withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(color: primaryBlue, shape: BoxShape.circle),
                              child: const Icon(Icons.assignment_turned_in_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Supplier Return",
                              style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Purchase Debit Note",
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
    final double customerRefundsTotal = _returns
        .where((r) => r.isCustomer)
        .fold(0.0, (sum, r) => sum + r.grandTotal);
    final double recoveredSuppliersTotal = _returns
        .where((r) => !r.isCustomer)
        .fold(0.0, (sum, r) => sum + r.grandTotal);
    final pendingInspections = _returns.where((r) => r.status == 'Pending').length;

    final filteredReturns = _returns.where((r) {
      final matchesQuery = _searchQuery.isEmpty ||
          r.customerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.returnRef.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.originalInv.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All Status' ||
          r.status.toLowerCase() == _statusFilter.toLowerCase();

      final matchesCategory = (_activeTab == 'Sales Returns (Customers)' && r.isCustomer) ||
          (_activeTab == 'Purchase Returns (Suppliers)' && !r.isCustomer);

      return matchesQuery && matchesStatus && matchesCategory;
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
          "Returns",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReturnSelectionSheet(context),
        backgroundColor: primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildMetricsGrid(customerRefundsTotal, recoveredSuppliersTotal, pendingInspections),
            _buildSearchFilterSection(),
            _buildReturnsList(filteredReturns),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  // --- Beautiful 2x2 Grid of Metrics Cards ---
  Widget _buildMetricsGrid(double customerRefunds, double supplierRecoveries, int pendingCount) {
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
            "CUSTOMER REFUNDS",
            _formatCurrency(customerRefunds),
            primaryPink,
            Icons.call_received_rounded,
          ),
          _buildMetricCard(
            "SUPPLIER DEBITS",
            _formatCurrency(supplierRecoveries),
            primaryBlue,
            Icons.sync_rounded,
          ),
          _buildMetricCard(
            "PENDING AUDITS",
            pendingCount.toString(),
            Colors.amber.shade700,
            Icons.shield_outlined,
          ),
          _buildMetricCard(
            "STOCK INVENTORY",
            "Automatic",
            darkEmerald,
            Icons.analytics_outlined,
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

  Widget _buildSearchFilterSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildCapsuleTab('Sales Returns (Customers)'),
                const SizedBox(width: 8),
                _buildCapsuleTab('Purchase Returns (Suppliers)'),
                const SizedBox(width: 8),
                _buildCapsuleTab('Warranty & Replacement Claims'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: const TextStyle(fontSize: 13, color: textMain, fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      hintText: "Search customer, document ref...",
                      hintStyle: TextStyle(color: textSub, fontSize: 13),
                      border: InputBorder.none,
                      icon: Icon(Icons.search_rounded, color: textSub, size: 20),
                      contentPadding: EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _statusFilter,
                    style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w600),
                    items: ['All Status', 'Pending', 'Approved', 'Draft'].map((status) {
                      return DropdownMenuItem<String>(value: status, child: Text(status));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _statusFilter = val);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCapsuleTab(String label) {
    final isSelected = _activeTab == label;
    return InkWell(
      onTap: () => setState(() => _activeTab = label),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? tabMagenta.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? tabMagenta : Colors.grey.shade200),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? tabMagenta : textSub,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildReturnsList(List<SalesReturn> returns) {
    if (_activeTab == 'Warranty & Replacement Claims') {
      return Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: tabMagenta.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: const Icon(Icons.gavel_rounded, color: tabMagenta, size: 36),
            ),
            const SizedBox(height: 16),
            const Text(
              "Warranty & Claims",
              style: TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              "Distributor RMA pipelines compiled dynamically in ledger.",
              textAlign: TextAlign.center,
              style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "COMPLIANCE RETURNS JOURNAL",
            style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          if (returns.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: const Column(
                children: [
                  Icon(Icons.assignment_return_outlined, color: tabMagenta, size: 36),
                  SizedBox(height: 16),
                  Text("No returns logged yet.", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            ...returns.map((ret) => _buildReturnCardItem(ret)),
        ],
      ),
    );
  }

  Widget _buildReturnCardItem(SalesReturn ret) {
    Color tagColor;
    Color tagBg;

    switch (ret.status.toLowerCase()) {
      case 'approved':
        tagColor = const Color(0xFF10B981);
        tagBg = const Color(0xFFECFDF5);
        break;
      case 'pending':
        tagColor = Colors.amber.shade700;
        tagBg = const Color(0xFFFFFBEB);
        break;
      default:
        tagColor = Colors.grey.shade700;
        tagBg = Colors.grey.shade100;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: tagColor.withValues(alpha: 0.08), shape: BoxShape.circle),
                    child: Icon(Icons.assignment_return_rounded, color: tagColor, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    ret.returnRef,
                    style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  ret.status.toUpperCase(),
                  style: TextStyle(color: tagColor, fontSize: 9, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ret.isCustomer ? "CUSTOMER" : "SUPPLIER",
                    style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    ret.customerName,
                    style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    "REFUND VALUE",
                    style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _formatCurrency(ret.grandTotal),
                    style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFF1F5F9)),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.description_outlined, size: 14, color: textSub),
                  const SizedBox(width: 6),
                  Text(
                    "${ret.isCustomer ? 'Inv' : 'Bill'}: ${ret.originalInv}",
                    style: const TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildMiniActionIcon(Icons.print_rounded, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Sent print job for ${ret.returnRef} to device.'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  }),
                  _buildMiniActionIcon(Icons.delete_outline_rounded, () {
                    setState(() {
                      _returns.remove(ret);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Removed ${ret.returnRef} from session list.'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniActionIcon(IconData icon, VoidCallback tap) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, size: 14, color: textSub),
        ),
      ),
    );
  }

  Widget _buildInputField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: child,
        ),
      ],
    );
  }
}
