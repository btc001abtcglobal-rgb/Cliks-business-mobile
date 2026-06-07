import 'package:flutter/material.dart';
import '../repository/people_repository.dart';

class LedgerEntry {
  final String id;
  final DateTime date;
  final double amount;
  final String type; // 'LENT' or 'BORROWED'
  final String description;

  LedgerEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.type,
    required this.description,
  });
}

class PeerContact {
  final String id;
  final String name;
  final String role; // Friend, Client, Vendor, Contractor
  final String company;
  final String phone;
  final String email;
  double netExposure; // positive = Receivable, negative = Payable, 0.0 = Cleared
  final List<LedgerEntry> entries;
  DateTime? maturityDate;

  PeerContact({
    required this.id,
    required this.name,
    required this.role,
    required this.company,
    required this.phone,
    required this.email,
    required this.netExposure,
    required this.entries,
    this.maturityDate,
  });
}

class PeopleNetworkScreen extends StatefulWidget {
  final String? preSelectedContactId;
  const PeopleNetworkScreen({super.key, this.preSelectedContactId});

  @override
  State<PeopleNetworkScreen> createState() => _PeopleNetworkScreenState();
}

class _PeopleNetworkScreenState extends State<PeopleNetworkScreen> {
  // --- Cliks Theme Colors ---
  static const Color primary = Color(0xFF1B6B3A); // Deep Green
  static const Color bg = Color(0xFFF9FAFB);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  // --- State Variables ---
  String _selectedTab = 'Active Directory'; // 'Active Directory', 'Global Ledger', 'Repayment Alerts'
  String _searchQuery = '';
  final List<PeerContact> _contacts = [];
  
  // --- Backend Integration ---
  final PeopleRepository _repository = PeopleRepository();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPeopleData();
  }

  Future<void> _loadPeopleData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final peopleList = await _repository.getPeople();
      final txList = await _repository.getGlobalTransactions();
      final remindersList = await _repository.getGlobalReminders();

      final List<PeerContact> fetchedContacts = [];

      for (var p in peopleList) {
        final int idVal = p['id'] is int ? p['id'] : (int.tryParse(p['id'].toString()) ?? 0);
        final String nameVal = p['name'] ?? '';
        final String roleTypeVal = p['role_type'] ?? 'friend';
        final String companyVal = p['company'] ?? '';
        final String phoneVal = p['phone'] ?? '';
        final String emailVal = p['email'] ?? '';
        final double netExposureVal = double.tryParse((p['net_balance'] ?? 0.0).toString()) ?? 0.0;

        // Collect matching transactions
        final List<LedgerEntry> entries = [];
        final matchedTx = txList.where((tx) => tx['person_id'] == idVal).toList();
        for (var tx in matchedTx) {
          final int txIdVal = tx['id'] is int ? tx['id'] : (int.tryParse(tx['id'].toString()) ?? 0);
          final String txDateStr = tx['date'] ?? '';
          final DateTime txDate = DateTime.tryParse(txDateStr) ?? DateTime.now();
          final double txAmt = double.tryParse((tx['amount'] ?? 0.0).toString()) ?? 0.0;
          final String txType = (tx['type'] ?? 'lent').toString().toUpperCase();
          final String txDesc = tx['description'] ?? '';

          entries.add(LedgerEntry(
            id: txIdVal.toString(),
            date: txDate,
            amount: txAmt,
            type: txType,
            description: txDesc,
          ));
        }

        // Collect matching reminders for maturity date
        final matchedRem = remindersList.where((rem) => rem['person_id'] == idVal).toList();
        DateTime? maturity;
        if (matchedRem.isNotEmpty) {
          matchedRem.sort((a, b) => (a['due_date'] ?? '').compareTo(b['due_date'] ?? ''));
          final String dueStr = matchedRem.first['due_date'] ?? '';
          maturity = DateTime.tryParse(dueStr);
        }

        fetchedContacts.add(PeerContact(
          id: idVal.toString(),
          name: nameVal,
          role: roleTypeVal.isEmpty ? 'Friend' : (roleTypeVal[0].toUpperCase() + roleTypeVal.substring(1)),
          company: companyVal,
          phone: phoneVal,
          email: emailVal,
          netExposure: netExposureVal,
          entries: entries,
          maturityDate: maturity,
        ));
      }

      if (mounted) {
        setState(() {
          _contacts.clear();
          _contacts.addAll(fetchedContacts);
        });

        // Handle pre-selection deep link
        if (widget.preSelectedContactId != null) {
          final contact = _contacts.firstWhere(
            (c) => c.id == widget.preSelectedContactId || c.name == widget.preSelectedContactId,
            orElse: () => _contacts.first,
          );
          _openContactDetailSheet(context, contact);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading directory: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- Currency Formatting ---
  String _formatCurrency(double amount) {
    bool isNegative = amount < 0;
    int amt = amount.abs().toInt();
    String str = amt.toString();
    String result = "";

    if (str.length <= 3) {
      result = '₹$str';
    } else {
      String lastThree = str.substring(str.length - 3);
      String remaining = str.substring(0, str.length - 3);
      RegExp reg = RegExp(r'(\d+?)(?=(\d{2})+(?!\d))');
      String formattedRemaining = remaining.replaceAllMapped(reg, (Match m) => '${m[1]},');
      result = '₹$formattedRemaining,$lastThree';
    }
    return isNegative ? '- $result' : result;
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  // --- Enroll New Contact Drawer Sheet ---
  void _openEnrollContactDrawer(BuildContext parentContext) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController companyController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    String selectedRole = 'Friend';
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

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
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Enroll New Contact",
                            style: TextStyle(
                              color: textMain,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 18, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Full Identity Name
                      const Text(
                        "FULL IDENTITY NAME",
                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.words,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Identity name required' : null,
                          decoration: const InputDecoration(hintText: "e.g., Rahul Dev", border: InputBorder.none),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Network Role & Company Label Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "NETWORK ROLE",
                                  style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue: selectedRole,
                                    decoration: const InputDecoration(border: InputBorder.none),
                                    style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                    items: ['Friend', 'Client', 'Vendor', 'Contractor'].map((role) {
                                      return DropdownMenuItem<String>(
                                        value: role,
                                        child: Text(
                                          role,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => selectedRole = val);
                                    },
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
                                const Text(
                                  "COMPANY LABEL",
                                  style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: TextFormField(
                                    controller: companyController,
                                    textCapitalization: TextCapitalization.words,
                                    style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                    validator: (val) => val == null || val.trim().isEmpty ? 'Company label required' : null,
                                    decoration: const InputDecoration(hintText: "Dunder Mifflin", border: InputBorder.none),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Phone Contact
                      const Text(
                        "PHONE CONTACT",
                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Phone contact required' : null,
                          decoration: const InputDecoration(hintText: "+91 98765...", border: InputBorder.none),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // E-Mail Address
                      const Text(
                        "E-MAIL ADDRESS",
                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                          validator: (val) => val == null || val.trim().isEmpty || !val.contains('@') ? 'Enter a valid email' : null,
                          decoration: const InputDecoration(hintText: "name@example.com", border: InputBorder.none),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final String enrolledName = nameController.text.trim();
                              final messenger = ScaffoldMessenger.of(parentContext);
                              final navigator = Navigator.of(context);
                              
                              _repository.createPerson(
                                name: enrolledName,
                                roleType: selectedRole,
                                company: companyController.text.trim(),
                                phone: phoneController.text.trim(),
                                email: emailController.text.trim(),
                              ).then((_) {
                                _loadPeopleData();
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Successfully enrolled "$enrolledName" as $selectedRole!',
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: primary,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                );
                              }).catchError((e) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text('Error enrolling contact: $e')),
                                );
                              });

                              navigator.pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Create Contact Node",
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Record Peer Transaction Drawer Sheet ---
  void _openRecordTransactionDrawer(BuildContext parentContext, {PeerContact? preSelectedContact}) {
    PeerContact? selectedContact = preSelectedContact ?? (_contacts.isNotEmpty ? _contacts.first : null);
    String direction = 'lent'; // 'lent' or 'borrowed'
    final TextEditingController amountController = TextEditingController();
    final TextEditingController memoController = TextEditingController();
    final TextEditingController dateController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    dateController.text = _formatDate(selectedDate);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    if (selectedContact == null) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(content: Text("Please enroll at least one contact node first!")),
      );
      return;
    }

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
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Record Peer Transaction",
                            style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 18, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Target Network User
                      const Text(
                        "TARGET NETWORK USER",
                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                       child: DropdownButtonFormField<PeerContact>(
                         isExpanded: true,
                         initialValue: selectedContact,
                         decoration: const InputDecoration(border: InputBorder.none),
                         style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                         items: _contacts.map((contact) {
                           return DropdownMenuItem<PeerContact>(
                             value: contact,
                             child: Text(
                               "${contact.name} (${contact.role})",
                               overflow: TextOverflow.ellipsis,
                             ),
                           );
                         }).toList(),
                         onChanged: (val) {
                           if (val != null) setModalState(() => selectedContact = val);
                         },
                       ),
                     ),
                     const SizedBox(height: 20),

                     // Entry Direction
                     const Text(
                       "ENTRY DIRECTION",
                       style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                     ),
                     const SizedBox(height: 8),
                     Container(
                       decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                       padding: const EdgeInsets.symmetric(horizontal: 16),
                       child: DropdownButtonFormField<String>(
                         isExpanded: true,
                         initialValue: direction,
                         decoration: const InputDecoration(border: InputBorder.none),
                         style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                         items: const [
                           DropdownMenuItem(
                             value: 'lent',
                             child: Text(
                               "I Lent Assets / Money (Receivable)",
                               overflow: TextOverflow.ellipsis,
                             ),
                           ),
                           DropdownMenuItem(
                             value: 'borrowed',
                             child: Text(
                               "I Borrowed Assets / Money (Payable)",
                               overflow: TextOverflow.ellipsis,
                             ),
                           ),
                         ],
                         onChanged: (val) {
                           if (val != null) setModalState(() => direction = val);
                         },
                       ),
                      ),
                      const SizedBox(height: 20),

                      // Value Cap Amount & Date picker Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Value Cap Amount
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "VALUE CAP AMOUNT (₹)",
                                  style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  child: TextFormField(
                                    controller: amountController,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w800),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) return 'Required';
                                      final double? d = double.tryParse(val.trim());
                                      if (d == null || d <= 0) return 'Invalid';
                                      return null;
                                    },
                                    decoration: const InputDecoration(prefixText: "₹ ", border: InputBorder.none, hintText: "0.00"),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Ledger Date Picker
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "LEDGER DATE",
                                  style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () async {
                                    final DateTime? picked = await showDatePicker(
                                      context: context,
                                      initialDate: selectedDate,
                                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                      lastDate: DateTime.now().add(const Duration(days: 365)),
                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme: const ColorScheme.light(primary: primary, onPrimary: Colors.white, onSurface: textMain),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (picked != null) {
                                      setModalState(() {
                                        selectedDate = picked;
                                        dateController.text = _formatDate(picked);
                                      });
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            dateController.text,
                                            style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        const Icon(Icons.calendar_month_rounded, color: primary, size: 16),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Asset narrative / Memo
                      const Text(
                        "ASSET NARRATIVE / MEMO",
                        style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextFormField(
                          controller: memoController,
                          textCapitalization: TextCapitalization.sentences,
                          style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.bold),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Memo narrative required' : null,
                          decoration: const InputDecoration(hintText: "e.g., Advance for marketing services", border: InputBorder.none),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Authorize Entry Log Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final double amt = double.parse(amountController.text.trim());
                              final String memo = memoController.text.trim();
                              final String formattedDate = "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
                              final messenger = ScaffoldMessenger.of(parentContext);
                              final navigator = Navigator.of(context);

                              _repository.createTransaction(
                                personId: int.tryParse(selectedContact!.id) ?? 0,
                                type: direction,
                                amount: amt,
                                date: formattedDate,
                                description: memo,
                              ).then((_) {
                                _loadPeopleData();
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Authorized Entry Log: ${direction == 'lent' ? 'Lent' : 'Borrowed'} ${_formatCurrency(amt)} for ${selectedContact!.name}!',
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: primary,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                );
                              }).catchError((e) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text('Error creating transaction: $e')),
                                );
                              });

                              navigator.pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Authorize Entry Log",
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Contact Detail Ledger Sheet ---
  void _openContactDetailSheet(BuildContext parentContext, PeerContact contact) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final bool isReceivable = contact.netExposure > 0;
            final bool isPayable = contact.netExposure < 0;
            final bool isCleared = contact.netExposure == 0;

            Color bannerColor = isReceivable
                ? const Color(0xFFECFDF5)
                : isPayable
                    ? const Color(0xFFFEF2F2)
                    : bg;
            Color textAccentColor = isReceivable
                ? const Color(0xFF10B981)
                : isPayable
                    ? const Color(0xFFEF4444)
                    : textSub;

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 24),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle and header close row
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Contact Profile & Ledger",
                          style: TextStyle(
                            color: textMain,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      title: const Text(
                                        "Delete Contact Node?",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: textMain,
                                        ),
                                      ),
                                      content: Text(
                                        "Are you sure you want to dismiss \"${contact.name}\" from the People registry?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text("Cancel"),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            final messenger = ScaffoldMessenger.of(parentContext);
                                            final navigator = Navigator.of(context);
                                            _repository.deletePerson(int.tryParse(contact.id) ?? 0).then((_) {
                                              _loadPeopleData();
                                            }).catchError((e) {
                                              messenger.showSnackBar(
                                                SnackBar(content: Text('Error deleting contact: $e')),
                                              );
                                            });
                                            navigator.pop(); // Dismiss Alert
                                            navigator.pop(); // Dismiss Modal
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          child: const Text("Delete"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              icon: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 16,
                                  color: Colors.red.shade600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: textSub,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // User Identity Block
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: primary.withValues(alpha: 0.1),
                          child: Text(
                            contact.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      contact.name,
                                      style: const TextStyle(
                                        color: textMain,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      contact.role.toUpperCase(),
                                      style: const TextStyle(
                                        color: Color(0xFF3B82F6),
                                        fontSize: 8,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${contact.company}  |  ${contact.phone}",
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: textSub,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                contact.email,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: textSub,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Consolidated Ledger Stand
                    const Text(
                      "CONSOLIDATED LEDGER BALANCE",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: bannerColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatCurrency(contact.netExposure),
                                style: TextStyle(
                                  color: isCleared ? textMain : textAccentColor,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isReceivable
                                    ? "YOU ARE OWED (RECEIVABLE)"
                                    : isPayable
                                        ? "YOU OWE (PAYABLE)"
                                        : "BALANCES FULLY SETTLED",
                                style: TextStyle(
                                  color: isCleared ? textSub : textAccentColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            isReceivable
                                ? Icons.arrow_upward_rounded
                                : isPayable
                                    ? Icons.arrow_downward_rounded
                                    : Icons.check_circle_rounded,
                            color: textAccentColor,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Direct Ledger Activity
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          "LEDGER ACTIVITY LOG",
                          style: TextStyle(
                            color: textSub,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        Icon(Icons.swap_vert_rounded, color: textSub, size: 14),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade100),
                        borderRadius: BorderRadius.circular(20),
                        color: bg,
                      ),
                      child: contact.entries.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24.0),
                                child: Text(
                                  "No entry activities recorded yet.",
                                  style: TextStyle(
                                    color: textSub,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: contact.entries.length,
                              itemBuilder: (context, index) {
                                final entry = contact.entries[index];
                                final bool isLent = entry.type == 'LENT';
                                final bool isClearedEntry = entry.type == 'CLEARED';

                                Color amtColor = isClearedEntry
                                    ? textSub
                                    : isLent
                                        ? Colors.green.shade700
                                        : Colors.red.shade700;

                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.005),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              entry.description,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: textMain,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              "${_formatDate(entry.date)}  |  ${entry.type}",
                                              style: const TextStyle(
                                                color: textSub,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        isClearedEntry
                                            ? "RESOLVED"
                                            : "${isLent ? '+' : '-'}${_formatCurrency(entry.amount)}",
                                        style: TextStyle(
                                          color: amtColor,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 20),

                    // Maturity alarms
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_outlined,
                          size: 14,
                          color: textSub,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          "MATURITY DUE ALERTS:",
                          style: TextStyle(
                            color: textSub,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            contact.maturityDate != null
                                ? "Repay by ${_formatDate(contact.maturityDate!)}"
                                : "No active repayment alerts.",
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: textMain,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Modals Actions Row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _openRecordTransactionDrawer(
                                parentContext,
                                preSelectedContact: contact,
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.grey.shade200,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              "Log Activity",
                              style: TextStyle(
                                color: textMain,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: contact.maturityDate ??
                                    DateTime.now().add(const Duration(days: 30)),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (pickedDate != null) {
                                if (!context.mounted) return;
                                final messenger = ScaffoldMessenger.of(parentContext);
                                _repository.createReminder(
                                  personId: int.tryParse(contact.id) ?? 0,
                                  title: 'Repayment Maturity Reminder',
                                  amount: contact.netExposure.abs(),
                                  dueDate: "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}",
                                ).then((_) {
                                  _loadPeopleData();
                                  setState(() {
                                    contact.maturityDate = pickedDate;
                                  });
                                  setModalState(() {});
                                }).catchError((e) {
                                  messenger.showSnackBar(
                                    SnackBar(content: Text('Error scheduling maturity: $e')),
                                  );
                                });
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFDBEAFE),
                                width: 1.5,
                              ),
                              backgroundColor: const Color(0xFFEFF6FF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              "Set Maturity",
                              style: TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isCleared
                                ? null
                                : () {
                                    final double outstanding = contact.netExposure;
                                    final String offsetType = outstanding > 0 ? 'borrowed' : 'lent';
                                    final messenger = ScaffoldMessenger.of(parentContext);
                                    final navigator = Navigator.of(context);
                                    
                                    _repository.createTransaction(
                                      personId: int.tryParse(contact.id) ?? 0,
                                      type: offsetType,
                                      amount: outstanding.abs(),
                                      date: "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}",
                                      description: 'Escrow settlement & resolution',
                                    ).then((_) {
                                      _loadPeopleData();
                                    }).catchError((e) {
                                      messenger.showSnackBar(
                                        SnackBar(content: Text('Error settling ledger: $e')),
                                      );
                                    });
                                    navigator.pop();
                                    _showCelebratoryResolution(parentContext, contact);
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              disabledBackgroundColor: Colors.grey.shade100,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              "Settle All",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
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
        );
      },
    );
  }

  void _showCelebratoryResolution(BuildContext parentContext, PeerContact contact) {
    showDialog(
      context: parentContext,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Color(0xFFECFDF5), shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 48),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Ledger Settled!",
                  style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(
                  "All accounts for \"${contact.name}\" have been fully resolved and exposure cleared in the active registry directory.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: textSub, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text("Done", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- State Calculations ---
    final int totalContacts = _contacts.length;
    
    final double netReceivables = _contacts
        .where((c) => c.netExposure > 0)
        .fold(0.0, (sum, c) => sum + c.netExposure);

    final double netPayables = _contacts
        .where((c) => c.netExposure < 0)
        .fold(0.0, (sum, c) => sum.abs() + c.netExposure.abs());

    // Filter contacts/entries for view rendering
    final List<PeerContact> filteredContacts = _contacts.where((c) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return c.name.toLowerCase().contains(q) || c.company.toLowerCase().contains(q) || c.phone.contains(q);
      }
      return true;
    }).toList();

    // Collect all global ledger entries
    final List<Map<String, dynamic>> globalLedger = [];
    for (var c in _contacts) {
      for (var e in c.entries) {
        globalLedger.add({
          'contact': c,
          'entry': e,
        });
      }
    }
    globalLedger.sort((a, b) => (b['entry'] as LedgerEntry).date.compareTo((a['entry'] as LedgerEntry).date));

    // Collect active warning maturity alerts
    final List<PeerContact> activeAlerts = _contacts.where((c) => c.maturityDate != null && c.netExposure != 0).toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: textMain, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "People Registry",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderBanner(),
            _buildStatsGrid(totalContacts, netReceivables, netPayables),
            _buildTabsAndSearch(),
            
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: CircularProgressIndicator(color: primary),
                ),
              )
            else if (_selectedTab == 'Active Directory')
              _buildActiveDirectoryList(filteredContacts)
            else if (_selectedTab == 'Global Ledger')
              _buildGlobalLedgerView(globalLedger)
            else
              _buildRepaymentAlertsView(activeAlerts),

            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.people_alt_rounded, color: primary, size: 28),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "People Network & Escrow",
                      style: TextStyle(color: textMain, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Track peer-to-peer relationships, log personal advances, track friendly loans, and set ledger alerts.",
                      style: TextStyle(color: textSub, fontSize: 12, height: 1.4, fontWeight: FontWeight.w500),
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
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => _openRecordTransactionDrawer(context),
                    icon: const Icon(Icons.receipt_long_rounded, color: primary, size: 16),
                    label: const Text("Log Transaction", style: TextStyle(color: primary, fontWeight: FontWeight.w900, fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: primary, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => _openEnrollContactDrawer(context),
                    icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 16),
                    label: const Text("Add Contact", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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

  Widget _buildStatsGrid(int totalContacts, double netReceivables, double netPayables) {
    final double netExposure = netReceivables - netPayables;
    final bool isReceivable = netExposure > 0;
    final bool isPayable = netExposure < 0;
    final bool isCleared = netExposure == 0;

    Color netColor = isReceivable
        ? const Color(0xFF10B981)
        : isPayable
            ? const Color(0xFFEF4444)
            : textMain;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, bg],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "NET NETWORK EXPOSURE",
                  style: TextStyle(
                    color: textSub,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.group_rounded, color: primary, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        "$totalContacts Contacts",
                        style: const TextStyle(
                          color: primary,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  _formatCurrency(netExposure),
                  style: TextStyle(
                    color: netColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(width: 8),
                if (!isCleared)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: netColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isReceivable ? "RECEIVABLE" : "PAYABLE",
                      style: TextStyle(
                        color: netColor,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFFECFDF5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: Color(0xFF10B981),
                          size: 14,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "RECEIVABLE (LENT)",
                              style: TextStyle(
                                color: textSub,
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(netReceivables),
                              style: const TextStyle(
                                color: Color(0xFF10B981),
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: const Color(0xFFE2E8F0),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEF2F2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_downward_rounded,
                          color: Color(0xFFEF4444),
                          size: 14,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "PAYABLE (BORROWED)",
                              style: TextStyle(
                                color: textSub,
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(netPayables),
                              style: const TextStyle(
                                color: Color(0xFFEF4444),
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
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
    );
  }

  Widget _buildTabsAndSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: ['Active Directory', 'Global Ledger', 'Repayment Alerts'].map((tab) {
                final bool isSelected = _selectedTab == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedTab = tab;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? primary.withValues(alpha: 0.12) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tab,
                        style: TextStyle(
                          color: isSelected ? primary : textSub,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade100),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      hintText: "Search registry contacts...",
                      hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 13),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const Icon(Icons.search_rounded, color: textSub, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDirectoryList(List<PeerContact> contacts) {
    if (contacts.isEmpty) {
      return _buildEmptyState("Zero network contacts found. Start adding!");
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: contacts.length,
      itemBuilder: (context, index) {
        final item = contacts[index];
        final bool isReceivable = item.netExposure > 0;
        final bool isPayable = item.netExposure < 0;

        Color tagBg = isReceivable
            ? const Color(0xFFECFDF5)
            : isPayable
                ? const Color(0xFFFEF2F2)
                : bg;
        Color tagText = isReceivable
            ? const Color(0xFF10B981)
            : isPayable
                ? const Color(0xFFEF4444)
                : textSub;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.005),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _openContactDetailSheet(context, item),
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: primary.withValues(alpha: 0.1),
                    child: Text(
                      item.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: textMain,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.role.toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF3B82F6),
                                  fontSize: 7,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${item.company}  |  ${item.phone}",
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: textSub,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatCurrency(item.netExposure),
                        style: TextStyle(
                          color: isPayable
                              ? Colors.red.shade700
                              : isReceivable
                                  ? Colors.green.shade700
                                  : textMain,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tagBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isReceivable
                              ? "RECEIVABLE"
                              : isPayable
                                  ? "PAYABLE"
                                  : "CLEARED",
                          style: TextStyle(
                            color: tagText,
                            fontSize: 7,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Color(0xFFCBD5E1),
                    size: 12,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGlobalLedgerView(List<Map<String, dynamic>> ledger) {
    if (ledger.isEmpty) {
      return _buildEmptyState("No peer transactions recorded across the network registry yet.");
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: ledger.length,
      itemBuilder: (context, index) {
        final contact = ledger[index]['contact'] as PeerContact;
        final entry = ledger[index]['entry'] as LedgerEntry;
        final bool isLent = entry.type == 'LENT';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isLent ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isLent ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  color: isLent ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  size: 14,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.description,
                      style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Party: ${contact.name} (${contact.role})  |  ${_formatDate(entry.date)}",
                      style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Text(
                "${isLent ? '+' : '-'}${_formatCurrency(entry.amount)}",
                style: TextStyle(
                  color: isLent ? Colors.green.shade700 : Colors.red.shade700,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRepaymentAlertsView(List<PeerContact> alerts) {
    if (alerts.isEmpty) {
      return _buildEmptyState("All accounts cleared! No upcoming maturity alarms scheduled.");
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final contact = alerts[index];
        final bool isReceivable = contact.netExposure > 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFFFFBEB), shape: BoxShape.circle),
                child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B), size: 16),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          contact.name,
                          style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "(${contact.role})",
                          style: const TextStyle(color: textSub, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Maturity Date: ${_formatDate(contact.maturityDate!)}",
                      style: const TextStyle(color: Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatCurrency(contact.netExposure),
                    style: TextStyle(color: isReceivable ? Colors.green.shade700 : Colors.red.shade700, fontSize: 13, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isReceivable ? "TO RECLAIM" : "TO REPAY",
                    style: TextStyle(color: isReceivable ? Colors.green.shade700 : Colors.red.shade700, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String msg) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: primary.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: const Icon(Icons.people_outline_rounded, color: primary, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            msg,
            textAlign: TextAlign.center,
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            "Enroll a new associate or log friendly advances/borrowings to activate real-time tracking.",
            textAlign: TextAlign.center,
            style: TextStyle(color: textSub, fontSize: 11, height: 1.35, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
