import '../../domain/entities/trade.dart';

/// Data-layer model that adds JSON deserialization to [Trade].
///
/// Extends the domain entity so it IS-A [Trade] — no separate mapper needed.
/// All Binance-specific field names ("p", "q", "s", etc.) are confined here.
class TradeModel extends Trade {
  const TradeModel({
    required super.symbol,
    required super.price,
    required super.quantity,
    required super.eventTime,
    required super.tradeTime,
  });

  /// Parses a Binance trade stream JSON object.
  ///
  /// Expected format:
  /// ```json
  /// {
  ///   "e": "trade",
  ///   "E": 123456789,    // Event time (ms)
  ///   "s": "BTCUSDT",    // Symbol
  ///   "p": "50000.00",   // Price (string)
  ///   "q": "0.001",      // Quantity (string)
  ///   "T": 123456785     // Trade time (ms)
  /// }
  /// ```
  factory TradeModel.fromJson(Map<String, dynamic> json) {
    return TradeModel(
      symbol: json['s'] as String,
      price: double.parse(json['p'] as String),
      quantity: double.parse(json['q'] as String),
      eventTime: DateTime.fromMillisecondsSinceEpoch(json['E'] as int),
      tradeTime: DateTime.fromMillisecondsSinceEpoch(json['T'] as int),
    );
  }
}
