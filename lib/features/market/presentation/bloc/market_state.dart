part of 'market_bloc.dart';

/// Holds the complete UI state for the market feature.
///
/// Uses a single class with [copyWith] instead of sealed subclasses because
/// the state is a combination of independent dimensions (connection status +
/// latest trade + error). Sealed subclasses would force awkward nesting or
/// duplication for these orthogonal concerns.
class MarketState extends Equatable {
  final ConnectionStatus connectionStatus;
  final Trade? latestTrade;
  final String? errorMessage;

  const MarketState({
    this.connectionStatus = ConnectionStatus.disconnected,
    this.latestTrade,
    this.errorMessage,
  });

  /// Creates a copy with the given fields replaced.
  ///
  /// [errorMessage] is intentionally nullable in the parameter list so
  /// callers can clear it by passing `errorMessage: null`.
  MarketState copyWith({
    ConnectionStatus? connectionStatus,
    Trade? latestTrade,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MarketState(
      connectionStatus: connectionStatus ?? this.connectionStatus,
      latestTrade: latestTrade ?? this.latestTrade,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [connectionStatus, latestTrade, errorMessage];
}
