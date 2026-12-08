// Logs bloc errors and transitions in non-prod flavors.
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    debugPrint('[Bloc error] ${bloc.runtimeType}: $error');
    super.onError(bloc, error, stackTrace);
  }
}
