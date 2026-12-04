import 'package:ask_anything/data/api_service.dart';
import 'package:ask_anything/main.dart';
import 'package:ask_anything/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('onboarding → guest sign-in → home shows categories', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final state = AppState(api: MockApiService(latency: Duration.zero));
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: state, child: const AskAnythingApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ask anything'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // "Get started" is disabled until the 18+ box is ticked.
    await tester.tap(find.text('I confirm I am 18 years or older'));
    await tester.pump();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('What do you need help with?'), findsOneWidget);
    expect(find.text('Tech Support'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Government Errands'),
      200,
      scrollable: find
          .descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
          .first,
    );
    expect(find.text('Government Errands'), findsOneWidget);

    // Bring the tile clear of the bottom navigation bar, then open it.
    await tester.ensureVisible(find.text('Government Errands'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Government Errands'));
    await tester.pumpAndSettle();
    expect(find.text('Done in person, on your behalf'), findsOneWidget);
    await tester.tap(find.text('Ask now'));
    await tester.pumpAndSettle();
    expect(find.text('Ask for help'), findsOneWidget);
  });
}
