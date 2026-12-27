import 'package:material_ui/material_ui.dart';
import 'app/di/configure_dependencies.dart';
import 'app/router/app_router.dart';
import 'core/config/api_config.dart';
import 'core/di/injection.dart';
import 'features/widget_config/data/widget_data_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  await getIt<WidgetDataService>().init(apiBaseUrl: getIt<ApiConfig>().baseUrl);
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '鐵路時刻表',
      routerConfig: appRouter,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
    );
  }
}
