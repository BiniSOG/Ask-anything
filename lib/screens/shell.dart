import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'ask_screen.dart';
import 'community_screen.dart';
import 'helpers_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';

/// Main navigation. Bottom bar on phones, navigation rail on tablets & web.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => AppShellState();

  static AppShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<AppShellState>();
}

class AppShellState extends State<AppShell> {
  int index = 0;

  void goTo(int i) => setState(() => index = i);

  static const _destinations = [
    (Icons.home_outlined, Icons.home, 'Home'),
    (Icons.assignment_outlined, Icons.assignment, 'My requests'),
    (Icons.forum_outlined, Icons.forum, 'Community'),
    (Icons.people_outline, Icons.people, 'Our team'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final active = context.watch<AppState>().activeRequests.length;
    final pages = const [
      HomeScreen(),
      RequestsScreen(),
      CommunityScreen(),
      HelpersScreen(),
      ProfileScreen(),
    ];

    Widget icon(int i, bool selected) {
      final d = _destinations[i];
      final ic = Icon(selected ? d.$2 : d.$1);
      if (i == 1 && active > 0) return Badge(label: Text('$active'), child: ic);
      return ic;
    }

    final fab = index == 4
        ? null
        : FloatingActionButton.extended(
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AskScreen())),
            icon: const Icon(Icons.add_comment_outlined),
            label: const Text('Ask'),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: goTo,
                  extended: constraints.maxWidth >= 1100,
                  labelType: constraints.maxWidth >= 1100
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: FloatingActionButton(
                      elevation: 0,
                      onPressed: () =>
                          Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => const AskScreen())),
                      tooltip: 'Ask for help',
                      child: const Icon(Icons.add_comment_outlined),
                    ),
                  ),
                  destinations: [
                    for (var i = 0; i < _destinations.length; i++)
                      NavigationRailDestination(
                        icon: icon(i, false),
                        selectedIcon: icon(i, true),
                        label: Text(_destinations[i].$3),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(index: index, children: pages),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          body: IndexedStack(index: index, children: pages),
          floatingActionButton: fab,
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: goTo,
            destinations: [
              for (var i = 0; i < _destinations.length; i++)
                NavigationDestination(
                  icon: icon(i, false),
                  selectedIcon: icon(i, true),
                  label: _destinations[i].$3,
                ),
            ],
          ),
        );
      },
    );
  }
}
