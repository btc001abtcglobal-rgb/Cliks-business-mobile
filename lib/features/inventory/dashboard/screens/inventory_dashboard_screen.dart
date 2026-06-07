// inventory_screen.dart
import 'package:flutter/material.dart';

class InventoryDashboardScreen extends StatelessWidget {
  const InventoryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inventory")),
      body: const Center(child: Text("Inventory Screen Content")),
    );
  }
}
