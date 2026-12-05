import 'package:material_ui/material_ui.dart';

import '../data/categories.dart';
import '../data/sample_data.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';
import 'safety_screen.dart';

class CategoryScreen extends StatelessWidget {
  final String categoryId;
  const CategoryScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final c = categoryById(categoryId);
    final helpers = kSampleHelpers.where((h) => h.categoryIds.contains(c.id)).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    void ask([String? sub]) => Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AskScreen(initialCategoryId: c.id, initialSubcategory: sub),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(c.name)),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton.icon(
          onPressed: ask,
          icon: const Icon(Icons.add_comment_outlined),
          label: const Text('Ask now'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          MaxWidth(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CategoryIcon(c.id, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(c.description, style: Theme.of(context).textTheme.bodyLarge),
                  ),
                ],
              ),
            ),
          ),
          if (c.sensitive)
            MaxWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  color: Colors.red.withValues(alpha: 0.06),
                  child: ListTile(
                    leading: const Icon(Icons.info_outline, color: Colors.red),
                    title: const Text('Not for emergencies'),
                    subtitle: const Text(
                      'If you or someone else is in immediate danger, contact emergency services now.',
                    ),
                    onTap: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const SafetyScreen())),
                  ),
                ),
              ),
            ),
          if (c.inPerson)
            MaxWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Card(
                  color: Colors.blue.withValues(alpha: 0.06),
                  child: const ListTile(
                    leading: Icon(Icons.directions_walk, color: Colors.blue),
                    title: Text('Done in person, on your behalf'),
                    subtitle: Text(
                      'Done by our background-checked associates. You get photo updates and receipts, '
                      'and sign a limited authorization letter where an office requires it.',
                    ),
                  ),
                ),
              ),
            ),
          const MaxWidth(child: SectionHeader('What do you need?')),
          MaxWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in c.subcategories)
                    ActionChip(label: Text(s), onPressed: () => ask(s)),
                ],
              ),
            ),
          ),
          MaxWidth(child: SectionHeader('Top associates (${helpers.length})')),
          if (helpers.isEmpty)
            const MaxWidth(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Post a request and we will match you with the right person.'),
              ),
            ),
          for (final h in helpers)
            MaxWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: HelperCard(h),
              ),
            ),
        ],
      ),
    );
  }
}

/// Every help category in one grid.
class AllCategoriesScreen extends StatelessWidget {
  const AllCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('All categories')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [const MaxWidth(child: CategoryGrid(categories: kCategories))],
    ),
  );
}
