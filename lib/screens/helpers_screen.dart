import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

enum _Sort { rating, price, jobs }

class HelpersScreen extends StatefulWidget {
  const HelpersScreen({super.key});

  @override
  State<HelpersScreen> createState() => _HelpersScreenState();
}

class _HelpersScreenState extends State<HelpersScreen> {
  String? _categoryId;
  bool _onlineOnly = false;
  bool _licensedOnly = false;
  bool _favouritesOnly = false;
  _Sort _sort = _Sort.rating;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<AppState>().favouriteHelperIds;
    final q = _query.toLowerCase();
    final helpers = kSampleHelpers.where((h) {
      if (_categoryId != null && !h.categoryIds.contains(_categoryId)) return false;
      if (_onlineOnly && !h.online) return false;
      if (_licensedOnly && !h.licensedProfessional) return false;
      if (_favouritesOnly && !favs.contains(h.id)) return false;
      if (q.isNotEmpty &&
          !(h.name.toLowerCase().contains(q) ||
              h.headline.toLowerCase().contains(q) ||
              h.skills.any((s) => s.toLowerCase().contains(q)))) {
        return false;
      }
      return true;
    }).toList();
    helpers.sort(
      (a, b) => switch (_sort) {
        _Sort.rating => b.rating.compareTo(a.rating),
        _Sort.price => a.hourlyRate.compareTo(b.hourlyRate),
        _Sort.jobs => b.jobsDone.compareTo(a.jobsDone),
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Our associates & professionals'),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _Sort.rating, child: Text('Top rated')),
              PopupMenuItem(value: _Sort.price, child: Text('Lowest price')),
              PopupMenuItem(value: _Sort.jobs, child: Text('Most experienced')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          MaxWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search name or skill',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('Online now'),
                  selected: _onlineOnly,
                  onSelected: (v) => setState(() => _onlineOnly = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Licensed pros'),
                  selected: _licensedOnly,
                  onSelected: (v) => setState(() => _licensedOnly = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.favorite_border, size: 18),
                  label: const Text('Saved'),
                  selected: _favouritesOnly,
                  onSelected: (v) => setState(() => _favouritesOnly = v),
                ),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: _categoryId,
                    hint: const Text('All categories'),
                    borderRadius: BorderRadius.circular(12),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All categories')),
                      for (final c in kCategories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (v) => setState(() => _categoryId = v),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: helpers.isEmpty
                ? const EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'No associates match',
                    message:
                        'Try removing a filter, or post a request and let associates come to you.',
                  )
                : _HelperGrid(helpers: helpers),
          ),
        ],
      ),
    );
  }
}

class _HelperGrid extends StatelessWidget {
  final List<Helper> helpers;
  const _HelperGrid({required this.helpers});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 900) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: helpers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => MaxWidth(child: HelperCard(helpers[i])),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 520,
        mainAxisExtent: 170,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: helpers.length,
      itemBuilder: (_, i) => HelperCard(helpers[i]),
    );
  }
}
