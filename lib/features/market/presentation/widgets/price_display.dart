import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/connection_status.dart';
import '../../domain/entities/trade.dart';
import '../bloc/market_bloc.dart';

/// The main content widget showing the live BTC price.
///
/// Handles all visual states: initial loading, live data, and waiting.
/// Price formatting uses [NumberFormat.currency] for consistent display
/// regardless of the raw decimal precision from Binance.
class PriceDisplay extends StatelessWidget {
  const PriceDisplay({super.key});

  static final _priceFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final _timeFormat = DateFormat('HH:mm:ss');

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      builder: (context, state) {
        // Initial loading — no trade data yet and still connecting.
        if (state.latestTrade == null &&
            state.connectionStatus == ConnectionStatus.connecting) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Connecting to Binance...'),
              ],
            ),
          );
        }

        // We have trade data — show it regardless of current connection state
        // (the last price is still useful while reconnecting).
        if (state.latestTrade != null) {
          return _buildPriceCard(context, state.latestTrade!);
        }

        // Disconnected or error with no prior data.
        return const Center(
          child: Text(
            'Waiting for market data...',
            style: TextStyle(color: Colors.white54),
          ),
        );
      },
    );
  }

  Widget _buildPriceCard(BuildContext context, Trade trade) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Symbol label
          Text(
            trade.symbol,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white54,
                  letterSpacing: 2,
                ),
          ),
          const SizedBox(height: 8),

          // Large price
          Text(
            _priceFormat.format(trade.price),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),

          // Quantity and trade time
          Text(
            'Qty: ${trade.quantity.toStringAsFixed(6)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white38,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Last update: ${_timeFormat.format(trade.tradeTime.toLocal())}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white30,
                ),
          ),
        ],
      ),
    );
  }
}
