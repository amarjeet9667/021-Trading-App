// Staging flavor: flutter run -t lib/main_staging.dart
import 'bootstrap.dart';
import 'core/config/app_config.dart';

Future<void> main() => bootstrap(const AppConfig.staging());
