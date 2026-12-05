import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';
import 'category_screen.dart';
import 'helpers_screen.dart';
import 'notifications_screen.dart';
import 'request_detail_screen.dart';
import 'safety_screen.dart';
import 'search_screen.dart';
import 'shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _quickAsks = [
    ('government', 'ID / passport renewal', 'Renew my ID'),
    ('tech', 'Internet & Wi‑Fi', 'Fix my Wi‑Fi'),
    ('wellbeing', 'Someone to talk to', 'Talk to someone'),
    ('office', 'CV / résumé & cover letter', 'Write my CV'),
    ('errands', 'Wait in line for me', 'Wait in line'),
    ('legal', 'Contract review', 'Review a contract'),
  ];

  /// Categories shown on Home; the rest are one tap away under "See all".
  static const _featured = 8;

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final firstName = state.user?.name.split(' ').first ?? 'there';
    final team = kSampleHelpers.where((h) => h.online).take(3).toList();

    Widget section(Widget child) =>
        SliverToBoxAdapter(child: MaxWidth(maxWidth: 1000, child: child));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Compact pinned header: logo + greeting + notifications.
          SliverAppBar(
            pinned: true,
            titleSpacing: 16,
            title: Row(
              children: [
                const AppLogo(size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hi, $firstName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Search',
                onPressed: () => _push(context, const SearchScreen()),
                icon: const Icon(Icons.search),
              ),
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => _push(context, const NotificationsScreen()),
                icon: Badge(
                  isLabelVisible: state.unreadNotifications > 0,
                  label: Text('${state.unreadNotifications}'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          section(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How can we help today?',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  _SearchField(onTap: () => _push(context, const SearchScreen())),
                ],
              ),
            ),
          ),
          section(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _ErrandBanner(
                onTap: () => _push(context, const AskScreen(initialCategoryId: 'government')),
              ),
            ),
          ),
          section(const SectionHeader('Quick asks')),
          section(
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _quickAsks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final q = _quickAsks[i];
                  final c = categoryById(q.$1);
                  return ActionChip(
                    avatar: Icon(c.icon, size: 18, color: c.color),
                    label: Text(q.$3),
                    onPressed: () => _push(
                      context,
                      AskScreen(
                        initialCategoryId: q.$1,
                        initialSubcategory: q.$2,
                        initialTitle: q.$3,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          section(
            SectionHeader(
              'Categories',
              action: 'See all',
              onAction: () => _push(context, const AllCategoriesScreen()),
            ),
          ),
          section(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CategoryGrid(categories: kCategories.take(_featured).toList()),
            ),
          ),
          if (state.activeRequests.isNotEmpty) ...[
            section(
              SectionHeader(
                'Your active requests',
                action: 'See all',
                onAction: () => AppShell.of(context)?.goTo(Tabs.requests),
              ),
            ),
            for (final r in state.activeRequests.take(2))
              section(
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: CategoryIcon(r.categoryId, size: 20),
                      title: Text(
                        r.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        r.status == RequestStatus.open && r.offers.isNotEmpty
                            ? '${plural(r.offers.length, 'offer')} waiting'
                            : r.status.label,
                        style: TextStyle(color: r.status.color),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _push(context, RequestDetailScreen(requestId: r.id)),
                    ),
                  ),
                ),
              ),
          ],
          section(
            SectionHeader(
              'Our team · online now',
              action: 'See all',
              onAction: () => _push(context, const HelpersScreen()),
            ),
          ),
          for (final h in team)
            section(
              Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: HelperCard(h)),
            ),
          section(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: Card(
                color: Colors.red.withValues(alpha: 0.06),
                child: ListTile(
                  leading: const Icon(Icons.emergency_outlined, color: Colors.red),
                  title: const Text('In crisis or in danger?'),
                  subtitle: const Text('Emergency contacts & immediate help'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _push(context, const SafetyScreen()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchField({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Search services or associates',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Short promo for the government-errand service.
class _ErrandBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _ErrandBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.seed, AppTheme.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.account_balance, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Skip the queue',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'An associate handles the government office for you.',
                        style: TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
