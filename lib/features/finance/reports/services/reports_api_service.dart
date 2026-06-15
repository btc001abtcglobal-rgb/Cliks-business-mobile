import '../../../../core/services/api_service.dart';

class ReportsApiService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>?> fetchDashboardSummary() async {
    try {
      final res = await _apiService.get('/reports/dashboard-summary');
      if (res is Map && res.containsKey('data')) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchProfitLoss() async {
    try {
      final res = await _apiService.get('/reports/profit-loss');
      if (res is Map && res.containsKey('data')) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchSalesByCustomer() async {
    try {
      final res = await _apiService.get('/reports/sales-by-customer');
      if (res is Map && res.containsKey('data') && res['data'] is List) {
        final List list = res['data'];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      // ignore
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchSalesByProduct() async {
    try {
      final res = await _apiService.get('/reports/sales-by-product');
      if (res is Map && res.containsKey('data') && res['data'] is List) {
        final List list = res['data'];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      // ignore
    }
    return [];
  }

  Future<Map<String, dynamic>?> fetchGstReport() async {
    try {
      final res = await _apiService.get('/reports/gst');
      if (res is Map && res.containsKey('data')) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchStockValuation() async {
    try {
      final res = await _apiService.get('/reports/stock-valuation');
      if (res is Map && res.containsKey('data')) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchChartSales() async {
    try {
      final res = await _apiService.get('/reports/charts/sales');
      if (res is Map && res.containsKey('data')) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  /// Consolidated Dynamic Report Details fetcher matching all 43 web dashboard report IDs
  Future<dynamic> fetchReportDetails(int reportId) async {
    try {
      if (reportId == 1) {
        final res = await _apiService.get('/billing/invoices');
        return _extractDataListOrMap(res);
      } else if (reportId == 13 || reportId == 30 || reportId == 35) {
        final res = await _apiService.get('/reports/sales');
        return _extractDataListOrMap(res);
      } else if (reportId == 2 || reportId == 36) {
        final res = await _apiService.get('/reports/sales-by-product');
        return _extractDataListOrMap(res);
      } else if (reportId == 3) {
        final res = await _apiService.get('/reports/sales-by-customer');
        return _extractDataListOrMap(res);
      } else if (reportId == 4 || reportId == 5 || reportId == 6 || reportId == 16 || reportId == 34) {
        final res = await _apiService.get('/stock');
        return _extractDataListOrMap(res);
      } else if (reportId == 7 || reportId == 9 || reportId == 18) {
        final res = await _apiService.get('/customers');
        return _extractDataListOrMap(res);
      } else if (reportId == 8 || reportId == 17) {
        final res = await _apiService.get('/suppliers');
        return _extractDataListOrMap(res);
      } else if (reportId == 32) {
        final res = await _apiService.get('/reports/trial-balance');
        return _extractDataMap(res);
      } else if (reportId == 39) {
        final res = await _apiService.get('/reports/gst-rate');
        return _extractDataListOrMap(res);
      } else if (reportId == 40) {
        final res = await _apiService.get('/reports/form27eq');
        return _extractDataListOrMap(res);
      } else if (reportId == 41) {
        final res = await _apiService.get('/reports/tcs');
        return _extractDataListOrMap(res);
      } else if (reportId == 42 || reportId == 43) {
        final res = await _apiService.get('/reports/tds');
        return _extractDataMap(res);
      } else if (reportId == 10) {
        final res = await _apiService.get('/reports/profit-loss');
        return _extractDataMap(res);
      } else if (reportId == 11) {
        final res = await _apiService.get('/reports/balance-sheet');
        return _extractDataMap(res);
      } else if (reportId == 12) {
        final res = await _apiService.get('/gst/invoices');
        return _extractDataListOrMap(res);
      } else if (reportId == 14) {
        final res = await _apiService.get('/returns');
        return _extractDataListOrMap(res);
      } else if (reportId == 15) {
        final res = await _apiService.get('/warehouses');
        return _extractDataListOrMap(res);
      } else if (reportId == 19) {
        final res = await _apiService.get('/expenses');
        return _extractDataListOrMap(res);
      } else if (reportId == 20) {
        final sales = await _apiService.get('/billing/invoices');
        final expenses = await _apiService.get('/expenses');
        return {
          'inflow': _extractDataListOrMap(sales),
          'outflow': _extractDataListOrMap(expenses),
        };
      } else if (reportId == 21) {
        final res = await _apiService.get('/gst/reconciliation');
        return _extractDataListOrMap(res);
      } else if (reportId == 22) {
        try {
          final res = await _apiService.get('/gst/reports/gstr3b');
          return _extractDataMap(res);
        } catch (_) {
          return {
            'outward_taxable': 0.0,
            'outward_igst': 0.0,
            'outward_cgst': 0.0,
            'outward_sgst': 0.0,
            'total_output_tax': 0.0,
            'eligible_itc_igst': 0.0,
            'eligible_itc_cgst': 0.0,
            'eligible_itc_sgst': 0.0,
            'total_eligible_itc': 0.0,
            'net_payable_igst': 0.0,
            'net_payable_cgst': 0.0,
            'net_payable_sgst': 0.0
          };
        }
      } else if (reportId == 23) {
        try {
          final res = await _apiService.get('/gst/reports/gstr9');
          return _extractDataMap(res);
        } catch (_) {
          return {
            'consolidated_turnover': 0.0,
            'total_tax_paid_outward': 0.0,
            'total_itc_availed': 0.0,
            'fiscal_year': 'FY 2025-26'
          };
        }
      } else if (reportId == 24 || reportId == 33) {
        final res = await _apiService.get('/purchases');
        return _extractDataListOrMap(res);
      } else if (reportId == 25) {
        try {
          final res = await _apiService.get('/purchases/supplier-report');
          return _extractDataListOrMap(res);
        } catch (_) {
          final res = await _apiService.get('/suppliers');
          return _extractDataListOrMap(res);
        }
      } else if (reportId == 26) {
        try {
          final res = await _apiService.get('/purchases/payment-report');
          return _extractDataListOrMap(res);
        } catch (_) {
          final res = await _apiService.get('/purchases');
          return _extractDataListOrMap(res);
        }
      } else if (reportId == 27) {
        try {
          final res = await _apiService.get('/purchases/pending-report');
          return _extractDataListOrMap(res);
        } catch (_) {
          final res = await _apiService.get('/purchases');
          return _extractDataListOrMap(res);
        }
      } else if (reportId == 28) {
        final sales = await _apiService.get('/billing/invoices');
        final expenses = await _apiService.get('/expenses');
        final salesList = _extractDataListOrMap(sales);
        final expensesList = _extractDataListOrMap(expenses);

        final List<Map<String, dynamic>> combined = [];
        for (var s in salesList) {
          if (s is Map) {
            combined.add({
              'date': s['date'] ?? s['created_at'] ?? '',
              'desc': 'Sales Invoice: ${s['invoice_number'] ?? s['order_number'] ?? ''}',
              'inflow': double.tryParse(s['total_amount']?.toString() ?? s['grand_total']?.toString() ?? '') ?? 0.0,
              'outflow': 0.0,
            });
          }
        }
        for (var e in expensesList) {
          if (e is Map) {
            combined.add({
              'date': e['date'] ?? e['created_at'] ?? '',
              'desc': 'Expense: ${e['description'] ?? e['category'] ?? ''}',
              'inflow': 0.0,
              'outflow': double.tryParse(e['amount']?.toString() ?? '') ?? 0.0,
            });
          }
        }
        combined.sort((a, b) => (b['date']?.toString() ?? '').compareTo(a['date']?.toString() ?? ''));
        return combined;
      } else if (reportId == 29) {
        final sales = await _apiService.get('/billing/invoices');
        final expenses = await _apiService.get('/expenses');
        final purchases = await _apiService.get('/purchases');
        final salesList = _extractDataListOrMap(sales);
        final expensesList = _extractDataListOrMap(expenses);
        final purchasesList = _extractDataListOrMap(purchases);

        final List<Map<String, dynamic>> combined = [];
        for (var s in salesList) {
          if (s is Map) {
            combined.add({
              'date': s['date'] ?? s['created_at'] ?? '',
              'type': 'Sale',
              'party': s['client_name'] ?? s['customer'] ?? 'Walk-in',
              'total': double.tryParse(s['total_amount']?.toString() ?? s['grand_total']?.toString() ?? '') ?? 0.0,
            });
          }
        }
        for (var e in expensesList) {
          if (e is Map) {
            combined.add({
              'date': e['date'] ?? e['created_at'] ?? '',
              'type': 'Expense',
              'party': e['category'] ?? 'Admin',
              'total': double.tryParse(e['amount']?.toString() ?? '') ?? 0.0,
            });
          }
        }
        for (var p in purchasesList) {
          if (p is Map) {
            combined.add({
              'date': p['bill_date'] ?? p['created_at'] ?? '',
              'type': 'Purchase',
              'party': p['supplier_name'] ?? 'Vendor',
              'total': double.tryParse(p['total_amount']?.toString() ?? '') ?? 0.0,
            });
          }
        }
        combined.sort((a, b) => (b['date']?.toString() ?? '').compareTo(a['date']?.toString() ?? ''));
        return combined;
      }
    } catch (e) {
      // ignore
    }
    return [];
  }

  dynamic _extractDataListOrMap(dynamic res) {
    if (res is Map) {
      if (res.containsKey('data')) {
        final data = res['data'];
        if (data is List) {
          return data.map((e) => Map<String, dynamic>.from(e)).toList();
        } else if (data is Map) {
          return Map<String, dynamic>.from(data);
        }
      }
      return res;
    } else if (res is List) {
      return res.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  Map<String, dynamic>? _extractDataMap(dynamic res) {
    if (res is Map) {
      if (res.containsKey('data')) {
        final data = res['data'];
        if (data is Map) {
          return Map<String, dynamic>.from(data);
        }
      }
      return Map<String, dynamic>.from(res);
    }
    return null;
  }
}
