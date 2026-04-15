import 'dart:convert';

import '../../../../core/network/connection_status.dart';
import '../../../../core/network/websocket_service.dart';
import '../../../../core/utils/logger.dart';
import '../models/trade_model.dart';

/// Contract for the Binance trade data source.
abstract class BinanceTradeRemoteDataSource {
  Stream<TradeModel> get tradeStream;
  Stream<ConnectionStatus> get connectionStatusStream;
  void connect();
  void disconnect();
  void dispose();
}

/// Connects to the Binance WebSocket and transforms raw JSON messages
/// into typed [TradeModel] instances.
///
/// Key robustness detail: Binance may send non-trade messages (subscription
/// confirmations, pings). The stream pipeline filters for `"e": "trade"`
/// events and skips anything that fails to parse, so one bad message never
/// kills the entire stream.
class BinanceTradeRemoteDataSourceImpl implements BinanceTradeRemoteDataSource {
  final WebSocketService _webSocketService;

  static const _wsUrl =
      'wss://stream.binance.com:9443/ws/btcusdt@trade';

  BinanceTradeRemoteDataSourceImpl({
    required WebSocketService webSocketService,
  }) : _webSocketService = webSocketService;

  @override
  Stream<TradeModel> get tradeStream {
    return _webSocketService.messages
        .where((msg) => msg is String) // ignore non-string frames
        .map((msg) {
          try {
            return jsonDecode(msg as String) as Map<String, dynamic>;
          } catch (e) {
            appLogger.w('Failed to decode WebSocket message: $e');
            return null;
          }
        })
        .where((json) => json != null && json['e'] == 'trade')
        .map((json) {
          try {
            return TradeModel.fromJson(json!);
          } catch (e) {
            appLogger.w('Failed to parse trade model: $e');
            return null;
          }
        })
        .where((model) => model != null)
        .cast<TradeModel>();
  }

  @override
  Stream<ConnectionStatus> get connectionStatusStream =>
      _webSocketService.statusStream;

  @override
  void connect() => _webSocketService.connect(_wsUrl);

  @override
  void disconnect() => _webSocketService.disconnect();

  @override
  void dispose() => _webSocketService.dispose();
}
