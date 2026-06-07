import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/sales_repository.dart';
import '../models/sales_invoice.dart';
import 'sales_event.dart';
import 'sales_state.dart';

class SalesBloc extends Bloc<SalesEvent, SalesState> {
  final SalesRepository _repository;
  final List<SalesInvoice> _invoices = [];
  String _activeTemplate = 'Premium Corporate';

  SalesBloc({SalesRepository? repository})
      : _repository = repository ?? SalesRepository(),
        super(SalesInitial()) {
    on<LoadSalesInvoices>((event, emit) async {
      emit(SalesLoading());
      try {
        if (_invoices.isEmpty) {
          final data = await _repository.getSalesInvoices();
          _invoices.addAll(data);
        }
        emit(SalesLoaded(List.from(_invoices), activeTemplate: _activeTemplate));
      } catch (e) {
        emit(SalesError(e.toString()));
      }
    });

    on<AddSalesInvoice>((event, emit) async {
      try {
        final newInvoice = await _repository.createSalesInvoice(event.invoice);
        if (newInvoice != null) {
          _invoices.insert(0, newInvoice);
          emit(SalesLoaded(List.from(_invoices), activeTemplate: _activeTemplate));
        }
      } catch (e) {
        // Handle error
      }
    });

    on<DeleteSalesInvoice>((event, emit) async {
      final index = _invoices.indexWhere((inv) => inv.invoiceNo == event.invoiceNo);
      if (index != -1) {
        final invoice = _invoices[index];
        if (invoice.id != null) {
          try {
            await _repository.deleteSalesInvoice(invoice.id!);
          } catch (e) {
            // Ignore/handle deletion failure gracefully
          }
        }
        _invoices.removeAt(index);
        emit(SalesLoaded(List.from(_invoices), activeTemplate: _activeTemplate));
      }
    });

    on<ChangeActiveTemplate>((event, emit) {
      _activeTemplate = event.templateName;
      emit(SalesLoaded(List.from(_invoices), activeTemplate: _activeTemplate));
    });
  }
}
