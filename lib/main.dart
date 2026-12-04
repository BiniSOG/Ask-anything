import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/api_service.dart';
import 'screens/auth_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Swap MockApiService for a real backend implementation when ready.
  final state = AppState(api: MockApiService())..load();
  runApp(ChangeNotifierProvider.value(value: state, child: const AskAnythingApp()));
}

class AskAnythingApp extends StatelessWidget {
  const AskAnythingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'Ask Anything',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: state.themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(state.textScale)),
        child: child!,
      ),
      home: const RootGate(),
    );
  }
}

/// Decides which top-level screen to show based on app state.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (!state.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!state.onboarded) return const OnboardingScreen();
    if (!state.isSignedIn) return const AuthScreen();
    return const AppShell();
  }
}
