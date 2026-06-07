import 'package:flutter_bloc/flutter_bloc.dart';
import 'segregated_wallet_event.dart';
import 'segregated_wallet_state.dart';
import '../models/segregated_wallet.dart';
import '../../../../core/services/api_service.dart';

class SegregatedWalletBloc
    extends Bloc<SegregatedWalletEvent, SegregatedWalletState> {
  final ApiService _apiService = ApiService();

  SegregatedWalletBloc() : super(WalletsInitial()) {
    on<LoadWallets>((event, emit) async {
      emit(WalletsLoading());
      try {
        final res = await _apiService.get('/goal-wallets');
        if (res is Map && res.containsKey('data')) {
          final List list = res['data'] ?? [];
          final List<SegregatedWallet> wallets = [];
          for (var item in list) {
            final id = item['id'];
            try {
              final detailRes = await _apiService.get('/goal-wallets/$id');
              if (detailRes is Map && detailRes.containsKey('data')) {
                wallets.add(SegregatedWallet.fromJson(detailRes['data']));
              } else {
                wallets.add(SegregatedWallet.fromJson(item));
              }
            } catch (_) {
              wallets.add(SegregatedWallet.fromJson(item));
            }
          }
          emit(WalletsLoaded(wallets));
        } else {
          emit(WalletsLoaded(const []));
        }
      } catch (e) {
        emit(WalletsError(e.toString()));
      }
    });

    on<AddWallet>((event, emit) async {
      try {
        await _apiService.post(
          '/goal-wallets',
          body: {
            'name': event.wallet.name,
            'target_amount': event.wallet.targetAmount,
            'description': event.wallet.description,
          },
        );
        add(LoadWallets());
      } catch (e) {
        emit(WalletsError(e.toString()));
      }
    });

    on<EditWallet>((event, emit) async {
      // Not supported directly on backend, fallback to local reloading
      add(LoadWallets());
    });

    on<DeleteWallet>((event, emit) async {
      try {
        await _apiService.delete('/goal-wallets/${event.walletId}');
        add(LoadWallets());
      } catch (e) {
        emit(WalletsError(e.toString()));
      }
    });

    on<AddFunds>((event, emit) async {
      try {
        await _apiService.post(
          '/goal-wallets/${event.walletId}/add-money',
          body: {
            'amount': event.amount,
          },
        );
        add(LoadWallets());
      } catch (e) {
        emit(WalletsError(e.toString()));
      }
    });

    on<ClaimFunds>((event, emit) async {
      try {
        await _apiService.post('/goal-wallets/${event.walletId}/claim');
        add(LoadWallets());
      } catch (e) {
        emit(WalletsError(e.toString()));
      }
    });
  }
}
