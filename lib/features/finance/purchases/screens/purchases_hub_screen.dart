import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/purchases_bloc.dart';
import '../bloc/purchases_event.dart';
import '../bloc/purchases_state.dart';
import '../models/purchase_item.dart';
import '../models/purchase_doc.dart';
import '../widgets/purchases_metrics_grid.dart';
import '../widgets/purchase_document_card_item.dart';

import '../../../dashboard/widgets/app_drawer.dart';

class PurchasesHubScreen extends StatelessWidget {
  const PurchasesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PurchasesBloc()..add(LoadPurchases()),
      child: const PurchasesHubContent(),
    );
  }
}

class PurchasesHubContent extends StatefulWidget {
  const PurchasesHubContent({super.key});

  @override
  State<PurchasesHubContent> createState() => _PurchasesHubContentState();
}

class _PurchasesHubContentState extends State<PurchasesHubContent> {
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color primaryBlue = Color(0xFF2563EB); // Blue PO/Bill CTA
  static const Color primaryPurple = Color(0xFF8B5CF6); // Purple Return CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  String _searchQuery = '';
  String _activeTab = 'Purchase Orders (PO)';
  String _statusFilter = 'All Status';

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

  void _openPurchaseWizard(BuildContext parentContext, int currentCount, {required String type}) {
    final docRef = type == 'PO'
        ? "PO-${9975 + currentCount}"
        : type == 'Bill'
            ? "BILL-${2989 + currentCount}"
            : "RET-${2206 + currentCount}";

    final supplierController = TextEditingController();
    final gstinController = TextEditingController();
    final billingController = TextEditingController();
    final phoneController = TextEditingController();
    final taxModeController = TextEditingController(text: "GST Tax Registered");
    final warehouseController = TextEditingController(text: "Main Godown");
    final returnReasonController = TextEditingController();
    final extraAmountController = TextEditingController(text: "0");

    DateTime purchaseDate = DateTime.now();
    DateTime dueDate = DateTime.now().add(const Duration(days: 30));
    String paymentMode = 'Cash';

    final List<PurchaseItem> formProducts = [
      PurchaseItem(productName: "", sku: "", purchaseCost: 0.0, qty: 1, discountPercent: 0.0, gstPercent: 18.0)
    ];

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            double subtotal = 0.0;
            double totalDiscount = 0.0;
            double totalGst = 0.0;

            for (var prod in formProducts) {
              double itemCost = prod.purchaseCost * prod.qty;
              double discAmt = itemCost * (prod.discountPercent / 100);
              double taxable = itemCost - discAmt;
              double gstAmt = taxable * (prod.gstPercent / 100);

              subtotal += itemCost;
              totalDiscount += discAmt;
              totalGst += gstAmt;
            }

            double grandTotal = subtotal - totalDiscount + totalGst;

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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                type == 'PO'
                                    ? "New Purchase Order (PO)"
                                    : type == 'Bill'
                                        ? "Register New Purchase Bill"
                                        : "Log Purchase Return (Debit Note)",
                                style: const TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Doc Reference: $docRef",
                                style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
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

                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("  SUPPLIER METADATA", style: TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text("Supplier Name", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                              const SizedBox(height: 4),
                                              TextFormField(
                                                controller: supplierController,
                                                style: const TextStyle(fontSize: 12, color: textMain, fontWeight: FontWeight.bold),
                                                decoration: const InputDecoration(isDense: true, border: InputBorder.none),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text("GSTIN Number", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                              const SizedBox(height: 4),
                                              TextFormField(
                                                controller: gstinController,
                                                style: const TextStyle(fontSize: 12, color: textMain, fontWeight: FontWeight.bold),
                                                decoration: const InputDecoration(isDense: true, border: InputBorder.none),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text("Billing Address", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                              const SizedBox(height: 4),
                                              TextFormField(
                                                controller: billingController,
                                                style: const TextStyle(fontSize: 12, color: textMain, fontWeight: FontWeight.bold),
                                                decoration: const InputDecoration(isDense: true, border: InputBorder.none),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text("Contact Phone", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                              const SizedBox(height: 4),
                                              TextFormField(
                                                controller: phoneController,
                                                style: const TextStyle(fontSize: 12, color: textMain, fontWeight: FontWeight.bold),
                                                decoration: const InputDecoration(isDense: true, border: InputBorder.none),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("Tax Mode", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 6),
                                        Container(
                                          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: TextFormField(
                                            controller: taxModeController,
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                            decoration: const InputDecoration(border: InputBorder.none),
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
                                        const Text("Target Warehouse", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 6),
                                        Container(
                                          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: TextFormField(
                                            controller: warehouseController,
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                            decoration: const InputDecoration(border: InputBorder.none),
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
                                        const Text("Purchase Date", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 6),
                                        InkWell(
                                          onTap: () async {
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: purchaseDate,
                                              firstDate: DateTime(2025),
                                              lastDate: DateTime(2030),
                                            );
                                            if (picked != null) setModalState(() => purchaseDate = picked);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                                            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(_formatDate(purchaseDate), style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold)),
                                                const Icon(Icons.calendar_today_rounded, size: 12, color: textSub),
                                              ],
                                            ),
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
                                        const Text("Due Date", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 6),
                                        InkWell(
                                          onTap: () async {
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: dueDate,
                                              firstDate: DateTime(2025),
                                              lastDate: DateTime(2030),
                                            );
                                            if (picked != null) setModalState(() => dueDate = picked);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                                            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(_formatDate(dueDate), style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold)),
                                                const Icon(Icons.calendar_today_rounded, size: 12, color: textSub),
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

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("ITEMIZED PRODUCTS", style: TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900)),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      setModalState(() {
                                        formProducts.add(
                                          PurchaseItem(productName: "", sku: "", purchaseCost: 0.0, qty: 1, discountPercent: 0.0, gstPercent: 18.0)
                                        );
                                      });
                                    },
                                    icon: const Icon(Icons.add_rounded, size: 14, color: Colors.white),
                                    label: const Text("Add Row", style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF064E3B),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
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
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.productName,
                                              style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(hintText: "Product Name", isDense: true, border: InputBorder.none),
                                              onChanged: (val) => item.productName = val,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {
                                              if (formProducts.length > 1) {
                                                setModalState(() {
                                                  formProducts.removeAt(idx);
                                                });
                                              }
                                            },
                                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 16),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.sku,
                                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "SKU", isDense: true, border: InputBorder.none),
                                              onChanged: (val) => item.sku = val,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.purchaseCost.toString(),
                                              keyboardType: TextInputType.number,
                                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "Cost (₹)", isDense: true, border: InputBorder.none),
                                              onChanged: (val) {
                                                final p = double.tryParse(val) ?? 0.0;
                                                setModalState(() => item.purchaseCost = p);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          SizedBox(
                                            width: 35,
                                            child: TextFormField(
                                              initialValue: item.qty.toString(),
                                              keyboardType: TextInputType.number,
                                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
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
                                              initialValue: item.discountPercent.toString(),
                                              keyboardType: TextInputType.number,
                                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "Disc %", isDense: true, border: InputBorder.none),
                                              onChanged: (val) {
                                                final d = double.tryParse(val) ?? 0.0;
                                                setModalState(() => item.discountPercent = d);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: TextFormField(
                                              initialValue: item.gstPercent.toString(),
                                              keyboardType: TextInputType.number,
                                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                              decoration: const InputDecoration(labelText: "GST %", isDense: true, border: InputBorder.none),
                                              onChanged: (val) {
                                                final g = double.tryParse(val) ?? 18.0;
                                                setModalState(() => item.gstPercent = g);
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              const SizedBox(height: 16),

                              if (type == 'Return') ...[
                                const Text("Reason for Return", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 6),
                                Container(
                                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  child: TextFormField(
                                    controller: returnReasonController,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(border: InputBorder.none),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("PAYMENT MODE", style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.w900)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: ['Cash', 'UPI', 'Bank', 'Credit'].map((mode) {
                                      final isSel = paymentMode == mode;
                                      return Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 3),
                                          child: InkWell(
                                            onTap: () => setModalState(() => paymentMode = mode),
                                            child: Container(
                                              alignment: Alignment.center,
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                              decoration: BoxDecoration(
                                                color: isSel ? const Color(0xFF1B6B3A) : Colors.white,
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: isSel ? const Color(0xFF1B6B3A) : const Color(0xFFE2E8F0)),
                                              ),
                                              child: Text(
                                                mode,
                                                style: TextStyle(
                                                  color: isSel ? Colors.white : textMain,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    type == 'PO'
                                        ? "Advance Payment Amount (₹)"
                                        : type == 'Bill'
                                            ? "Paid Amount (₹)"
                                            : "Adjustment Offset (₹)",
                                    style: const TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    child: TextFormField(
                                      controller: extraAmountController,
                                      keyboardType: TextInputType.number,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      decoration: const InputDecoration(border: InputBorder.none),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _buildTotalRow("Subtotal:", _formatCurrency(subtotal)),
                                        const SizedBox(height: 6),
                                        _buildTotalRow("Total Discount:", "-${_formatCurrency(totalDiscount)}"),
                                        const SizedBox(height: 6),
                                        _buildTotalRow("Input Tax (GST):", _formatCurrency(totalGst)),
                                        const Divider(height: 16),
                                        _buildTotalRow("Grand Total Due:", _formatCurrency(grandTotal), highlight: true),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final double extra = double.tryParse(extraAmountController.text) ?? 0.0;
                              final newDoc = PurchaseDoc(
                                id: docRef,
                                supplierName: supplierController.text.trim(),
                                gstin: gstinController.text.trim(),
                                billingAddress: billingController.text.trim(),
                                phone: phoneController.text.trim(),
                                taxMode: taxModeController.text.trim(),
                                purchaseDate: purchaseDate,
                                dueDate: dueDate,
                                warehouse: warehouseController.text.trim(),
                                items: formProducts,
                                paymentMode: paymentMode,
                                extraAmount: extra,
                                docType: type,
                                status: "Completed",
                                grandTotal: grandTotal,
                              );

                              parentContext.read<PurchasesBloc>().add(AddPurchaseDoc(newDoc));

                              Navigator.pop(context);

                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Text('Successfully registered ${newDoc.id}!'),
                                  backgroundColor: const Color(0xFF1B6B3A),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF064E3B),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: Text(
                            type == 'PO'
                                ? "Complete Purchase Order"
                                : type == 'Bill'
                                    ? "Complete Purchase Bill"
                                    : "Complete Return Document",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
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

  Widget _buildTotalRow(String label, String val, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: highlight ? textMain : textSub,
            fontSize: highlight ? 11 : 9,
            fontWeight: highlight ? FontWeight.w900 : FontWeight.bold,
          ),
        ),
        Text(
          val,
          style: TextStyle(
            color: highlight ? const Color(0xFF10B981) : textMain,
            fontSize: highlight ? 13 : 10,
            fontWeight: highlight ? FontWeight.w900 : FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showPurchaseSelectionSheet(BuildContext parentContext, int count) {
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
                "Create Purchase Document",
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
                        _openPurchaseWizard(parentContext, count, type: 'PO');
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: primaryPink.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryPink.withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(color: primaryPink, shape: BoxShape.circle),
                              child: const Icon(Icons.shopping_cart_rounded, color: Colors.white, size: 20),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Purchase Order",
                              style: TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              "New PO Document",
                              style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _openPurchaseWizard(parentContext, count, type: 'Bill');
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: primaryBlue.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryBlue.withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(color: primaryBlue, shape: BoxShape.circle),
                              child: const Icon(Icons.description_outlined, color: Colors.white, size: 20),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Purchase Bill",
                              style: TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              "New Bill Invoice",
                              style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _openPurchaseWizard(parentContext, count, type: 'Return');
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: primaryPurple.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryPurple.withValues(alpha: 0.2), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(color: primaryPurple, shape: BoxShape.circle),
                              child: const Icon(Icons.sync_rounded, color: Colors.white, size: 20),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Debit Note",
                              style: TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              "Purchase Return",
                              style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.bold),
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
          "Purchase Invoices",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      floatingActionButton: BlocBuilder<PurchasesBloc, PurchasesState>(
        builder: (context, state) {
          int count = 0;
          if (state is PurchasesLoaded) {
            count = state.documents.length;
          }
          return FloatingActionButton(
            onPressed: () => _showPurchaseSelectionSheet(context, count),
            backgroundColor: primaryPink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          );
        },
      ),
      body: BlocBuilder<PurchasesBloc, PurchasesState>(
        builder: (context, state) {
          if (state is PurchasesLoading) {
            return const Center(child: CircularProgressIndicator(color: primaryPink));
          } else if (state is PurchasesError) {
            return Center(child: Text('Error loading procurement: ${state.message}'));
          } else if (state is PurchasesLoaded) {
            final list = state.documents;

            final double outwardProcurementCost = list.where((d) => d.docType == 'PO' || d.docType == 'Bill').fold(0.0, (sum, d) => sum + d.grandTotal);
            final activePoCycles = list.where((d) => d.docType == 'PO' && d.status == 'Pending').length;
            final double inputTaxCredit = list.where((d) => d.docType == 'Bill').fold(0.0, (sum, d) => sum + (d.grandTotal * 0.18));
            final double refundAdjustments = list.where((d) => d.docType == 'Return').fold(0.0, (sum, d) => sum + d.grandTotal);

            final filteredDocs = list.where((d) {
              final matchesQuery = _searchQuery.isEmpty ||
                  d.supplierName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  d.id.toLowerCase().contains(_searchQuery.toLowerCase());

              final matchesStatus = _statusFilter == 'All Status' || d.status.toLowerCase() == _statusFilter.toLowerCase();

              final matchesCategory =
                  (_activeTab == 'Purchase Orders (PO)' && d.docType == 'PO') ||
                  (_activeTab == 'Purchase Bills & Invoices' && d.docType == 'Bill') ||
                  (_activeTab == 'Returns (Debit Notes)' && d.docType == 'Return');

              return matchesQuery && matchesStatus && matchesCategory;
            }).toList();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  PurchasesMetricsGrid(
                    outwardCost: outwardProcurementCost,
                    activePo: activePoCycles,
                    inputTax: inputTaxCredit,
                    refunds: refundAdjustments,
                  ),
                  _buildSearchFilterSection(),
                  _buildDocumentsList(context, filteredDocs),
                  const SizedBox(height: 120),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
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
            child: Row(
              children: [
                _buildCapsuleTab('Purchase Orders (PO)'),
                const SizedBox(width: 8),
                _buildCapsuleTab('Purchase Bills & Invoices'),
                const SizedBox(width: 8),
                _buildCapsuleTab('Returns (Debit Notes)'),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
                      hintText: "Search suppliers or numbers...",
                      hintStyle: TextStyle(color: textSub, fontSize: 11),
                      border: InputBorder.none,
                      icon: Icon(Icons.search_rounded, color: textSub, size: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _statusFilter,
                    style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: textSub, size: 16),
                    items: ['All Status', 'Completed', 'Pending', 'Draft'].map((status) {
                      return DropdownMenuItem<String>(value: status, child: Text(status));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _statusFilter = val;
                        });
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
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryPink : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? primaryPink : const Color(0xFFE2E8F0), width: 1.5),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryPink.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentsList(BuildContext context, List<PurchaseDoc> docs) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "COMPLIANCE PROCUREMENT JOURNAL",
            style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          if (docs.isEmpty)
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
                  Text("No procurement records logged yet.", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Tap New PO or New Purchase Bill above.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...docs.map((d) => PurchaseDocumentCardItem(
                  document: d,
                  onDelete: () {
                    context.read<PurchasesBloc>().add(DeletePurchaseDoc(d.id));
                  },
                )),
        ],
      ),
    );
  }
}
