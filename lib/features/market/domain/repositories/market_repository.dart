import '../../../../core/network/connection_status.dart';
import '../entities/trade.dart';

/// Contract for accessing market data.
///
/// Exposes [Stream]s rather than [Future]s because the primary use-case
/// is real-time streaming, not request/response. The domain layer defines
/// this interface; the data layer provides the implementation.
abstract class MarketRepository {
  /// Stream of live trades from the WebSocket.
  Stream<Trade> getTradeStream();

  /// Stream of connection status changes.
  Stream<ConnectionStatus> getConnectionStatusStream();

  /// Initiate connection to the trade stream.
  void connect();

  /// Disconnect from the trade stream.
  void disconnect();

  /// Release all resources held by this repository.
  void dispose();
}
