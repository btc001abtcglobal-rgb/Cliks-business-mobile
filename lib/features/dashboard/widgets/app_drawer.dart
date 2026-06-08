import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:btc_business/shared/common_blocs/navigation/navigation_bloc.dart';
import 'package:btc_business/shared/common_blocs/navigation/navigation_event.dart';
import 'package:btc_business/core/services/api_service.dart';
import 'package:btc_business/features/public/repositories/auth_repository.dart';
import 'package:btc_business/core/navigation/screen_manager.dart';

import 'package:btc_business/features/finance/gst/screens/accounting_gst_screen.dart';
import 'package:btc_business/features/finance/expenses/screens/expenses_screen.dart';
import 'package:btc_business/features/finance/gst/screens/gst_tax_screen.dart';
import 'package:btc_business/features/finance/sales/screens/sales_invoice_screen.dart';
import 'package:btc_business/features/finance/sales/screens/sales_orders_screen.dart';
import 'package:btc_business/features/finance/customers/screens/customers_screen.dart';
import 'package:btc_business/features/finance/purchases/screens/returns_screen.dart';
import 'package:btc_business/features/finance/purchases/screens/purchases_hub_screen.dart';
import 'package:btc_business/features/finance/suppliers/screens/suppliers_screen.dart';
import 'package:btc_business/features/inventory/products/screens/products_screen.dart';
import 'package:btc_business/features/inventory/stock/screens/stocks_screen.dart';
import 'package:btc_business/features/inventory/warehouse/screens/warehouse_screen.dart';
import 'package:btc_business/features/finance/sales/screens/pos_billing_screen.dart';
import 'package:btc_business/features/people/staff/screens/staff_screen.dart';
import 'package:btc_business/features/people/attendance/screens/attendance_screen.dart';
import 'package:btc_business/features/people/payroll/screens/payroll_screen.dart';
import 'package:btc_business/features/finance/reports/screens/reports_screen.dart';
import 'package:btc_business/features/dashboard/screens/additional_drawer_screens.dart';
import 'package:btc_business/features/social/screens/social_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  static const Color primaryGreen = Color(0xFF1B6B3A);
  static const Color darkEmerald = Color(0xFF064E3B);
  static const Color neutralBg = Color(0xFFF8FAFC);
  static const Color surfaceWhite = Colors.white;
  static const Color textHighEmphasis = Color(0xFF0F172A);
  static const Color textMediumEmphasis = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: surfaceWhite,
      width: 300,
      child: const Column(
        children: [
          _DrawerHeader(),
          Expanded(
            child: _DrawerBody(),
          ),
          _DrawerFooter(),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatefulWidget {
  const _DrawerHeader();

  @override
  State<_DrawerHeader> createState() => _DrawerHeaderState();
}

class _DrawerHeaderState extends State<_DrawerHeader> {
  bool _isLoading = true;
  String _name = 'CLIKS Business';
  String _email = 'admin@cliks-softnet.com';
  String _role = 'BUSINESS';
  String _avatarUrl = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ApiService().get('/profile');
      if (response != null && response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            _name = data['name'] ?? data['username'] ?? 'CLIKS User';
            _email = data['email'] ?? '';
            _role = (data['role'] ?? 'business').toString().toUpperCase();
            _avatarUrl = data['avatar_url'] ?? '';
            _isLoading = false;
          });
        }
      } else {
        _loadFallback();
      }
    } catch (e) {
      _loadFallback();
    }
  }

  void _loadFallback() {
    final user = AuthRepository().currentUser;
    if (mounted) {
      setState(() {
        _name = user?.username ?? 'CLIKS User';
        _email = (user?.mailboxes != null && user!.mailboxes.isNotEmpty)
            ? (user.mailboxes.first.email ?? '')
            : '';
        _role = (user?.accountType ?? 'business').toString().toUpperCase();
        _isLoading = false;
      });
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'C';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        context.read<NavigationBloc>().add(NavigateTo(3)); // Navigate to Profile tab
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppDrawer.primaryGreen, AppDrawer.darkEmerald],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    backgroundImage: _avatarUrl.isNotEmpty ? NetworkImage(_avatarUrl) : null,
                    child: _avatarUrl.isEmpty
                        ? Text(
                            _getInitials(_name),
                            style: const TextStyle(
                              color: AppDrawer.primaryGreen,
                              fontWeight: FontWeight.w900,
                              fontSize: 22,
                            ),
                          )
                        : null,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, color: Color(0xFF10B981), size: 14),
                      const SizedBox(width: 6),
                      Text(
                        _role,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            else ...[
              Text(
                _name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _email,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DrawerBody extends StatelessWidget {
  const _DrawerBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      physics: const BouncingScrollPhysics(),
      children: [
        const _SectionTitle(title: "CORE DASHBOARD"),
        _NavTile(
          icon: Icons.dashboard_rounded,
          label: "Business Hub",
          isActive: true,
          onTap: () => Navigator.pop(context),
        ),
        
        const SizedBox(height: 24),
        const _SectionTitle(title: "OPERATIONS"),
        _ExpansionNavTile(
          icon: Icons.account_balance_wallet_rounded,
          label: "Finance",
          children: [
            _SubNavTile(
              label: "Accounting",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'accounting_pl',
                      () => const AccountingGstScreen(initialTab: 'P&L'),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Expenses",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'expenses_registry',
                      () => const ExpensesScreen(initialTab: 'Registry'),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "GST",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'gst_tax',
                      () => const GstTaxScreen(initialTab: 'GSTR-1'),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        _ExpansionNavTile(
          icon: Icons.shopping_cart_rounded,
          label: "Sales",
          children: [
            _SubNavTile(
              label: "Sales Invoice",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'sales_invoice',
                      () => const SalesInvoiceScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Orders",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'sales_orders',
                      () => const SalesOrdersScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Customers",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'customers',
                      () => const CustomersScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Returns",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'returns',
                      () => const ReturnsScreen(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        _ExpansionNavTile(
          icon: Icons.receipt_long_rounded,
          label: "Purchases",
          children: [
            _SubNavTile(
              label: "Purchase Invoice",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'purchases_hub',
                      () => const PurchasesHubScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Suppliers",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'suppliers',
                      () => const SuppliersScreen(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        _ExpansionNavTile(
          icon: Icons.inventory_2_rounded,
          label: "Inventory",
          children: [
            _SubNavTile(
              label: "Products",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'products',
                      () => const ProductsScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Stocks",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'stocks',
                      () => const StocksScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Warehouse",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'warehouse',
                      () => const WarehouseScreen(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        _ExpansionNavTile(
          icon: Icons.people_alt_rounded,
          label: "HR",
          children: [
            _SubNavTile(
              label: "Staff",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'staff',
                      () => const StaffScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Attendance",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'attendance',
                      () => const AttendanceScreen(),
                    ),
                  ),
                );
              },
            ),
            _SubNavTile(
              label: "Payroll",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScreenManager.getScreen(
                      'payroll',
                      () => const PayrollScreen(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        _NavTile(
          icon: Icons.point_of_sale_rounded,
          label: "POS Billing",
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'pos_billing',
                  () => const POSBillingScreen(),
                ),
              ),
            );
          },
        ),
        _NavTile(
          icon: Icons.analytics_rounded,
          label: "Reports",
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'reports',
                  () => const ReportsScreen(),
                ),
              ),
            );
          },
        ),
        _NavTile(
          icon: Icons.qr_code_scanner_rounded,
          label: "Barcode Generation",
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'barcode',
                  () => const BarcodeScreen(),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),
        const _SectionTitle(title: "SYSTEM & GROWTH"),
        _NavTile(
          icon: Icons.monetization_on_rounded,
          label: "Fin-Pro",
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'fin_pro',
                  () => const FinProScreen(),
                ),
              ),
            );
          },
        ),
        _NavTile(
          icon: Icons.campaign_rounded,
          label: "Marketing Center",
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'marketing',
                  () => const MarketingScreen(),
                ),
              ),
            );
          },
        ),
        _NavTile(
          icon: Icons.stars_rounded,
          label: "BETA Club",
          iconColor: Colors.amber,
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'social_beta',
                  () => const SocialScreen(initialTab: 2),
                ),
              ),
            );
          },
        ),
        _NavTile(
          icon: Icons.settings_rounded,
          label: "Settings",
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'settings',
                  () => const SettingsScreen(),
                ),
              ),
            );
          },
        ),
        _NavTile(
          icon: Icons.help_outline_rounded,
          label: "Helpdesk",
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScreenManager.getScreen(
                  'helpdesk',
                  () => const HelpdeskScreen(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 12, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppDrawer.textMediumEmphasis,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color? iconColor;

  const _NavTile({
    required this.icon,
    required this.label,
    this.isActive = false,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap,
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        selected: isActive,
        selectedTileColor: AppDrawer.primaryGreen.withValues(alpha: 0.08),
        leading: Icon(
          icon,
          color: isActive ? AppDrawer.primaryGreen : (iconColor ?? AppDrawer.textMediumEmphasis),
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? AppDrawer.primaryGreen : AppDrawer.textHighEmphasis,
            fontWeight: isActive ? FontWeight.w900 : FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _ExpansionNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Widget> children;

  const _ExpansionNavTile({
    required this.icon,
    required this.label,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: EdgeInsets.zero,
        leading: Icon(icon, color: AppDrawer.textMediumEmphasis, size: 22),
        title: Text(
          label,
          style: const TextStyle(
            color: AppDrawer.textHighEmphasis,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        children: children,
      ),
    );
  }
}

class _SubNavTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SubNavTile({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.only(left: 56, right: 16),
      title: Text(
        label,
        style: const TextStyle(
          color: AppDrawer.textMediumEmphasis,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: AppDrawer.neutralBg,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "CLIKS BUS",
                style: TextStyle(
                  color: AppDrawer.textHighEmphasis,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 1,
                ),
              ),
              Text(
                "App Version 2.4.0",
                style: TextStyle(
                  color: AppDrawer.textMediumEmphasis,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 24),
            tooltip: "Sign Out",
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Sign Out", style: TextStyle(fontWeight: FontWeight.w900)),
                  content: const Text("Are you sure you want to sign out of your corporate session?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text("Sign Out", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await AuthRepository().logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
