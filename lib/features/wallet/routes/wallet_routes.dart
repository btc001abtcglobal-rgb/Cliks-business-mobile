import 'package:flutter/material.dart';
import '../dashboard/screens/payments_hub_screen.dart';
import '../dashboard/screens/wallet_dashboard_screen.dart';
import '../segregated_wallet/screens/segregated_wallet_screen.dart';
import '../segregation/screens/segregation_screen.dart';

class WalletRoutes {
  static const String paymentsHub = '/wallet/payments-hub';
  static const String dashboard = '/wallet/dashboard';
  static const String segregatedWallet = '/wallet/segregated-wallet';
  static const String segregation = '/wallet/segregation';

  static Map<String, WidgetBuilder> get routes => {
        paymentsHub: (context) => const PaymentsHubScreen(),
        dashboard: (context) => const WalletDashboardScreen(),
        segregatedWallet: (context) => const SegregatedWalletScreen(),
        segregation: (context) => const SegregationScreen(),
      };
}
