import 'package:flutter/material.dart';
import '../customers/screens/customers_screen.dart';
import '../suppliers/screens/suppliers_screen.dart';
import '../expenses/screens/expenses_screen.dart';
import '../gst/screens/accounting_gst_screen.dart';
import '../gst/screens/gst_tax_screen.dart';
import '../sales/screens/sales_invoice_screen.dart';
import '../sales/screens/sales_orders_screen.dart';
import '../sales/screens/pos_billing_screen.dart';
import '../purchases/screens/purchases_hub_screen.dart';
import '../purchases/screens/returns_screen.dart';
import '../receivables/screens/receivables_screen.dart';
import '../financial_plan/screens/financial_plan_screen.dart';

class FinanceRoutes {
  static const String customers = '/finance/customers';
  static const String suppliers = '/finance/suppliers';
  static const String expenses = '/finance/expenses';
  static const String accountingGst = '/finance/accounting-gst';
  static const String gstTax = '/finance/gst-tax';
  static const String salesInvoice = '/finance/sales-invoice';
  static const String salesOrders = '/finance/sales-orders';
  static const String posBilling = '/finance/pos-billing';
  static const String purchasesHub = '/finance/purchases-hub';
  static const String returns = '/finance/returns';
  static const String receivables = '/finance/receivables';
  static const String financialPlan = '/finance/financial-plan';

  static Map<String, WidgetBuilder> get routes => {
        customers: (context) => const CustomersScreen(),
        suppliers: (context) => const SuppliersScreen(),
        expenses: (context) => const ExpensesScreen(),
        accountingGst: (context) => const AccountingGstScreen(),
        gstTax: (context) => const GstTaxScreen(),
        salesInvoice: (context) => const SalesInvoiceScreen(),
        salesOrders: (context) => const SalesOrdersScreen(),
        posBilling: (context) => const POSBillingScreen(),
        purchasesHub: (context) => const PurchasesHubScreen(),
        returns: (context) => const ReturnsScreen(),
        receivables: (context) => const ReceivablesScreen(),
        financialPlan: (context) => const FinancialPlanScreen(),
      };
}
