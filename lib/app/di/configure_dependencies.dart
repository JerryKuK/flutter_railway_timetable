import 'package:injectable/injectable.dart';
import '../../core/di/injection.dart';
import 'configure_dependencies.config.dart';

@InjectableInit()
Future<void> configureDependencies() async => getIt.init();
