import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';
import 'category_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final cats = state.searchCategories(_q);
    final helpers = _q.trim().isEmpty ? const [] : state.searchHelpers(_q);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          autofocus: true,
          onChanged: (v) => setState(() => _q = v),
          decoration: const InputDecoration(
            hintText: 'e.g. passport, Excel, Wi‑Fi, anxiety…',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (_q.trim().isNotEmpty)
            MaxWidth(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.add_comment_outlined),
                    title: Text('Ask "${_q.trim()}"'),
                    subtitle: const Text('Post it as a request and get offers'),
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => AskScreen(initialTitle: _q.trim())),
                    ),
                  ),
                ),
              ),
            ),
          const MaxWidth(child: SectionHeader('Categories')),
          if (cats.isEmpty)
            const MaxWidth(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('No matching category – you can still ask!'),
              ),
            ),
          for (final c in cats)
            MaxWidth(
              child: ListTile(
                leading: CategoryIcon(c.id),
                title: Text(c.name),
                subtitle: Text(c.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => CategoryScreen(categoryId: c.id))),
              ),
            ),
          if (helpers.isNotEmpty) ...[
            const MaxWidth(child: SectionHeader('Associates')),
            for (final h in helpers)
              MaxWidth(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: HelperCard(h),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
