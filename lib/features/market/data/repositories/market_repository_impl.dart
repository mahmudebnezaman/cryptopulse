import '../../../../core/network/connection_status.dart';
import '../../domain/entities/trade.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasource/binance_trade_remote_datasource.dart';

/// Concrete implementation of [MarketRepository].
///
/// Intentionally thin — delegates entirely to the remote data source.
/// This layer becomes valuable when caching, error mapping, or offline
/// fallbacks are added later.
class MarketRepositoryImpl implements MarketRepository {
  final BinanceTradeRemoteDataSource _remoteDataSource;

  MarketRepositoryImpl({
    required BinanceTradeRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Stream<Trade> getTradeStream() => _remoteDataSource.tradeStream;

  @override
  Stream<ConnectionStatus> getConnectionStatusStream() =>
      _remoteDataSource.connectionStatusStream;

  @override
  void connect() => _remoteDataSource.connect();

  @override
  void disconnect() => _remoteDataSource.disconnect();

  @override
  void dispose() => _remoteDataSource.dispose();
}
