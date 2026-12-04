import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../data/sample_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';
import 'category_screen.dart';
import 'notifications_screen.dart';
import 'request_detail_screen.dart';
import 'safety_screen.dart';
import 'search_screen.dart';
import 'shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _quickAsks = [
    ('government', 'ID / passport renewal', 'Renew my ID for me'),
    ('tech', 'Internet & Wi‑Fi', 'Fix my Wi‑Fi'),
    ('wellbeing', 'Someone to talk to', 'I need someone to talk to'),
    ('office', 'CV / résumé & cover letter', 'Write my CV'),
    ('errands', 'Wait in line for me', 'Wait in line for me'),
    ('legal', 'Contract review', 'Review a contract'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final onlineHelpers = kSampleHelpers.where((h) => h.online).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: MaxWidth(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${state.user?.name.split(' ').first ?? 'there'} 👋',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Text(
                              'What do you need help with?',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Notifications',
                        onPressed: () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                        icon: Badge(
                          isLabelVisible: state.unreadNotifications > 0,
                          label: Text('${state.unreadNotifications}'),
                          child: const Icon(Icons.notifications_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: MaxWidth(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const SearchScreen())),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: scheme.outline),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Search help, services or associates…',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: scheme.outline),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Hero card
            SliverToBoxAdapter(
              child: MaxWidth(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, AppTheme.accent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Too busy for the queue?',
                                style: TextStyle(
                                  color: scheme.onPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'A verified associate can handle your government office '
                                'visit, paperwork and follow-ups for you.',
                                style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.9)),
                              ),
                              const SizedBox(height: 14),
                              FilledButton.tonal(
                                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const AskScreen(initialCategoryId: 'government'),
                                  ),
                                ),
                                child: const Text('Send someone for me'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.account_balance,
                          size: 72,
                          color: scheme.onPrimary.withValues(alpha: 0.85),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: MaxWidth(maxWidth: 1100, child: SectionHeader('Quick asks')),
            ),
            SliverToBoxAdapter(
              child: MaxWidth(
                maxWidth: 1100,
                child: SizedBox(
                  height: 44,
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
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AskScreen(
                              initialCategoryId: q.$1,
                              initialSubcategory: q.$2,
                              initialTitle: q.$3,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: MaxWidth(maxWidth: 1100, child: SectionHeader('Browse categories')),
            ),
            SliverToBoxAdapter(
              child: MaxWidth(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final columns = w >= 900
                          ? 6
                          : w >= 640
                          ? 5
                          : w >= 400
                          ? 4
                          : 3;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          // Height grows with the user's text-size setting.
                          mainAxisExtent: 84 + 40 * MediaQuery.textScalerOf(context).scale(1),
                        ),
                        itemCount: kCategories.length,
                        itemBuilder: (_, i) => CategoryTile(
                          category: kCategories[i],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CategoryScreen(categoryId: kCategories[i].id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (state.activeRequests.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: MaxWidth(
                  maxWidth: 1100,
                  child: SectionHeader(
                    'Your active requests',
                    action: 'See all',
                    onAction: () => AppShell.of(context)?.goTo(1),
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: state.activeRequests.take(3).length,
                itemBuilder: (_, i) {
                  final r = state.activeRequests[i];
                  return MaxWidth(
                    maxWidth: 1100,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Card(
                        child: ListTile(
                          leading: CategoryIcon(r.categoryId),
                          title: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: StatusChip(r.status),
                            ),
                          ),
                          trailing: r.status == RequestStatus.open && r.offers.isNotEmpty
                              ? Badge(label: Text('${r.offers.length} offers'))
                              : const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => RequestDetailScreen(requestId: r.id)),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
            SliverToBoxAdapter(
              child: MaxWidth(
                maxWidth: 1100,
                child: SectionHeader(
                  'Associates online now',
                  action: 'See all',
                  onAction: () => AppShell.of(context)?.goTo(3),
                ),
              ),
            ),
            SliverList.builder(
              itemCount: onlineHelpers.take(4).length,
              itemBuilder: (_, i) => MaxWidth(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: HelperCard(onlineHelpers[i]),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: MaxWidth(
                maxWidth: 1100,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  child: Card(
                    color: Colors.red.withValues(alpha: 0.06),
                    child: ListTile(
                      leading: const Icon(Icons.emergency_outlined, color: Colors.red),
                      title: const Text('In crisis or in danger?'),
                      subtitle: const Text('Get immediate help and emergency contacts'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => const SafetyScreen())),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
