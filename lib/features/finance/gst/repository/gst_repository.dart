import '../models/financial_entry.dart';
import '../services/gst_api_service.dart';
import '../../../../core/services/api_service.dart';

class GstRepository {
  final GstApiService _apiService;
  final ApiService _baseApiService = ApiService();

  GstRepository({GstApiService? apiService})
      : _apiService = apiService ?? GstApiService();

  Future<List<FinancialEntry>> getFinancialEntries() async {
    final rawData = await _apiService.fetchFinancialEntriesRaw();
    return rawData.map((json) => FinancialEntry.fromJson(json)).toList();
  }

  Future<void> addFinancialEntry(FinancialEntry entry) async {
    await _baseApiService.post(
      '/accounting/journal-entries',
      body: {
        'entry_type': entry.type,
        'amount': entry.amount,
        'category': entry.category,
        'mode': entry.accountMode,
        'notes': entry.narrative,
        'date': entry.date.toIso8601String().split('T')[0], // YYYY-MM-DD format
      },
    );
  }
}
