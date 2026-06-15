import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/sales_bloc.dart';
import '../bloc/sales_event.dart';
import '../bloc/sales_state.dart';
import '../models/invoice_item.dart';
import '../models/sales_invoice.dart';
import '../widgets/choose_template_sheet.dart';
import '../../../dashboard/widgets/app_drawer.dart';
import '../../../../core/services/api_service.dart';

class SalesInvoiceScreen extends StatelessWidget {
  const SalesInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SalesBloc()..add(LoadSalesInvoices()),
      child: const SalesInvoiceContent(),
    );
  }
}

class SalesInvoiceContent extends StatefulWidget {
  const SalesInvoiceContent({super.key});

  @override
  State<SalesInvoiceContent> createState() => _SalesInvoiceContentState();
}

class _SalesInvoiceContentState extends State<SalesInvoiceContent> {
  // --- Premium Design Tokens ---
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color accentGreen = Color(0xFF1B6B3A);
  static const Color accentBlue = Color(0xFF2563EB);
  static const Color accentOrange = Color(0xFFD97706);
  static const Color bg = Color(0xFFF8FAFC); // Modern light slate bg
  static const Color textMain = Color(0xFF0F172A); // Dark slate
  static const Color textSub = Color(0xFF64748B); // Cool gray

  String _searchQuery = '';
  String _statusFilter = 'All Status';
  List<Map<String, dynamic>> _bankAccounts = [];

  @override
  void initState() {
    super.initState();
    _loadBankAccounts();
  }

  Future<void> _loadBankAccounts() async {
    try {
      final res = await ApiService().get('/accounting/bank-accounts');
      if (res is Map && res['success'] == true && res['data'] is List) {
        setState(() {
          _bankAccounts = List<Map<String, dynamic>>.from(res['data']);
        });
      }
    } catch (e) {
      // ignore
    }
  }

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

  void _openChooseTemplateSheet(BuildContext parentContext, String activeTemplate) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ChooseTemplateSheet(
          initialTemplate: activeTemplate,
          onTemplateSelected: (newTemplate) {
            parentContext.read<SalesBloc>().add(ChangeActiveTemplate(newTemplate));
            ScaffoldMessenger.of(parentContext).showSnackBar(
              SnackBar(
                content: Text('Activated "$newTemplate" template successfully!'),
                backgroundColor: accentGreen,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          },
        );
      },
    );
  }

  void _openNewInvoiceWizard(BuildContext parentContext, int count) {
    final clientNameController = TextEditingController();
    final clientEmailController = TextEditingController();
    final clientGstinController = TextEditingController();
    final billingAddressController = TextEditingController();
    final shippingAddressController = TextEditingController();
    final loyaltyController = TextEditingController();
    final paidAmountController = TextEditingController();
    final cardNumberController = TextEditingController();
    final cardExpiryController = TextEditingController();
    final cardCvvController = TextEditingController();
    final cardHolderController = TextEditingController();

    String? selectedBankAccountId;
    String invoiceType = 'GST';
    String paymentMode = 'Cash';
    DateTime selectedDate = DateTime.now();

    final List<InvoiceItem> formItems = [
      InvoiceItem(description: "Services Rendered", hsn: "998311", qty: 1, unit: "Pcs", price: 0.0, discountPercent: 0.0, gstPercent: 18.0)
    ];

    bool livePreviewMode = false;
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

            for (var item in formItems) {
              final raw = item.price * item.qty;
              final disc = raw * (item.discountPercent / 100.0);
              final taxed = (raw - disc) * (item.gstPercent / 100.0);
              subtotal += raw;
              totalDiscount += disc;
              totalGst += taxed;
            }

            final double redeemedAmt = (double.tryParse(loyaltyController.text.trim()) ?? 0.0) / 100.0;
            final totalAmount = (subtotal - totalDiscount + totalGst - redeemedAmt).clamp(0.0, double.infinity);
            final double paidVal = double.tryParse(paidAmountController.text.trim()) ?? 0.0;
            final double dueVal = (totalAmount - paidVal).clamp(0.0, totalAmount);
            
            String calculatedStatus;
            if (paidVal == 0.0) {
              calculatedStatus = 'Unpaid';
            } else if (paidVal < totalAmount) {
              calculatedStatus = 'Partially Paid';
            } else {
              calculatedStatus = 'Paid';
            }

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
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
              child: Column(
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
                        "New Invoice",
                        style: TextStyle(color: textMain, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              setModalState(() {
                                livePreviewMode = !livePreviewMode;
                              });
                            },
                            icon: Icon(
                              livePreviewMode ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              size: 16,
                              color: primaryPink,
                            ),
                            label: Text(
                              livePreviewMode ? "Hide Preview" : "Preview Live",
                              style: const TextStyle(color: primaryPink, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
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
                    ],
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInputField(
                                    label: "INVOICE #",
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      child: Text(
                                        "INV-${300000 + count + 23726}",
                                        style: const TextStyle(color: primaryPink, fontSize: 14, fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInputField(
                                    label: "TYPE",
                                    child: DropdownButtonFormField<String>(
                                      initialValue: invoiceType,
                                      decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                      style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                      items: ['GST', 'Non-GST', 'Export'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => invoiceType = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            _buildInputField(
                              label: "STATUS (AUTO)",
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  calculatedStatus,
                                  style: TextStyle(
                                    color: calculatedStatus == 'Paid' 
                                        ? accentGreen 
                                        : (calculatedStatus == 'Partially Paid' ? Colors.orange : Colors.red),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildInputField(
                                    label: "CLIENT NAME",
                                    child: TextFormField(
                                      controller: clientNameController,
                                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "e.g. BTC Client", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInputField(
                                    label: "CLIENT EMAIL",
                                    child: TextFormField(
                                      controller: clientEmailController,
                                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "client@mail.com", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            _buildInputField(
                              label: "CLIENT GSTIN (OPTIONAL)",
                              child: TextFormField(
                                controller: clientGstinController,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                decoration: const InputDecoration(border: InputBorder.none, hintText: "27AAAAA0000A1Z5", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                              ),
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildInputField(
                                    label: "BILLING ADDRESS",
                                    child: TextFormField(
                                      controller: billingAddressController,
                                      maxLines: 2,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "Enter billing address", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInputField(
                                    label: "SHIPPING ADDRESS",
                                    child: TextFormField(
                                      controller: shippingAddressController,
                                      maxLines: 2,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "Same as billing", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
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
                                  "Invoice Items",
                                  style: TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w800),
                                ),
                                Row(
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        setModalState(() {
                                          formItems.add(
                                            InvoiceItem(description: "New Service/Product", hsn: "998311", qty: 1, unit: "Pcs", price: 1000.0, discountPercent: 0.0, gstPercent: 18.0)
                                          );
                                        });
                                      },
                                      icon: const Icon(Icons.add_rounded, size: 14, color: Colors.white),
                                      label: const Text("Add Item", style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryPink,
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            ...formItems.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final item = entry.value;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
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
                                            initialValue: item.description,
                                            style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                            decoration: const InputDecoration(hintText: "Description", isDense: true, border: InputBorder.none),
                                            onChanged: (val) => item.description = val,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            if (formItems.length > 1) {
                                              setModalState(() {
                                                formItems.removeAt(idx);
                                              });
                                            }
                                          },
                                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            initialValue: item.hsn,
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                            decoration: const InputDecoration(labelText: "HSN", isDense: true, border: InputBorder.none),
                                            onChanged: (val) => item.hsn = val,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        SizedBox(
                                          width: 90,
                                          child: DropdownButtonFormField<String>(
                                            initialValue: item.unit,
                                            decoration: const InputDecoration(labelText: "UNIT", isDense: true, border: InputBorder.none),
                                            style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w600),
                                            items: ['Pcs', 'Kgs', 'Box', 'Hrs'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                                            onChanged: (val) {
                                              if (val != null) setModalState(() => item.unit = val);
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 50,
                                          child: TextFormField(
                                            initialValue: item.qty.toString(),
                                            keyboardType: TextInputType.number,
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                            decoration: const InputDecoration(labelText: "QTY", isDense: true, border: InputBorder.none),
                                            onChanged: (val) {
                                              final q = int.tryParse(val) ?? 1;
                                              setModalState(() => item.qty = q);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: TextFormField(
                                            initialValue: item.price.toString(),
                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                            decoration: const InputDecoration(labelText: "PRICE (₹)", isDense: true, border: InputBorder.none),
                                            onChanged: (val) {
                                              final p = double.tryParse(val) ?? 0.0;
                                              setModalState(() => item.price = p);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        SizedBox(
                                          width: 50,
                                          child: TextFormField(
                                            initialValue: item.discountPercent.toString(),
                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                            decoration: const InputDecoration(labelText: "DISC%", isDense: true, border: InputBorder.none),
                                            onChanged: (val) {
                                              final d = double.tryParse(val) ?? 0.0;
                                              setModalState(() => item.discountPercent = d);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        SizedBox(
                                          width: 70,
                                          child: DropdownButtonFormField<String>(
                                            initialValue: "${item.gstPercent.toInt()}%",
                                            decoration: const InputDecoration(labelText: "GST%", isDense: true, border: InputBorder.none),
                                            style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w600),
                                            items: ['0%', '5%', '12%', '18%', '28%'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                                            onChanged: (val) {
                                              if (val != null) {
                                                final pct = double.tryParse(val.replaceAll('%', '')) ?? 18.0;
                                                setModalState(() => item.gstPercent = pct);
                                              }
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

                            const Text("PAYMENT MODE", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: ['Cash', 'UPI', 'Bank', 'Credit'].map((mode) {
                                  final isSel = paymentMode == mode;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: InkWell(
                                      onTap: () => setModalState(() => paymentMode = mode),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: isSel ? primaryPink : Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: isSel ? primaryPink : Colors.grey.shade200),
                                        ),
                                        child: Text(
                                          mode,
                                          style: TextStyle(
                                            color: isSel ? Colors.white : textMain,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 20),

                            if (paymentMode == 'Bank' || paymentMode == 'UPI') ...[
                              _buildInputField(
                                label: "SELECT BANK ACCOUNT",
                                child: DropdownButtonFormField<String>(
                                  value: selectedBankAccountId,
                                  isExpanded: true,
                                  hint: const Text("Select Bank Account", style: TextStyle(color: textSub, fontSize: 13)),
                                  decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                                  style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600),
                                  items: _bankAccounts.map((acc) {
                                    return DropdownMenuItem<String>(
                                      value: acc['id']?.toString(),
                                      child: Text("${acc['account_name'] ?? 'Main'} (${acc['account_number'] ?? 'No Number'})", maxLines: 1, overflow: TextOverflow.ellipsis),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    setModalState(() => selectedBankAccountId = val);
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            if (paymentMode == 'Credit') ...[
                              Column(
                                children: [
                                  _buildInputField(
                                    label: "CARDHOLDER NAME",
                                    child: TextFormField(
                                      controller: cardHolderController,
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "Cardholder Name", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildInputField(
                                    label: "CREDIT CARD NUMBER",
                                    child: TextFormField(
                                      controller: cardNumberController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "xxxx xxxx xxxx xxxx", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInputField(
                                          label: "EXPIRY DATE",
                                          child: TextFormField(
                                            controller: cardExpiryController,
                                            decoration: const InputDecoration(border: InputBorder.none, hintText: "MM/YY", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildInputField(
                                          label: "CVV",
                                          child: TextFormField(
                                            controller: cardCvvController,
                                            obscureText: true,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(border: InputBorder.none, hintText: "xxx", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ],

                            Row(
                              children: [
                                Expanded(
                                  child: _buildInputField(
                                    label: "PAID AMOUNT (₹)",
                                    child: TextFormField(
                                      controller: paidAmountController,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                      decoration: const InputDecoration(border: InputBorder.none, hintText: "0", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                      onChanged: (val) {
                                        setModalState(() {});
                                      },
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) return null;
                                        final d = double.tryParse(val.trim());
                                        if (d == null) return "Invalid number";
                                        if (d < 0) return "Cannot be negative";
                                        if (d > totalAmount) return "Exceeds Total ₹${totalAmount.toStringAsFixed(1)}";
                                        return null;
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInputField(
                                    label: "LOYALTY POINTS",
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            controller: loyaltyController,
                                            keyboardType: TextInputType.number,
                                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                            decoration: const InputDecoration(border: InputBorder.none, hintText: "Redeem", hintStyle: TextStyle(color: textSub, fontSize: 13), contentPadding: EdgeInsets.zero),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () => setModalState(() => loyaltyController.text = "1450"),
                                          child: const Text("Max", style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            _buildInputField(
                              label: "DUE DATE",
                              child: InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: selectedDate,
                                    firstDate: DateTime(2025),
                                    lastDate: DateTime(2030),
                                  );
                                  if (picked != null) setModalState(() => selectedDate = picked);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(_formatDate(selectedDate), style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w600)),
                                      const Icon(Icons.calendar_today_rounded, size: 16, color: textSub),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            if (livePreviewMode) ...[
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFC7D2FE), width: 1.5),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.remove_red_eye_rounded, color: primaryPink, size: 16),
                                        SizedBox(width: 8),
                                        Text(
                                          "REAL-TIME INVOICE PREVIEW",
                                          style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      color: Colors.white,
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text("BTC Enterprise", style: TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900)),
                                              Text("TAX INVOICE", style: TextStyle(color: primaryPink, fontSize: 12, fontWeight: FontWeight.w900)),
                                            ],
                                          ),
                                          Text(
                                            "NO. INV-${300000 + count + 23726}",
                                            style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                          const Divider(height: 16),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text("BILL RECIPIENT", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w600)),
                                                  Text(
                                                    clientNameController.text.isEmpty ? "Client Name" : clientNameController.text,
                                                    style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  const Text("PAYMENT MODE", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w600)),
                                                  Text(paymentMode, style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text("Subtotal", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                                              Text(_formatCurrency(subtotal), style: const TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.w700)),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text("GST Tax", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                                              Text(_formatCurrency(totalGst), style: const TextStyle(color: textMain, fontSize: 10, fontWeight: FontWeight.w700)),
                                            ],
                                          ),
                                          const Divider(),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text("Total Payable", style: TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w800)),
                                              Text(_formatCurrency(totalAmount), style: const TextStyle(color: primaryPink, fontSize: 12, fontWeight: FontWeight.w900)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],

                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Subtotal:", style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w600)),
                                      Text(_formatCurrency(subtotal), style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Total Discount:", style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w600)),
                                      Text("- ${_formatCurrency(totalDiscount)}", style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("GST Amount:", style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w600)),
                                      Text(_formatCurrency(totalGst), style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Total Amount:", style: TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w800)),
                                      Text(
                                        _formatCurrency(totalAmount),
                                        style: const TextStyle(color: Color(0xFF1D4ED8), fontSize: 18, fontWeight: FontWeight.w900),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Due Amount:", style: TextStyle(color: textSub, fontSize: 12, fontWeight: FontWeight.w600)),
                                      Text(
                                        _formatCurrency(dueVal),
                                        style: TextStyle(
                                          color: dueVal > 0.0 ? Colors.redAccent : Colors.green,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text("🎉 Reward Points: ", style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
                                        Text("${(totalAmount / 100.0).toInt()} pts", style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w800)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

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
                                      onPressed: () {
                                        if (formKey.currentState!.validate()) {
                                          final double finalPaidVal = double.tryParse(paidAmountController.text.trim()) ?? 0.0;
                                          final double finalDueVal = (totalAmount - finalPaidVal).clamp(0.0, totalAmount);
                                          
                                          String finalStatus;
                                          if (finalPaidVal == 0.0) {
                                            finalStatus = 'Unpaid';
                                          } else if (finalPaidVal < totalAmount) {
                                            finalStatus = 'Partially Paid';
                                          } else {
                                            finalStatus = 'Paid';
                                          }

                                          final newInv = SalesInvoice(
                                            invoiceNo: "INV-${300000 + count + 23726}",
                                            clientName: clientNameController.text.trim(),
                                            clientEmail: clientEmailController.text.trim(),
                                            clientGstin: clientGstinController.text.trim(),
                                            billingAddress: billingAddressController.text.trim(),
                                            shippingAddress: shippingAddressController.text.isEmpty
                                                ? billingAddressController.text.trim()
                                                : shippingAddressController.text.trim(),
                                            items: formItems,
                                            paymentMode: paymentMode,
                                            paidAmount: finalPaidVal,
                                            dueAmount: finalDueVal,
                                            redeemedPoints: int.tryParse(loyaltyController.text) ?? 0,
                                            dueDate: selectedDate,
                                            status: finalStatus,
                                            totalAmount: totalAmount,
                                            bankAccountId: (paymentMode == 'Bank' || paymentMode == 'UPI') ? selectedBankAccountId : null,
                                          );

                                          parentContext.read<SalesBloc>().add(AddSalesInvoice(newInv));

                                          Navigator.pop(context);

                                          ScaffoldMessenger.of(parentContext).showSnackBar(
                                            SnackBar(
                                              content: Text('Successfully published Sales Invoice ${newInv.invoiceNo}!'),
                                              backgroundColor: accentGreen,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryPink,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        elevation: 0,
                                      ),
                                      child: const Text("Save & Publish", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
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
                ],
              ),
            );
          },
        );
      },
    );
  }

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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: child,
        ),
      ],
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
          "Billing Center",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<SalesBloc, SalesState>(
        builder: (context, state) {
          if (state is SalesLoading) {
            return const Center(child: CircularProgressIndicator(color: primaryPink));
          } else if (state is SalesError) {
            return Center(child: Text('Error loading billing Statement: ${state.message}'));
          } else if (state is SalesLoaded) {
            final invoices = state.invoices;

            final double totalInvoiced = invoices.fold(0.0, (sum, inv) => sum + inv.totalAmount);
            final double paidRevenue = invoices.fold(0.0, (sum, inv) => sum + inv.paidAmount);
            final double outstandingBalance = invoices.fold(0.0, (sum, inv) => sum + inv.dueAmount);
            final activeClients = invoices.map((inv) => inv.clientName.toLowerCase()).toSet().length;

            final List<SalesInvoice> filteredInvoices = invoices.where((inv) {
              final matchesQuery = _searchQuery.isEmpty ||
                  inv.clientName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  inv.invoiceNo.toLowerCase().contains(_searchQuery.toLowerCase());
              
              final matchesStatus = _statusFilter == 'All Status' ||
                  inv.status.toLowerCase() == _statusFilter.toLowerCase();

              return matchesQuery && matchesStatus;
            }).toList();

            return RefreshIndicator(
              onRefresh: () async {
                context.read<SalesBloc>().add(LoadSalesInvoices());
              },
              color: primaryPink,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                child: Column(
                  children: [
                    _buildBillingHeaderPanel(context, invoices.length, state.activeTemplate),
                    _buildMetricsGrid(totalInvoiced, paidRevenue, outstandingBalance, activeClients),
                    _buildSearchFilterSection(),
                    _buildInvoiceTableList(context, filteredInvoices),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildBillingHeaderPanel(BuildContext context, int count, String activeTemplate) {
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
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: primaryPink.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.point_of_sale_rounded, color: primaryPink, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "BTC Billing Hub",
                      style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Dispatch templates, manage loyalty, and view invoices.",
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
                    onPressed: () => _openChooseTemplateSheet(context, activeTemplate),
                    icon: const Icon(Icons.dashboard_customize_rounded, size: 16, color: textMain),
                    label: const Text("Templates", style: TextStyle(color: textMain, fontWeight: FontWeight.w700, fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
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
                    onPressed: () => _openNewInvoiceWizard(context, count),
                    icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                    label: const Text("New Invoice", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryPink,
                      elevation: 0,
                      shadowColor: primaryPink.withValues(alpha: 0.3),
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

  Widget _buildMetricsGrid(double totalInvoiced, double paidRevenue, double outstanding, int clients) {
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
            "TOTAL INVOICED",
            _formatCurrency(totalInvoiced),
            primaryPink,
            Icons.trending_up_rounded,
          ),
          _buildMetricCard(
            "PAID REVENUE",
            _formatCurrency(paidRevenue),
            accentGreen,
            Icons.check_circle_outline_rounded,
          ),
          _buildMetricCard(
            "OUTSTANDING BALANCE",
            _formatCurrency(outstanding),
            accentOrange,
            Icons.error_outline_rounded,
          ),
          _buildMetricCard(
            "ACTIVE CLIENTS",
            clients.toString(),
            accentBlue,
            Icons.people_outline_rounded,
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
                  const Text("UPDATED REAL-TIME", style: TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilterSection() {
    final List<String> statuses = ['All Status', 'Paid', 'Partially Paid', 'Unpaid', 'Draft'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            height: 46,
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
                hintText: "Search client or invoice #...",
                hintStyle: TextStyle(color: textSub, fontSize: 13),
                border: InputBorder.none,
                icon: Icon(Icons.search_rounded, color: textSub, size: 20),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: statuses.map((status) {
              final bool isSelected = _statusFilter == status;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _statusFilter = status;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? primaryPink : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? primaryPink : Colors.grey.shade200),
                      boxShadow: isSelected
                          ? [BoxShadow(color: primaryPink.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))]
                          : null,
                    ),
                    child: Text(
                      status,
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
        ),
      ],
    );
  }

  Widget _buildInvoiceTableList(BuildContext context, List<SalesInvoice> invoices) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "INVOICE DIRECTORY",
            style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          if (invoices.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
              child: const Column(
                children: [
                  Icon(Icons.find_in_page_rounded, color: textSub, size: 48),
                  SizedBox(height: 16),
                  Text("No invoices found matching query.", style: TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: invoices.length,
              itemBuilder: (context, index) {
                final inv = invoices[index];
                return _buildInvoiceCardItem(inv);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCardItem(SalesInvoice inv) {
    final status = inv.status.toLowerCase();
    final isPaid = status == 'paid';
    final isUnpaid = status == 'unpaid';
    final isPartial = status == 'partially paid';

    Color statusColor;
    Color statusBg;
    if (isPaid) {
      statusColor = const Color(0xFF10B981);
      statusBg = const Color(0xFFECFDF5);
    } else if (isPartial) {
      statusColor = Colors.orange;
      statusBg = const Color(0xFFFFF7ED);
    } else if (isUnpaid) {
      statusColor = const Color(0xFFEF4444);
      statusBg = const Color(0xFFFEF2F2);
    } else {
      statusColor = const Color(0xFF64748B);
      statusBg = const Color(0xFFF1F5F9);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.description_rounded, color: statusColor, size: 16),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            inv.invoiceNo,
                            style: const TextStyle(
                              color: textMain,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: statusColor.withValues(alpha: 0.1), width: 1),
                        ),
                        child: Text(
                          inv.status.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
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
                          const Text(
                            "CLIENT NAME",
                            style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            inv.clientName,
                            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "INVOICED AMOUNT",
                            style: TextStyle(color: textSub, fontSize: 8.5, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatCurrency(inv.totalAmount),
                            style: TextStyle(
                              color: statusColor == const Color(0xFF64748B) ? textMain : statusColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 28, thickness: 1, color: Color(0xFFF1F5F9)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 13, color: textSub),
                          const SizedBox(width: 6),
                          Text(
                            "Due: ${_formatDate(inv.dueDate)}",
                            style: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                        ),
                        child: Row(
                          children: [
                            _buildMiniActionIcon(Icons.share_rounded, () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Dispatched PDF for Invoice ${inv.invoiceNo}!'),
                                  backgroundColor: primaryPink,
                                ),
                              );
                            }),
                            _buildMiniActionIcon(Icons.print_rounded, () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Sent ${inv.invoiceNo} to BTC Cloud print spooler!'),
                                  backgroundColor: primaryPink,
                                ),
                              );
                            }),
                            _buildMiniActionIcon(Icons.delete_outline_rounded, () {
                              context.read<SalesBloc>().add(DeleteSalesInvoice(inv.invoiceNo));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Sales Invoice deleted!'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }, isDelete: true),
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

  Widget _buildMiniActionIcon(IconData icon, VoidCallback tap, {bool isDelete = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 13,
            color: isDelete ? const Color(0xFFEF4444) : textSub,
          ),
        ),
      ),
    );
  }
}
