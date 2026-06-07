import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/segregation_bloc.dart';
import '../bloc/segregation_event.dart';
import '../models/allocation_item.dart';
import '../models/split_strategy.dart';

class CreateStrategySheet extends StatefulWidget {
  const CreateStrategySheet({super.key});

  @override
  State<CreateStrategySheet> createState() => _CreateStrategySheetState();
}

class _CreateStrategySheetState extends State<CreateStrategySheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  final List<Map<String, dynamic>> _allocations = [];
  bool _isSubmitting = false;

  static const Color primaryColor = Color(0xFF1B6B3A);
  static const Color secondaryColor = Color(0xFF10B981);
  static const Color textMain = Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    _addAllocationRow();
    _addAllocationRow();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    for (var alloc in _allocations) {
      alloc['labelController'].dispose();
      alloc['percentController'].dispose();
      alloc['notesController'].dispose();
    }
    super.dispose();
  }

  void _addAllocationRow() {
    setState(() {
      _allocations.add({
        'labelController': TextEditingController(),
        'percentController': TextEditingController(text: _allocations.isEmpty ? '60' : '40'),
        'notesController': TextEditingController(),
      });
    });
  }

  void _removeAllocationRow(int index) {
    if (_allocations.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least one allocation row is required'),
          backgroundColor: Colors.amber,
        ),
      );
      return;
    }
    setState(() {
      final removed = _allocations.removeAt(index);
      removed['labelController'].dispose();
      removed['percentController'].dispose();
      removed['notesController'].dispose();
    });
  }

  int _calculateTotalPercent() {
    int total = 0;
    for (var alloc in _allocations) {
      final val = int.tryParse(alloc['percentController'].text) ?? 0;
      total += val;
    }
    return total;
  }

  void _submitStrategy() {
    if (!_formKey.currentState!.validate()) return;

    final total = _calculateTotalPercent();
    if (total != 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Total allocation must be exactly 100% (currently $total%)'),
          backgroundColor: Colors.amber.shade800,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final List<AllocationItem> payloadAllocations = _allocations.map((alloc) {
        return AllocationItem(
          label: alloc['labelController'].text.trim(),
          percentage: int.tryParse(alloc['percentController'].text) ?? 0,
          notes: alloc['notesController'].text.trim(),
        );
      }).toList();

      final strategy = SplitStrategy(
        id: null,
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        ruleType: 'percentage',
        allocations: payloadAllocations,
      );

      context.read<SegregationBloc>().add(CreateSegregationStrategy(strategy));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Revenue segregation strategy created successfully'),
          backgroundColor: primaryColor,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save strategy: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPercent = _calculateTotalPercent();
    final isTotalCorrect = totalPercent == 100;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            "Create Split Policy",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    const Text(
                      "Policy Info",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textMain),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: "Strategy Name",
                        hintText: "e.g. Standard Split Ratios",
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter strategy name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      decoration: InputDecoration(
                        labelText: "Description",
                        hintText: "Brief purpose of these split ratios",
                        prefixIcon: const Icon(Icons.description_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Allocations",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textMain),
                        ),
                        TextButton.icon(
                          onPressed: _addAllocationRow,
                          icon: const Icon(Icons.add, size: 18, color: secondaryColor),
                          label: const Text(
                            "Add Row",
                            style: TextStyle(color: secondaryColor, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(_allocations.length, (index) {
                      return _buildAllocationRow(index);
                    }),
                    const SizedBox(height: 20),
                    _buildTotalAllocationStatusCard(totalPercent, isTotalCorrect),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade100,
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                        child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting || !isTotalCorrect ? null : _submitStrategy,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: secondaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          disabledBackgroundColor: Colors.grey.shade200,
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                              )
                            : const Text(
                                "Save Strategy",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllocationRow(int index) {
    final alloc = _allocations[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: alloc['labelController'],
                  decoration: const InputDecoration(
                    labelText: "Label / Category",
                    hintText: "e.g. Tax, Operations",
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: alloc['percentController'],
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Split %",
                    suffixText: "%",
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  ),
                  onChanged: (val) {
                    setState(() {});
                  },
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Required';
                    }
                    final parsed = int.tryParse(val);
                    if (parsed == null || parsed <= 0 || parsed > 100) {
                      return '1-100';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                onPressed: () => _removeAllocationRow(index),
              )
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: alloc['notesController'],
            decoration: const InputDecoration(
              labelText: "Notes (Optional)",
              hintText: "Describe split target purpose",
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalAllocationStatusCard(int total, bool correct) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: correct ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: correct ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Allocation Sum",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textMain),
              ),
              Text(
                "$total%",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: correct ? primaryColor : Colors.amber.shade900,
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle : Icons.warning_amber_rounded,
                color: correct ? primaryColor : Colors.amber.shade900,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  correct
                      ? "Perfect! Total split is exactly 100%. Ready to save strategy."
                      : "Allocation total must equal exactly 100%. Adjust percentage splits.",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: correct ? const Color(0xFF065F46) : Colors.amber.shade900,
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
