import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/split_collect_bloc.dart';
import '../bloc/split_collect_event.dart';

class CreateSplitExpenseSheet extends StatefulWidget {
  const CreateSplitExpenseSheet({super.key});

  @override
  State<CreateSplitExpenseSheet> createState() => _CreateSplitExpenseSheetState();
}

class _CreateSplitExpenseSheetState extends State<CreateSplitExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  String _paidBy = "You";
  DateTime _selectedDate = DateTime.now();
  String _splitType = "equal";

  final List<Map<String, dynamic>> _participants = [];
  bool _isSubmitting = false;

  static const Color primary = Color(0xFF1B6B3A);
  static const Color secondary = Color(0xFF10B981);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _addPartnerRow();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    for (var p in _participants) {
      p['nameController'].dispose();
      p['valueController'].dispose();
    }
    super.dispose();
  }

  void _addPartnerRow() {
    setState(() {
      _participants.add({
        'nameController': TextEditingController(),
        'valueController': TextEditingController(),
      });
    });
  }

  void _removePartnerRow(int index) {
    if (_participants.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Include at least one partner to split with"), backgroundColor: Colors.amber),
      );
      return;
    }
    setState(() {
      final removed = _participants.removeAt(index);
      removed['nameController'].dispose();
      removed['valueController'].dispose();
    });
  }

  List<Map<String, dynamic>> _calculateLivePreview() {
    final double totalAmt = double.tryParse(_amountController.text) ?? 0.0;
    if (totalAmt <= 0 || _participants.isEmpty) return [];

    List<Map<String, dynamic>> previewList = [];

    if (_splitType == 'equal') {
      final int count = _participants.length + 1;
      final double share = totalAmt / count;
      for (var p in _participants) {
        final name = p['nameController'].text.trim();
        previewList.add({
          'name': name.isEmpty ? 'Partner' : name,
          'shareAmount': double.parse(share.toStringAsFixed(2)),
          'isSelf': false,
        });
      }
      previewList.add({
        'name': 'You',
        'shareAmount': double.parse(share.toStringAsFixed(2)),
        'isSelf': true,
      });
    } else if (_splitType == 'exact') {
      double sumOthers = 0.0;
      for (var p in _participants) {
        final name = p['nameController'].text.trim();
        final double share = double.tryParse(p['valueController'].text) ?? 0.0;
        sumOthers += share;
        previewList.add({
          'name': name.isEmpty ? 'Partner' : name,
          'shareAmount': share,
          'isSelf': false,
        });
      }
      final double hostPortion = totalAmt - sumOthers;
      previewList.add({
        'name': 'You',
        'shareAmount': hostPortion < 0 ? 0.0 : double.parse(hostPortion.toStringAsFixed(2)),
        'isSelf': true,
      });
    } else if (_splitType == 'percentage') {
      double sumPct = 0.0;
      for (var p in _participants) {
        final name = p['nameController'].text.trim();
        final double pct = double.tryParse(p['valueController'].text) ?? 0.0;
        sumPct += pct;
        final double share = (pct / 100.0) * totalAmt;
        previewList.add({
          'name': name.isEmpty ? 'Partner' : name,
          'shareAmount': double.parse(share.toStringAsFixed(2)),
          'isSelf': false,
        });
      }
      final double hostPct = 100.0 - sumPct;
      final double shareSelf = (hostPct < 0 ? 0.0 : hostPct / 100.0) * totalAmt;
      previewList.add({
        'name': 'You',
        'shareAmount': double.parse(shareSelf.toStringAsFixed(2)),
        'isSelf': true,
      });
    } else if (_splitType == 'shares') {
      double sumSharesOthers = 0.0;
      List<double> individualShares = [];
      for (var p in _participants) {
        final double s = double.tryParse(p['valueController'].text) ?? 0.0;
        sumSharesOthers += s;
        individualShares.add(s);
      }
      final double totalShares = sumSharesOthers + 1.0;
      for (int i = 0; i < _participants.length; i++) {
        final name = _participants[i]['nameController'].text.trim();
        final double shareAmt = (individualShares[i] / totalShares) * totalAmt;
        previewList.add({
          'name': name.isEmpty ? 'Partner' : name,
          'shareAmount': double.parse(shareAmt.toStringAsFixed(2)),
          'isSelf': false,
        });
      }
      final double shareSelf = (1.0 / totalShares) * totalAmt;
      previewList.add({
        'name': 'You',
        'shareAmount': double.parse(shareSelf.toStringAsFixed(2)),
        'isSelf': true,
      });
    }

    return previewList;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final double totalAmt = double.tryParse(_amountController.text) ?? 0.0;
    if (totalAmt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid bill amount"), backgroundColor: Colors.amber),
      );
      return;
    }

    final preview = _calculateLivePreview();
    final participantsPayload = preview.where((p) => !p['isSelf']).map((p) {
      return {
        'name': p['name'],
        'share_amount': p['shareAmount'],
      };
    }).toList();

    if (participantsPayload.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please allocate portions to at least one partner"), backgroundColor: Colors.amber),
      );
      return;
    }

    if (_splitType == 'exact') {
      final double sumOthers = participantsPayload.fold(0.0, (sum, p) => sum + (p['share_amount'] as double));
      if (sumOthers > totalAmt) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Co-owner exact shares cannot exceed total bill amount"), backgroundColor: Colors.amber),
        );
        return;
      }
    }

    if (_splitType == 'percentage') {
      double sumPct = 0.0;
      for (var p in _participants) {
        sumPct += double.tryParse(p['valueController'].text) ?? 0.0;
      }
      if (sumPct > 100.0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cumulative percentage shares cannot exceed 100%"), backgroundColor: Colors.amber),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);

    try {
      context.read<SplitCollectBloc>().add(
            CreateSplitExpenseEvent(
              title: _titleController.text.trim(),
              totalAmount: totalAmt,
              date: DateFormat('yyyy-MM-dd').format(_selectedDate),
              splitType: _splitType,
              paidBy: _paidBy,
              participants: participantsPayload,
            ),
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Revenue / Expense split ticket committed!"),
          backgroundColor: Color(0xFF1B6B3A),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save ticket: $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _calculateLivePreview();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Initiate Collective Split",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF064E3B)),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  const Text("TICKET INFO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textSub)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: "Payment Narrative",
                      hintText: "e.g. Agency costs, Server fee",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.description_outlined),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: "Amount (₹)",
                            hintText: "0.00",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: const Icon(Icons.attach_money_rounded),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _paidBy,
                          decoration: InputDecoration(
                            labelText: "Primary Payer",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          items: const [
                            DropdownMenuItem(value: "You", child: Text("You (Main)")),
                            DropdownMenuItem(value: "Associate", child: Text("Associate")),
                          ],
                          onChanged: (val) => setState(() => _paidBy = val ?? "You"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2025),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, size: 18, color: textSub),
                              const SizedBox(width: 8),
                              const Text("Split Date", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),
                          Text(
                            DateFormat('dd MMMM yyyy').format(_selectedDate),
                            style: const TextStyle(fontWeight: FontWeight.w900, color: primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text("PROTOCOL / SPLIT TYPE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textSub)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildProtocolOption('equal', "Equally", Icons.groups_rounded),
                      _buildProtocolOption('exact', "Exact", Icons.tag_rounded),
                      _buildProtocolOption('percentage', "Percent", Icons.percent_rounded),
                      _buildProtocolOption('shares', "Shares", Icons.pie_chart_rounded),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("PARTNERS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textSub)),
                      TextButton.icon(
                        onPressed: _addPartnerRow,
                        icon: const Icon(Icons.add, size: 14, color: secondary),
                        label: const Text("Add Partner", style: TextStyle(color: secondary, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(_participants.length, (index) {
                    final p = _participants[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: p['nameController'],
                              decoration: const InputDecoration(
                                labelText: "Associate Name",
                                hintText: "e.g. Acme Agency",
                                isDense: true,
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                            ),
                          ),
                          if (_splitType != 'equal') ...[
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: p['valueController'],
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: _splitType == 'percentage'
                                      ? "Portion %"
                                      : _splitType == 'exact'
                                          ? "Exact ₹"
                                          : "Shares",
                                  isDense: true,
                                ),
                                onChanged: (_) => setState(() {}),
                                validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                              ),
                            ),
                          ],
                          const SizedBox(width: 6),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                            onPressed: () => _removePartnerRow(index),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  if (preview.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "CALCULATIONS BREAKDOWN PREVIEW",
                            style: TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 12),
                          ...preview.map((p) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${p['name']} ${p['isSelf'] ? '(You)' : ''}",
                                    style: TextStyle(
                                      color: p['isSelf'] ? const Color(0xFF34D399) : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    "₹${p['shareAmount']}",
                                    style: TextStyle(
                                      color: p['isSelf'] ? const Color(0xFF34D399) : const Color(0xFF38BDF8),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const Divider(color: Colors.white24, height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Manifested Bill",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                "₹${preview.fold(0.0, (sum, item) => sum + (item['shareAmount'] as double))}",
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, -4)),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: secondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                        : const Text("Commit Split", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProtocolOption(String type, String label, IconData icon) {
    final isSel = _splitType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _splitType = type),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSel ? Colors.white : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSel ? primary : Colors.grey.shade200, width: isSel ? 2 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSel ? primary : textSub, size: 20),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSel ? primary : textMain,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
