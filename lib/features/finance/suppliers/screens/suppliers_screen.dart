import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/suppliers_bloc.dart';
import '../bloc/suppliers_event.dart';
import '../bloc/suppliers_state.dart';
import '../models/supplier_item.dart';
import '../widgets/suppliers_metrics_grid.dart';
import '../widgets/supplier_card_item.dart';
import '../widgets/running_ledgers_layout.dart';

import '../../../dashboard/widgets/app_drawer.dart';

class SuppliersScreen extends StatelessWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SuppliersBloc()..add(LoadSuppliers()),
      child: const SuppliersScreenContent(),
    );
  }
}

class SuppliersScreenContent extends StatefulWidget {
  const SuppliersScreenContent({super.key});

  @override
  State<SuppliersScreenContent> createState() => _SuppliersScreenContentState();
}

class _SuppliersScreenContentState extends State<SuppliersScreenContent> {
  static const Color primaryPink = Color(0xFFE5255C); // Pink/Magenta CTA
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color darkGreen = Color(0xFF0D5237); // Dark Green Submit button color

  String _searchQuery = '';
  String _activeTab = 'Suppliers Master Base';
  String _statusFilter = 'All';


  void _openRegisterSupplierWizard(BuildContext parentContext, int currentCount) {
    final nextCode = "SUP-08${53 + currentCount}";
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController();
    final contactController = TextEditingController();
    String supplierType = "Local Supplier";
    final mobileController = TextEditingController();
    final altPhoneController = TextEditingController();
    final emailController = TextEditingController();
    final websiteController = TextEditingController();
    final gstinController = TextEditingController();
    final panController = TextEditingController();
    String taxRegistration = "Registered Business";
    final stateController = TextEditingController();
    final billingController = TextEditingController();
    final shippingController = TextEditingController();
    final cityController = TextEditingController();
    final pincodeController = TextEditingController();
    final balanceController = TextEditingController(text: "0");
    final limitController = TextEditingController(text: "200000");
    final termsController = TextEditingController(text: "Net 30");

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
                height: MediaQuery.of(context).size.height * 0.90,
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Register Vendor Profile",
                                  style: TextStyle(
                                    color: textMain,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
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
                                      "Vendor Master Database",
                                      style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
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
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFormGroupHeader("VENDOR DEMOGRAPHICS", Icons.business_rounded),
                              _buildFormSection(
                                children: [
                                  _buildFormField("SUPPLIER / BUSINESS NAME *", nameController, "e.g. TechCorp India Pvt Ltd"),
                                  const SizedBox(height: 14),
                                  _buildFormField("CONTACT PERSON NAME *", contactController, "Harish Mehta"),
                                  const SizedBox(height: 14),
                                  _buildDropdownField(
                                    label: "SUPPLIER RELATIONSHIP TYPE *",
                                    value: supplierType,
                                    items: ['Local Supplier', 'Interstate Supplier', 'Overseas Vendor'],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setModalState(() {
                                          supplierType = val;
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),

                              _buildFormGroupHeader("COMMUNICATION & LOGISTICS", Icons.phone_rounded),
                              _buildFormSection(
                                children: [
                                  _buildFormField("PRIMARY MOBILE NUMBER *", mobileController, "+91 99881 23456"),
                                  const SizedBox(height: 14),
                                  _buildFormField("ALTERNATE PHONE NUMBER", altPhoneController, "Optional", isRequired: false),
                                  const SizedBox(height: 14),
                                  _buildFormField("OFFICIAL EMAIL ADDRESS *", emailController, "procurement@brand.com"),
                                  const SizedBox(height: 14),
                                  _buildFormField("BUSINESS WEBSITE LINK", websiteController, "www.brand.com", isRequired: false),
                                ],
                              ),

                              _buildFormGroupHeader("TAXATION & COMPLIANCE", Icons.gavel_rounded),
                              _buildFormSection(
                                children: [
                                  _buildDropdownField(
                                    label: "TAX REGISTRATION CLASS *",
                                    value: taxRegistration,
                                    items: ['Registered Business', 'Unregistered Business', 'SEZ Developer'],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setModalState(() {
                                          taxRegistration = val;
                                        });
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  _buildFormField("STATE OF SUPPLY *", stateController, "Maharashtra"),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("GSTIN NUMBER ID", gstinController, "Optional", isRequired: false),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("PAN NUMBER ID", panController, "Optional", isRequired: false),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              _buildFormGroupHeader("ADDRESS & WAREHOUSE LOCATIONS", Icons.location_on_rounded),
                              _buildFormSection(
                                children: [
                                  _buildFormField("BILLING HEADQUARTERS ADDRESS *", billingController, "Enter billing office address"),
                                  const SizedBox(height: 14),
                                  _buildFormField("SHIPPING WAREHOUSE ADDRESS *", shippingController, "Enter shipping delivery dock address"),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("CITY NAME *", cityController, "City name"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("POSTAL PINCODE *", pincodeController, "400013"),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              _buildFormGroupHeader("FINANCIAL OUTFLOW PARAMETERS", Icons.monetization_on_rounded),
                              _buildFormSection(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField("OPENING PAYABLE *", balanceController, "0"),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFormField("CREDIT LIMIT (INR) *", limitController, "200000"),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    "Note: Positive for outstanding payables, negative for advance balance outflows.",
                                    style: TextStyle(
                                      color: Color(0xFF0D5237),
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  const Divider(height: 24, thickness: 1, color: Color(0xFFE2E8F0)),
                                  _buildFormField("PAYMENT TERMS (DAYS) *", termsController, "Net 30"),
                                ],
                              ),
                              const SizedBox(height: 20),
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
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final double openBal = double.tryParse(balanceController.text.trim()) ?? 0.0;
                              final double credLimit = double.tryParse(limitController.text.trim()) ?? 0.0;

                              final newSupplier = SupplierItem(
                                code: nextCode,
                                businessName: nameController.text.trim(),
                                contactPerson: contactController.text.trim(),
                                supplierType: supplierType,
                                mobile: mobileController.text.trim(),
                                altPhone: altPhoneController.text.trim(),
                                email: emailController.text.trim(),
                                website: websiteController.text.trim(),
                                gstin: gstinController.text.trim(),
                                pan: panController.text.trim(),
                                taxRegistration: taxRegistration,
                                stateOfSupply: stateController.text.trim(),
                                billingAddress: billingController.text.trim(),
                                shippingAddress: shippingController.text.trim(),
                                city: cityController.text.trim(),
                                pincode: pincodeController.text.trim(),
                                openingBalance: openBal,
                                creditLimit: credLimit,
                                paymentTerms: termsController.text.trim(),
                                status: "Active",
                              );

                              parentContext.read<SuppliersBloc>().add(AddSupplier(newSupplier));

                              Navigator.pop(context);

                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Text('Successfully initialized Vendor Master Profile for ${newSupplier.businessName}!'),
                                  backgroundColor: const Color(0xFF0D5237),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: darkGreen,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Initialize Supplier Master Profile",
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

  Widget _buildFormField(String label, TextEditingController ctrl, String hint, {bool isRequired = true}) {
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
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textMain),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.w400),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            validator: (val) => isRequired && (val == null || val.trim().isEmpty) ? 'Required' : null,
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
          "Suppliers",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      floatingActionButton: BlocBuilder<SuppliersBloc, SuppliersState>(
        builder: (context, state) {
          int count = 0;
          if (state is SuppliersLoaded) {
            count = state.suppliers.length;
          }
          return FloatingActionButton(
            onPressed: () => _openRegisterSupplierWizard(context, count),
            backgroundColor: primaryPink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 26),
          );
        },
      ),
      body: BlocBuilder<SuppliersBloc, SuppliersState>(
        builder: (context, state) {
          if (state is SuppliersLoading) {
            return const Center(child: CircularProgressIndicator(color: primaryPink));
          } else if (state is SuppliersError) {
            return Center(child: Text('Error loading vendors: ${state.message}'));
          } else if (state is SuppliersLoaded) {
            final list = state.suppliers;

            final double outstandingPayablesSum = list.where((s) => s.openingBalance > 0).fold(0.0, (sum, s) => sum + s.openingBalance);
            final double advanceOutflowsSum = list.where((s) => s.openingBalance < 0).fold(0.0, (sum, s) => sum + s.openingBalance.abs());
            final double totalProcuredSum = outstandingPayablesSum + advanceOutflowsSum;
            final int totalSuppliers = list.length;

            final filteredSuppliers = list.where((s) {
              final matchesQuery = _searchQuery.isEmpty ||
                  s.businessName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  s.contactPerson.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  s.code.toLowerCase().contains(_searchQuery.toLowerCase());

              final matchesStatus = _statusFilter == 'All' ||
                  s.status.toLowerCase() == _statusFilter.toLowerCase();

              return matchesQuery && matchesStatus;
            }).toList();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  SuppliersMetricsGrid(
                    payables: outstandingPayablesSum,
                    outflows: advanceOutflowsSum,
                    totalProcured: totalProcuredSum,
                    count: totalSuppliers,
                  ),
                  _buildSearchFilterSection(),
                  _buildSuppliersList(context, filteredSuppliers),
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
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildCapsuleTab('Suppliers Master Base', Icons.list_alt_rounded),
                const SizedBox(width: 10),
                _buildCapsuleTab('Running Ledger Statements', Icons.bar_chart_rounded),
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
                      hintText: "Search suppliers, company or contact...",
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
                    items: ['All', 'Active', 'Inactive'].map((status) {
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

  Widget _buildCapsuleTab(String tabName, IconData icon) {
    final isSelected = _activeTab == tabName;
    final displayLabel = tabName == 'Suppliers Master Base' ? "Suppliers Master Base" : "Running Ledgers";
    return InkWell(
      onTap: () => setState(() => _activeTab = tabName),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
              displayLabel,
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

  Widget _buildSuppliersList(BuildContext context, List<SupplierItem> list) {
    if (_activeTab == 'Running Ledger Statements') {
      return RunningLedgersLayout(suppliers: list);
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "SUPPLIERS DIRECTORY",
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
                  Icon(Icons.people_outline_rounded, color: primaryPink, size: 28),
                  SizedBox(height: 12),
                  Text("No suppliers found", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Try modifying search query or registering a new vendor.", style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          else
            ...list.map((s) => SupplierCardItem(
                  supplier: s,
                  onStatusToggle: () {
                    context.read<SuppliersBloc>().add(ToggleSupplierStatus(s.code));
                  },
                  onViewLedger: () {
                    setState(() {
                      _activeTab = 'Running Ledger Statements';
                    });
                  },
                )),
        ],
      ),
    );
  }
}
