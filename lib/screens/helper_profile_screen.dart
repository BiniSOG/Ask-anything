import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../data/sample_data.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';

class HelperProfileScreen extends StatelessWidget {
  final String helperId;
  const HelperProfileScreen({super.key, required this.helperId});

  @override
  Widget build(BuildContext context) {
    final h = helperById(helperId)!;
    final state = context.watch<AppState>();
    final fav = state.favouriteHelperIds.contains(h.id);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: fav ? 'Remove from saved' : 'Save associate',
            onPressed: () => state.toggleFavourite(h.id),
            icon: Icon(
              fav ? Icons.favorite : Icons.favorite_border,
              color: fav ? Colors.pink : null,
            ),
          ),
          IconButton(
            tooltip: 'Report',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Thanks – our safety team will review this profile.')),
            ),
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$${h.hourlyRate.toStringAsFixed(0)}/hr',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text('starting price', style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => AskScreen(directHelperId: h.id))),
                icon: const Icon(Icons.send),
                label: Text('Request ${h.name.split(' ').first}'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  HelperAvatar(h, radius: 48),
                  const SizedBox(height: 12),
                  Text(
                    h.name,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(h.headline, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(
                    '${h.city} · ${h.online ? 'Online now' : 'Replies ${h.responseTime}'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TrustBadges(h),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _stat(context, h.rating.toStringAsFixed(1), 'Rating'),
                          _stat(context, '${h.reviewCount}', 'Reviews'),
                          _stat(context, '${h.jobsDone}', 'Jobs done'),
                          _stat(context, '\$${h.hourlyRate.toStringAsFixed(0)}', 'Per hour'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const MaxWidth(maxWidth: 720, child: SectionHeader('About')),
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(h.bio, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
          const MaxWidth(maxWidth: 720, child: SectionHeader('Helps with')),
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final id in h.categoryIds)
                    Chip(
                      avatar: Icon(categoryById(id).icon, size: 18, color: categoryById(id).color),
                      label: Text(categoryById(id).name),
                    ),
                ],
              ),
            ),
          ),
          const MaxWidth(maxWidth: 720, child: SectionHeader('Skills')),
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final s in h.skills) Chip(label: Text(s))],
              ),
            ),
          ),
          const MaxWidth(maxWidth: 720, child: SectionHeader('Languages')),
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(h.languages.join(' · ')),
            ),
          ),
          const MaxWidth(maxWidth: 720, child: SectionHeader('Recent reviews')),
          for (final review in _reviewsFor(h.name))
            MaxWidth(
              maxWidth: 720,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(review.$1[0])),
                    title: Row(
                      children: [
                        Text(review.$1),
                        const SizedBox(width: 8),
                        ...List.generate(
                          review.$2,
                          (_) => const Icon(Icons.star, size: 14, color: Colors.amber),
                        ),
                      ],
                    ),
                    subtitle: Text(review.$3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) => Column(
    children: [
      Text(
        value,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );

  List<(String, int, String)> _reviewsFor(String name) {
    final first = name.split(' ').first;
    return [
      ('Abebe', 5, '$first was patient, professional and fast. Highly recommended!'),
      ('Liya', 5, 'Kept me updated the whole time. Will book again.'),
      ('Samuel', 4, 'Great result, took slightly longer than expected.'),
    ];
  }
}
