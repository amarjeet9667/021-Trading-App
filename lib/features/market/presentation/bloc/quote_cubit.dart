// One cubit per visible row: subscribes to ONE symbol's stream, so a tick
// rebuilds only that row (and a re-ordered row keeps the right binding).
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/quote.dart';
import '../../domain/usecases/market_usecases.dart';

class QuoteCubit extends Cubit<Quote> {
  QuoteCubit({
    required this.symbol,
    required GetQuote getQuote,
    required WatchQuote watchQuote,
  }) : super(getQuote(symbol)) {
    _sub = watchQuote(symbol).listen(emit);
  }

  final String symbol;
  late final StreamSubscription<Quote> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
