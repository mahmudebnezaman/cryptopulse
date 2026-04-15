import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/market_repository.dart';
import '../bloc/market_bloc.dart';
import '../widgets/connection_indicator.dart';
import '../widgets/error_display.dart';
import '../widgets/price_display.dart';

/// The main (and only) page of the app.
///
/// Creates the [MarketBloc] via [BlocProvider] and immediately dispatches
/// [ConnectToMarket] so the WebSocket connects as soon as the page mounts.
/// The BLoC's lifecycle is tied to this widget — when the page is disposed,
/// the BLoC's [close] method cleans up all subscriptions.
class MarketPage extends StatelessWidget {
  final MarketRepository repository;

  const MarketPage({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MarketBloc(repository: repository)
        ..add(ConnectToMarket()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('CryptoPulse'),
          centerTitle: true,
          actions: const [ConnectionIndicator()],
        ),
        body: const Column(
          children: [
            ErrorDisplay(),
            Expanded(child: PriceDisplay()),
          ],
        ),
      ),
    );
  }
}
