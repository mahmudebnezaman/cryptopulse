import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/connection_status.dart';
import '../bloc/market_bloc.dart';

/// Displays the current WebSocket connection status as a coloured dot
/// with a label. Sits in the AppBar actions.
///
/// Uses [buildWhen] to avoid unnecessary rebuilds — only re-renders when
/// the connection status actually changes, not on every trade tick.
class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      buildWhen: (prev, curr) =>
          prev.connectionStatus != curr.connectionStatus,
      builder: (context, state) {
        final (color, label) = switch (state.connectionStatus) {
          ConnectionStatus.connected => (Colors.greenAccent, 'Live'),
          ConnectionStatus.connecting => (Colors.amberAccent, 'Connecting'),
          ConnectionStatus.disconnected => (Colors.grey, 'Offline'),
          ConnectionStatus.error => (Colors.redAccent, 'Error'),
        };

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
