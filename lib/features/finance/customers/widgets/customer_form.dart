import 'package:flutter/material.dart';
import '../models/customer_model.dart';

class CustomerFormSheet extends StatefulWidget {
  final Function(CustomerModel) onCustomerAdded;
  final int currentLength;

  const CustomerFormSheet({
    super.key,
    required this.onCustomerAdded,
    required this.currentLength,
  });

  @override
  State<CustomerFormSheet> createState() => _CustomerFormSheetState();
}

class _CustomerFormSheetState extends State<CustomerFormSheet> {
  // --- Beautiful Palette & Tokens ---
  static const Color primaryPink = Color(0xFFE5255C);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final gstinController = TextEditingController();
  final billingController = TextEditingController();
  final shippingController = TextEditingController();
  final loyaltyController = TextEditingController(text: "0");
  String customerStatus = 'Active';

  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 25, offset: Offset(0, -8)),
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
          // Top Drag Handle Indicator
          Center(
            child: Container(
              width: 40,
              height: 4.5,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2.5)),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Register Customer",
                    style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "LEDGER ID: CUST-00${widget.currentLength + 1}",
                    style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                  ),
                ],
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

          // Scrollable Input Form Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputField(
                      label: "CUSTOMER / COMPANY NAME *",
                      child: TextFormField(
                        controller: nameController,
                        validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                        decoration: const InputDecoration(border: InputBorder.none, hintText: "e.g., Selvaa Enterprise", contentPadding: EdgeInsets.symmetric(vertical: 12)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            label: "PHONE NUMBER *",
                            child: TextFormField(
                              controller: phoneController,
                              keyboardType: TextInputType.phone,
                              validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                              decoration: const InputDecoration(border: InputBorder.none, hintText: "e.g. 9876543210", contentPadding: EdgeInsets.symmetric(vertical: 12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            label: "EMAIL ADDRESS",
                            child: TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                              decoration: const InputDecoration(border: InputBorder.none, hintText: "name@domain.com", contentPadding: EdgeInsets.symmetric(vertical: 12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildInputField(
                      label: "CUSTOMER GSTIN (OPTIONAL)",
                      child: TextFormField(
                        controller: gstinController,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                        decoration: const InputDecoration(border: InputBorder.none, hintText: "e.g. 33AAAAA1111A1Z0", contentPadding: EdgeInsets.symmetric(vertical: 12)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            label: "BILLING ADDRESS",
                            child: TextFormField(
                              controller: billingController,
                              maxLines: 2,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                              decoration: const InputDecoration(border: InputBorder.none, hintText: "Enter billing address...", contentPadding: EdgeInsets.symmetric(vertical: 8)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            label: "SHIPPING ADDRESS",
                            child: TextFormField(
                              controller: shippingController,
                              maxLines: 2,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                              decoration: const InputDecoration(border: InputBorder.none, hintText: "Enter shipping address...", contentPadding: EdgeInsets.symmetric(vertical: 8)),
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
                            label: "INITIAL LOYALTY POINTS",
                            child: TextFormField(
                              controller: loyaltyController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textMain),
                              decoration: const InputDecoration(border: InputBorder.none, hintText: "0", contentPadding: EdgeInsets.symmetric(vertical: 12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            label: "ACCOUNT STATUS",
                            child: DropdownButtonHideUnderline(
                              child: DropdownButtonFormField<String>(
                                initialValue: customerStatus,
                                decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                                style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                                items: ['Active', 'Inactive'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      customerStatus = val;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            final newCust = CustomerModel(
                              id: "CUST-00${widget.currentLength + 1}",
                              name: nameController.text.trim(),
                              phone: phoneController.text.trim(),
                              email: emailController.text.trim(),
                              gstin: gstinController.text.trim(),
                              billingAddress: billingController.text.trim(),
                              shippingAddress: shippingController.text.isEmpty
                                  ? billingController.text.trim()
                                  : shippingController.text.trim(),
                              outstandingBalance: 0.0,
                              loyaltyPoints: int.tryParse(loyaltyController.text) ?? 0,
                              status: customerStatus,
                            );

                            widget.onCustomerAdded(newCust);
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryPink,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: const Text("Register Customer Ledger", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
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
