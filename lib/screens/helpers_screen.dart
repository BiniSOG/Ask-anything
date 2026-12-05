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

  Future<void> _pickCategory() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, controller) => ListView(
          controller: controller,
          children: [
            ListTile(
              leading: const Icon(Icons.apps),
              title: const Text('All categories'),
              trailing: _categoryId == null ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final c in kCategories)
              ListTile(
                leading: Icon(c.icon, color: c.color),
                title: Text(c.name),
                trailing: _categoryId == c.id ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, c.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _categoryId = picked.isEmpty ? null : picked);
  }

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
        title: const Text('Our team'),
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
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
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
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  avatar: Icon(
                    Icons.category_outlined,
                    size: 18,
                    color: _categoryId == null ? null : categoryById(_categoryId!).color,
                  ),
                  label: Text(_categoryId == null ? 'Category' : categoryById(_categoryId!).name),
                  selected: _categoryId != null,
                  showCheckmark: false,
                  onSelected: (_) => _pickCategory(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Online'),
                  selected: _onlineOnly,
                  onSelected: (v) => setState(() => _onlineOnly = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Professionals'),
                  selected: _licensedOnly,
                  onSelected: (v) => setState(() => _licensedOnly = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Saved'),
                  selected: _favouritesOnly,
                  onSelected: (v) => setState(() => _favouritesOnly = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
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
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: helpers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => MaxWidth(child: HelperCard(helpers[i])),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 520,
        mainAxisExtent: 104,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: helpers.length,
      itemBuilder: (_, i) => HelperCard(helpers[i]),
    );
  }
}
