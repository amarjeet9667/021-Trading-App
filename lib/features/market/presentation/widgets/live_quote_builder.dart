// Binds a symbol to a QuoteCubit and rebuilds only its subtree on each tick.
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/quote.dart';
import '../bloc/quote_cubit.dart';

class LiveQuoteBuilder extends StatelessWidget {
  const LiveQuoteBuilder({super.key, required this.symbol, required this.builder});

  final String symbol;
  final Widget Function(BuildContext context, Quote quote) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuoteCubit>(
      // Key by symbol: a different symbol always gets a fresh subscription.
      key: ValueKey('quote-$symbol'),
      create: (_) => sl<QuoteCubit>(param1: symbol),
      child: BlocBuilder<QuoteCubit, Quote>(
        builder: (context, quote) => builder(context, quote),
      ),
    );
  }
}
