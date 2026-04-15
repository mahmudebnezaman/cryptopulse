import 'package:equatable/equatable.dart';

/// Domain entity representing a single trade event.
///
/// This is a pure Dart class with no framework dependencies.
/// Price and quantity are [double] — parsed from Binance's string format
/// in the data layer. Timestamps are [DateTime] — converted from Unix
/// milliseconds in the data layer.
class Trade extends Equatable {
  final String symbol;
  final double price;
  final double quantity;
  final DateTime eventTime;
  final DateTime tradeTime;

  const Trade({
    required this.symbol,
    required this.price,
    required this.quantity,
    required this.eventTime,
    required this.tradeTime,
  });

  @override
  List<Object?> get props => [symbol, price, quantity, eventTime, tradeTime];
}
