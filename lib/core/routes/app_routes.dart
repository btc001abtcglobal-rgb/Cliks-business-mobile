import 'package:flutter/material.dart';
import 'package:btc_business/features/finance/routes/finance_routes.dart';
import 'package:btc_business/features/inventory/routes/inventory_routes.dart';
import 'package:btc_business/features/people/routes/people_routes.dart';
import 'package:btc_business/features/wallet/routes/wallet_routes.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> get routes {
    return {
      ...FinanceRoutes.routes,
      ...InventoryRoutes.routes,
      ...PeopleRoutes.routes,
      ...WalletRoutes.routes,
    };
  }
  
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final builder = routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(
        builder: builder,
        settings: settings,
      );
    }
    return null;
  }
}
