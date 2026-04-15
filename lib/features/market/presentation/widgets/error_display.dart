import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/market_bloc.dart';

/// Shows an error banner with a retry button.
///
/// Only visible when [MarketState.errorMessage] is non-null. Uses
/// [buildWhen] to rebuild only when the error message changes.
class ErrorDisplay extends StatelessWidget {
  const ErrorDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      buildWhen: (prev, curr) => prev.errorMessage != curr.errorMessage,
      builder: (context, state) {
        if (state.errorMessage == null) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.redAccent.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
              TextButton(
                onPressed: () {
                  context.read<MarketBloc>().add(ConnectToMarket());
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      },
    );
  }
}
