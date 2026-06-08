import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:btc_business/shared/common_blocs/navigation/navigation_bloc.dart';
import 'package:btc_business/shared/common_blocs/navigation/navigation_event.dart';
import 'package:btc_business/shared/common_blocs/navigation/navigation_state.dart';

import 'package:btc_business/features/dashboard/screens/dashboard_screen.dart';
import 'package:btc_business/features/wallet/dashboard/screens/payments_hub_screen.dart';
import 'package:btc_business/features/social/screens/social_screen.dart';
import 'package:btc_business/features/profile/screens/profile_screen.dart';
import 'package:btc_business/shared/widgets/navigation/floating_bottom_nav_bar.dart';
import 'package:btc_business/features/dashboard/widgets/app_drawer.dart';
import 'package:btc_business/features/wallet/segregated_wallet/bloc/segregated_wallet_bloc.dart';
import 'package:btc_business/features/wallet/segregated_wallet/bloc/segregated_wallet_event.dart';
import 'package:btc_business/core/routes/app_routes.dart';
import 'package:btc_business/features/public/screens/splash_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final List<Widget> pages = [
    const DashboardScreen(),
    const PaymentsHubScreen(),
    const SocialScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NavigationBloc>(
          create: (_) => NavigationBloc(),
        ),
        BlocProvider<SegregatedWalletBloc>(
          create: (_) => SegregatedWalletBloc()..add(LoadWallets()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CLIKS Business',
        onGenerateRoute: (settings) {
          if (settings.name == '/home') {
            return MaterialPageRoute(
              builder: (_) => BlocBuilder<NavigationBloc, NavigationState>(
                builder: (context, state) {
                  return Scaffold(
                    extendBody: true,
                    drawer: const AppDrawer(),
                    body: IndexedStack(
                      index: state.selectedIndex,
                      children: pages,
                    ),
                    bottomNavigationBar: FloatingBottomNavBar(
                      currentIndex: state.selectedIndex,
                      onTap: (index) {
                        context.read<NavigationBloc>().add(NavigateTo(index));
                      },
                    ),
                  );
                },
              ),
            );
          }
          return AppRoutes.onGenerateRoute(settings);
        },
        theme: ThemeData(
          primaryColor: const Color(0xFF1B6B3A),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B6B3A)),
          useMaterial3: true,
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
