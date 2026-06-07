import 'package:flutter/material.dart';
import '../products/screens/products_screen.dart';
import '../stock/screens/stocks_screen.dart';
import '../warehouse/screens/warehouse_screen.dart';

class InventoryRoutes {
  static const String products = '/inventory/products';
  static const String stock = '/inventory/stock';
  static const String warehouse = '/inventory/warehouse';

  static Map<String, WidgetBuilder> get routes => {
        products: (context) => const ProductsScreen(),
        stock: (context) => const StocksScreen(),
        warehouse: (context) => const WarehouseScreen(),
      };
}
