// Default entry point: `flutter run` launches the DEV flavor.
import 'bootstrap.dart';
import 'core/config/app_config.dart';

Future<void> main() => bootstrap(const AppConfig.dev());
