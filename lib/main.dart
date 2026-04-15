import 'package:flutter/material.dart';

import 'core/network/websocket_service.dart';
import 'features/market/data/datasource/binance_trade_remote_datasource.dart';
import 'features/market/data/repositories/market_repository_impl.dart';
import 'features/market/domain/repositories/market_repository.dart';
import 'features/market/presentation/pages/market_page.dart';

void main() {
  // --- Manual dependency injection ---
  // The entire object graph is built here and passed down through
  // constructors. No service locator needed for a single-feature app.

  // Core
  final webSocketService = WebSocketService();

  // Data layer
  final dataSource = BinanceTradeRemoteDataSourceImpl(
    webSocketService: webSocketService,
  );
  final MarketRepository repository = MarketRepositoryImpl(
    remoteDataSource: dataSource,
  );

  runApp(CryptoPulseApp(repository: repository));
}

/// Root widget. Configures the [MaterialApp] with a dark theme suited
/// for a financial data dashboard.
class CryptoPulseApp extends StatelessWidget {
  final MarketRepository repository;

  const CryptoPulseApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CryptoPulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF00C853), // crypto-green accent
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: MarketPage(repository: repository),
    );
  }
}
