// Production flavor: flutter run -t lib/main_prod.dart --release
import 'bootstrap.dart';
import 'core/config/app_config.dart';

Future<void> main() => bootstrap(const AppConfig.prod());
