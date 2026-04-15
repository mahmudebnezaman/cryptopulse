part of 'market_bloc.dart';

/// Base class for all market-related events.
abstract class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched by the UI to start the WebSocket connection.
class ConnectToMarket extends MarketEvent {}

/// Dispatched by the UI to intentionally disconnect.
class DisconnectFromMarket extends MarketEvent {}

/// Internal event — dispatched by the BLoC when a new trade arrives
/// on the stream subscription. Private to this library so external code
/// cannot fabricate trade events.
class _TradeReceived extends MarketEvent {
  final Trade trade;
  const _TradeReceived(this.trade);

  @override
  List<Object?> get props => [trade];
}

/// Internal event — dispatched by the BLoC when connection status changes.
class _ConnectionStatusChanged extends MarketEvent {
  final ConnectionStatus status;
  const _ConnectionStatusChanged(this.status);

  @override
  List<Object?> get props => [status];
}
