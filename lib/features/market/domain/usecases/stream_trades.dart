import '../entities/trade.dart';
import '../repositories/market_repository.dart';

/// Use case: subscribe to the live trade stream.
///
/// Thin by design — it documents the intent of "streaming trades" as a
/// first-class operation and provides the correct injection point if
/// business logic (filtering, throttling) needs to be added later.
class StreamTradesUseCase {
  final MarketRepository repository;

  const StreamTradesUseCase(this.repository);

  Stream<Trade> call() => repository.getTradeStream();
}
