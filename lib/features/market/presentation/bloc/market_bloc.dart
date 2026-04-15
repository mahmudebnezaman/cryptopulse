import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/connection_status.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/trade.dart';
import '../../domain/repositories/market_repository.dart';

part 'market_event.dart';
part 'market_state.dart';

/// Orchestrates the market feature's reactive data flow.
///
/// Key design decisions:
/// - Stream subscriptions feed data back as private events ([_TradeReceived],
///   [_ConnectionStatusChanged]) rather than emitting state directly. This
///   preserves BLoC's single-event-stream guarantee for predictable state
///   mutations.
/// - [close] cancels subscriptions BEFORE calling [super.close] to prevent
///   "add after close" errors when a late stream event fires.
class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MarketRepository _repository;

  StreamSubscription<Trade>? _tradeSubscription;
  StreamSubscription<ConnectionStatus>? _connectionSubscription;

  MarketBloc({required MarketRepository repository})
      : _repository = repository,
        super(const MarketState()) {
    on<ConnectToMarket>(_onConnect);
    on<DisconnectFromMarket>(_onDisconnect);
    on<_TradeReceived>(_onTradeReceived);
    on<_ConnectionStatusChanged>(_onConnectionStatusChanged);
  }

  void _onConnect(ConnectToMarket event, Emitter<MarketState> emit) {
    appLogger.i('MarketBloc: connecting to market');

    // Cancel existing subscriptions before re-subscribing (idempotent).
    _cancelSubscriptions();

    _repository.connect();

    _tradeSubscription = _repository.getTradeStream().listen(
      (trade) => add(_TradeReceived(trade)),
    );

    _connectionSubscription =
        _repository.getConnectionStatusStream().listen(
      (status) => add(_ConnectionStatusChanged(status)),
    );

    emit(state.copyWith(
      connectionStatus: ConnectionStatus.connecting,
      clearError: true,
    ));
  }

  void _onDisconnect(DisconnectFromMarket event, Emitter<MarketState> emit) {
    appLogger.i('MarketBloc: disconnecting from market');
    _cancelSubscriptions();
    _repository.disconnect();
    emit(state.copyWith(connectionStatus: ConnectionStatus.disconnected));
  }

  void _onTradeReceived(_TradeReceived event, Emitter<MarketState> emit) {
    emit(state.copyWith(latestTrade: event.trade, clearError: true));
  }

  void _onConnectionStatusChanged(
    _ConnectionStatusChanged event,
    Emitter<MarketState> emit,
  ) {
    final newState = state.copyWith(connectionStatus: event.status);
    if (event.status == ConnectionStatus.error) {
      emit(newState.copyWith(errorMessage: 'Connection error occurred'));
    } else {
      emit(newState.copyWith(clearError: true));
    }
  }

  void _cancelSubscriptions() {
    _tradeSubscription?.cancel();
    _tradeSubscription = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
  }

  @override
  Future<void> close() {
    // Cancel subscriptions FIRST to prevent add-on-closed-bloc errors.
    _cancelSubscriptions();
    _repository.dispose();
    return super.close();
  }
}
