import 'package:ask_anything/data/api_service.dart';
import 'package:ask_anything/models/models.dart';
import 'package:ask_anything/screens/helper_profile_screen.dart';
import 'package:ask_anything/screens/request_detail_screen.dart';
import 'package:ask_anything/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _pump(WidgetTester tester, Widget screen) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  final state = AppState(api: MockApiService(latency: Duration.zero));
  await state.load();
  state.signIn(name: 'Test', email: 't@example.com');
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: state,
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
  return state;
}

/// The bottom action bar must stay a bar, not fill the screen.
void _expectCompactBottomBar(WidgetTester tester, Finder button) {
  final screen = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final top = tester.getTopLeft(button).dy;
  expect(top, greaterThan(screen * 0.75), reason: 'action button should sit at the bottom');
}

void main() {
  testWidgets('associate profile shows its content above a compact action bar', (tester) async {
    await _pump(tester, const HelperProfileScreen(helperId: 'h6'));
    expect(find.text('Ruth Girma'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    _expectCompactBottomBar(tester, find.textContaining('Request Ruth'));
  });

  testWidgets('assigned request shows details above a compact chat bar', (tester) async {
    final r = HelpRequest(
      id: 'r1',
      categoryId: 'tech',
      title: 'Fix my Wi-Fi',
      description: 'The router keeps disconnecting every few minutes.',
      mode: HelpMode.chat,
      urgency: Urgency.today,
      budget: 10,
      createdAt: DateTime.now(),
    );
    final s = await _pump(tester, const SizedBox());
    await tester.runAsync(() => s.postRequest(r));
    s.acceptOffer(r, r.offers.first);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: s,
        child: const MaterialApp(home: RequestDetailScreen(requestId: 'r1')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fix my Wi-Fi'), findsOneWidget);
    _expectCompactBottomBar(tester, find.textContaining('Chat with'));
  });
}
