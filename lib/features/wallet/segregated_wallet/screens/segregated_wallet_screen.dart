import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../bloc/segregated_wallet_bloc.dart';
import '../bloc/segregated_wallet_event.dart';
import '../bloc/segregated_wallet_state.dart';
import '../models/segregated_wallet.dart';

class SegregatedWalletScreen extends StatefulWidget {
  const SegregatedWalletScreen({super.key});

  @override
  State<SegregatedWalletScreen> createState() => _SegregatedWalletScreenState();
}

class _SegregatedWalletScreenState extends State<SegregatedWalletScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SegregatedWalletBloc>().add(LoadWallets());
    });
  }

  // --- Design Tokens ---
  static const Color primary = Color(0xFF1B6B3A);
  static const Color accent = Color(0xFF10B981);
  static const Color bg = Color(0xFFF9FAFB);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  // --- Custom Indian Rupee Formatter ---
  String _formatRupee(double amount) {
    int amt = amount.toInt();
    String str = amt.toString();
    if (str.length <= 3) return '₹$str';

    String lastThree = str.substring(str.length - 3);
    String remaining = str.substring(0, str.length - 3);

    RegExp reg = RegExp(r'(\d+?)(?=(\d{2})+(?!\d))');
    String formattedRemaining = remaining.replaceAllMapped(reg, (Match m) => '${m[1]},');

    return '₹$formattedRemaining,$lastThree';
  }

  // --- Add Wallet Event ---
  void _openSetupTargetWalletDrawer(BuildContext parentContext) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController targetController = TextEditingController(text: "5000");
    final TextEditingController noteController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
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
                            "Setup Target Wallet",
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
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close_rounded, size: 18, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Purpose / Item Name Input
                      const Text(
                        "PURPOSE / ITEM NAME",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.words,
                          style: const TextStyle(
                            color: textMain,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a purpose or name';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            hintText: "e.g. Tax Reserve, Annual Licensing",
                            hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Target Cap Input
                      const Text(
                        "TARGET CAP AMOUNT (INR)",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: TextFormField(
                          controller: targetController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            color: textMain,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a target amount';
                            }
                            final double? target = double.tryParse(value.trim());
                            if (target == null || target <= 0) {
                              return 'Please enter a valid amount greater than 0';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            prefixText: "₹ ",
                            prefixStyle: TextStyle(
                              color: primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                            border: InputBorder.none,
                            hintText: "5000",
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Quick Select Target Chips
                      Row(
                        children: [5000.0, 10000.0, 50000.0, 100000.0].map((quickTarget) {
                          final double currentInput = double.tryParse(targetController.text) ?? 0.0;
                          final bool isSelected = currentInput == quickTarget;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    targetController.text = quickTarget.toStringAsFixed(0);
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? primary.withValues(alpha: 0.1) : Colors.white,
                                    border: Border.all(
                                      color: isSelected ? primary : Colors.grey.shade200,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "₹${quickTarget.toInt() ~/ 1000}K",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: isSelected ? primary : textMain,
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Descriptive Notes
                      const Text(
                        "DESCRIPTIVE NOTES",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: TextFormField(
                          controller: noteController,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 2,
                          style: const TextStyle(
                            color: textMain,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            hintText: "Brief rationale for this segregation...",
                            hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Activate Isolated Container Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final String name = nameController.text.trim();
                              final double target = double.parse(targetController.text.trim());
                              final String desc = noteController.text.trim();

                              final newWallet = SegregatedWallet(
                                id: const Uuid().v4(),
                                name: name,
                                description: desc,
                                targetAmount: target,
                                currentAmount: 0.0,
                              );

                              parentContext.read<SegregatedWalletBloc>().add(AddWallet(newWallet));
                              Navigator.pop(context);

                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Setup target container "$name" successfully!',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: primary,
                                  behavior: SnackBarBehavior.fixed,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Activate Isolated Container",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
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

  // --- Add Cash / Fund Segregation Event ---
  void _openAddCashDrawer(BuildContext parentContext, SegregatedWallet wallet) {
    final TextEditingController fundController = TextEditingController(text: "500");
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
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
                            "Fund Segregation",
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
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close_rounded, size: 18, color: textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Targeted Wallet Banner
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.track_changes, color: primary, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "TARGETING WALLET",
                                    style: TextStyle(
                                      color: textSub,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    wallet.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: textMain,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Allocation Value Input
                      const Text(
                        "ALLOCATION VALUE (INR)",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: TextFormField(
                          controller: fundController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            color: textMain,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter allocation amount';
                            }
                            final double? amt = double.tryParse(value.trim());
                            if (amt == null || amt <= 0) {
                              return 'Please enter a valid amount greater than 0';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            prefixText: "₹ ",
                            prefixStyle: TextStyle(
                              color: primary,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                            border: InputBorder.none,
                            hintText: "100",
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Quick select allocation chips
                      Row(
                        children: [500.0, 1000.0, 5000.0, 10000.0].map((quickAmt) {
                          final double currentInput = double.tryParse(fundController.text) ?? 0.0;
                          final bool isSelected = currentInput == quickAmt;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    fundController.text = quickAmt.toStringAsFixed(0);
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? primary.withValues(alpha: 0.1) : Colors.white,
                                    border: Border.all(
                                      color: isSelected ? primary : Colors.grey.shade200,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "+₹${quickAmt.toInt()}",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: isSelected ? primary : textMain,
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "ⓘ Money is transferred from standard operational funds.",
                        style: TextStyle(
                          color: textSub,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Execute Push Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final double amount = double.parse(fundController.text.trim());

                              parentContext.read<SegregatedWalletBloc>().add(
                                AddFunds(wallet.id, amount, note: "Manual Target Allocation Push"),
                              );
                              Navigator.pop(context);

                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Allocated ${_formatRupee(amount)} to "${wallet.name}" successfully!',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: primary,
                                  behavior: SnackBarBehavior.fixed,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 0,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Execute Push",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                            ],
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

  // --- Display Transactions History Sheet ---
  void _openLedgerDrawer(BuildContext parentContext, SegregatedWallet wallet) {
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "${wallet.name} Logs",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textMain,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: textSub),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (wallet.transactions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_rounded, color: Colors.grey.shade200, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        "No Allocation Logs",
                        style: TextStyle(color: textMain, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Allocate cash to this target container to see logs.",
                        style: TextStyle(color: textSub, fontSize: 12),
                      ),
                    ],
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: wallet.transactions.length,
                    itemBuilder: (context, index) {
                      final tx = wallet.transactions[index];
                      final isAdd = tx.type == 'add';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isAdd
                                          ? const Color(0xFFD1FAE5)
                                          : const Color(0xFFFEE2E2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isAdd ? Icons.south_west_rounded : Icons.north_east_rounded,
                                      size: 14,
                                      color: isAdd ? const Color(0xFF065F46) : const Color(0xFF991B1B),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tx.note ?? (isAdd ? "Cash Pushed" : "Cash Claimed"),
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: textMain,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "${tx.date.day}/${tx.date.month}/${tx.date.year} • ${tx.date.hour.toString().padLeft(2, '0')}:${tx.date.minute.toString().padLeft(2, '0')}",
                                          style: const TextStyle(color: textSub, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "${isAdd ? "+" : "-"} ${_formatRupee(tx.amount)}",
                              style: TextStyle(
                                color: isAdd ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // --- Confirm Delete Wallet Dialog ---
  void _confirmDeleteWallet(BuildContext parentContext, SegregatedWallet wallet) {
    showDialog(
      context: parentContext,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text(
                "Delete Container?",
                style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ],
          ),
          content: Text(
            "Are you sure you want to delete \"${wallet.name}\"? This action isolates these targets and cannot be undone.",
            style: const TextStyle(color: textSub, fontSize: 14, height: 1.4),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: textSub, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                parentContext.read<SegregatedWalletBloc>().add(DeleteWallet(wallet.id));
                Navigator.pop(context);

                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(
                    content: Text('Target wallet "${wallet.name}" deleted successfully.'),
                    backgroundColor: Colors.red.shade800,
                    behavior: SnackBarBehavior.fixed,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
          "Segregated Buckets",
          style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<SegregatedWalletBloc, SegregatedWalletState>(
        builder: (context, state) {
          List<SegregatedWallet> wallets = [];

          if (state is WalletsLoaded) {
            wallets = state.wallets;
          }

          // Calculate statistics
          final int activeCount = wallets.length;
          final double totalIsolated = wallets.fold(0.0, (sum, w) => sum + w.currentAmount);
          final double goalCompletion = wallets.fold(0.0, (sum, w) => sum + w.targetAmount);
          final int accomplishmentRate = goalCompletion == 0
              ? 0
              : ((totalIsolated / goalCompletion) * 100).clamp(0.0, 100.0).round();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildObsidianSummaryBanner(context, activeCount, totalIsolated, goalCompletion, accomplishmentRate),
                if (wallets.isEmpty)
                  _buildEmptyState(context)
                else
                  _buildWalletsList(context, wallets),
                const SizedBox(height: 120),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildObsidianSummaryBanner(
    BuildContext context,
    int activeCount,
    double totalIsolated,
    double goalCompletion,
    int accomplishmentRate,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F172A), // Luxury Slate Black
            Color(0xFF1E293B),
            Color(0xFF020617),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0xFF10B981).withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            // Abstract neon green radial orb glow in top right
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF10B981).withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: Color(0xFF10B981),
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "CAPITAL SECURITY",
                            style: TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "$activeCount ${activeCount == 1 ? 'Bucket' : 'Buckets'}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Stored aggregate balance
                  const Text(
                    "TOTAL SEGREGATED FUNDS",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatRupee(totalIsolated),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats row underneath (100% responsive, never overflows!)
                  Container(
                    height: 1,
                    color: Colors.white10,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildObsidianStatColumn("Accomplished", "$accomplishmentRate%"),
                      _buildObsidianStatColumn("Overall Target", _formatRupee(goalCompletion)),
                      _buildObsidianStatColumn("System Mode", "Isolated"),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Premium Create Bucket Button inside the card header
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _openSetupTargetWalletDrawer(context),
                      icon: const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                      label: const Text(
                        "Setup Purpose Bucket",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 1,
                          ),
                        ),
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

  Widget _buildObsidianStatColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Colors.white30,
            fontSize: 8,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.account_balance_wallet_rounded, color: primary, size: 36),
          ),
          const SizedBox(height: 20),
          const Text(
            "No Segregated Wallets",
            style: TextStyle(
              color: textMain,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Setup isolated purpose-driven buckets! For example, reserve money sequentially to buy future equipment, specialized stationery, or tax deposits.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textSub,
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => _openSetupTargetWalletDrawer(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                "Create First Segregated Wallet",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletsList(BuildContext outerContext, List<SegregatedWallet> wallets) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: wallets.length,
        itemBuilder: (context, index) {
          final wallet = wallets[index];
          final progress = wallet.targetAmount == 0
              ? 0.0
              : (wallet.currentAmount / wallet.targetAmount).clamp(0.0, 1.0);
          final int percent = (progress * 100).round();
          final bool isComplete = percent >= 100;

          return Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.015),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row: Title & Action Icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              wallet.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: textMain,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Dynamic State Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isComplete ? const Color(0xFFD1FAE5) : const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isComplete ? Icons.stars_rounded : Icons.eco_rounded,
                                  size: 10,
                                  color: isComplete ? const Color(0xFF047857) : const Color(0xFFD97706),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isComplete ? "COMPLETED" : "SAVING",
                                  style: TextStyle(
                                    color: isComplete ? const Color(0xFF047857) : const Color(0xFFD97706),
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _openLedgerDrawer(outerContext, wallet),
                          icon: const Icon(Icons.history_rounded, color: textSub, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          onPressed: () => _confirmDeleteWallet(outerContext, wallet),
                          icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Description Notes
                Text(
                  wallet.description.isEmpty
                      ? "No additional rationales defined for this isolated bucket."
                      : wallet.description,
                  style: const TextStyle(
                    color: textSub,
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 20),

                // Saved Allocated clean Box metrics
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Saved Capital",
                              style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatRupee(wallet.currentAmount),
                              style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 24,
                        color: Colors.grey.shade200,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Target ceiling",
                              style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatRupee(wallet.targetAmount),
                              style: const TextStyle(color: textMain, fontSize: 15, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Goal Status Progress Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Target Progress",
                      style: TextStyle(
                        color: textSub,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "$percent%",
                      style: const TextStyle(
                        color: primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: const AlwaysStoppedAnimation<Color>(accent),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 20),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () => _openAddCashDrawer(outerContext, wallet),
                          icon: const Icon(Icons.add_rounded, color: primary, size: 16),
                          label: const Text(
                            "Allocate Cash",
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFECFDF5),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: isComplete
                              ? () {
                                  outerContext.read<SegregatedWalletBloc>().add(
                                        ClaimFunds(
                                          wallet.id,
                                          wallet.currentAmount,
                                        ),
                                      );
                                  ScaffoldMessenger.of(outerContext).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              'Successfully claimed segregated capital of ${_formatRupee(wallet.currentAmount)} from "${wallet.name}"!',
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: primary,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                }
                              : null,
                          icon: Icon(
                            isComplete ? Icons.verified_user_rounded : Icons.lock_outline_rounded,
                            color: isComplete ? Colors.white : textSub,
                            size: 14,
                          ),
                          label: Text(
                            "Claim Capital",
                            style: TextStyle(
                              color: isComplete ? Colors.white : textSub,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isComplete ? primary : Colors.grey.shade100,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
