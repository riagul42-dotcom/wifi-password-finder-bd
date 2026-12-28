import 'package:flutter_test/flutter_test.dart';

import 'package:wifi_password_finder_bd/main.dart';
import 'package:wifi_password_finder_bd/state/app_state.dart';

void main() {
  testWidgets('Dashboard smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(WifiPasswordFinderApp(state: AppState()));
    expect(find.text('WiFi Password Finder BD'), findsOneWidget);
    expect(find.text('WiFi Scanner'), findsOneWidget);
  });
}
