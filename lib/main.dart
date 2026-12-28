import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/dashboard_page.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('bn');
  final appState = AppState();
  await appState.load();
  runApp(WifiPasswordFinderApp(state: appState));
}

class WifiPasswordFinderApp extends StatelessWidget {
  const WifiPasswordFinderApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: state,
      child: MaterialApp(
        title: 'WiFi Password Finder BD',
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: state.themeMode,
        locale: state.locale,
        home: const DashboardPage(),
      ),
    );
  }
}
