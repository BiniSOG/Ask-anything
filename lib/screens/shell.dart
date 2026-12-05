import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'ask_screen.dart';
import 'community_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';

/// Main navigation.
///
/// Phones: a bottom bar with four tabs and a central "Ask" action
/// (no floating button covering content). Tablets & web: a navigation rail
/// with the Ask action on top. "Our team" opens from Home and Search.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => AppShellState();

  static AppShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<AppShellState>();
}

/// Tab indexes for [AppShellState.goTo].
abstract final class Tabs {
  static const home = 0;
  static const requests = 1;
  static const community = 2;
  static const profile = 3;
}

class AppShellState extends State<AppShell> {
  int index = Tabs.home;

  void goTo(int i) => setState(() => index = i);

  static const _tabs = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.assignment_outlined, Icons.assignment, 'Requests'),
    (Icons.forum_outlined, Icons.forum, 'Community'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  static const _pages = [HomeScreen(), RequestsScreen(), CommunityScreen(), ProfileScreen()];

  void _ask() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AskScreen()));

  Widget _tabIcon(int i, bool selected, int active) {
    final t = _tabs[i];
    final ic = Icon(selected ? t.$2 : t.$1);
    if (i == Tabs.requests && active > 0) return Badge(label: Text('$active'), child: ic);
    return ic;
  }

  @override
  Widget build(BuildContext context) {
    final active = context.watch<AppState>().activeRequests.length;
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 720) {
          final extended = constraints.maxWidth >= 1100;
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: goTo,
                  extended: extended,
                  labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: extended
                        ? FloatingActionButton.extended(
                            elevation: 0,
                            onPressed: _ask,
                            icon: const Icon(Icons.add_comment_outlined),
                            label: const Text('Ask for help'),
                          )
                        : FloatingActionButton(
                            elevation: 0,
                            onPressed: _ask,
                            tooltip: 'Ask for help',
                            child: const Icon(Icons.add_comment_outlined),
                          ),
                  ),
                  destinations: [
                    for (var i = 0; i < _tabs.length; i++)
                      NavigationRailDestination(
                        icon: _tabIcon(i, false, active),
                        selectedIcon: _tabIcon(i, true, active),
                        label: Text(_tabs[i].$3),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(index: index, children: _pages),
                ),
              ],
            ),
          );
        }

        // Phone: bar positions are Home, Requests, [Ask], Community, Profile.
        const askSlot = 2;
        final barIndex = index < askSlot ? index : index + 1;
        return Scaffold(
          body: IndexedStack(index: index, children: _pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: barIndex,
            onDestinationSelected: (i) {
              if (i == askSlot) return _ask();
              goTo(i < askSlot ? i : i - 1);
            },
            destinations: [
              for (var slot = 0; slot < 5; slot++)
                if (slot == askSlot)
                  NavigationDestination(
                    icon: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: Icon(Icons.add_rounded, color: scheme.onPrimary),
                      ),
                    ),
                    label: 'Ask',
                    tooltip: 'Ask for help',
                  )
                else
                  NavigationDestination(
                    icon: _tabIcon(slot < askSlot ? slot : slot - 1, false, active),
                    selectedIcon: _tabIcon(slot < askSlot ? slot : slot - 1, true, active),
                    label: _tabs[slot < askSlot ? slot : slot - 1].$3,
                  ),
            ],
          ),
        );
      },
    );
  }
}
