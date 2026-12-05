import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';

/// Public Q&A: anyone can ask; only Ask Anything associates and approved
/// professionals answer.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final posts = state.community.where((p) => _filter == null || p.categoryId == _filter).toList();
    final usedCats = {for (final p in state.community) p.categoryId}.toList();

    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Compose prompt: replaces the old header action + paragraph.
          MaxWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _askSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(Icons.edit_outlined, color: scheme.onPrimaryContainer),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ask the community',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Free · answered by our associates',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                for (final id in usedCats) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(categoryById(id).name),
                    selected: _filter == id,
                    onSelected: (_) => setState(() => _filter = id),
                  ),
                ],
              ],
            ),
          ),
          if (posts.isEmpty)
            const EmptyState(
              icon: Icons.forum_outlined,
              title: 'No questions yet',
              message: 'Be the first to ask in this category.',
            ),
          for (final post in posts)
            MaxWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: _PostCard(post: post),
              ),
            ),
        ],
      ),
    );
  }

  void _askSheet(BuildContext context) {
    final q = TextEditingController();
    final d = TextEditingController();
    String cat = 'other';
    bool anon = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ask the community', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: cat,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final c in kCategories) DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setSheet(() => cat = v!),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: q,
                decoration: const InputDecoration(labelText: 'Your question'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: d,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Details (optional)'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: anon,
                onChanged: (v) => setSheet(() => anon = v),
                title: const Text('Post anonymously'),
              ),
              FilledButton(
                onPressed: () {
                  if (q.text.trim().length < 5) return;
                  context.read<AppState>().askCommunity(cat, q.text.trim(), d.text.trim(), anon);
                  Navigator.pop(sheetContext);
                },
                child: const Text('Post question'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final CommunityPost post;
  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final c = categoryById(post.categoryId);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => PostDetailScreen(post: post))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(c.icon, size: 16, color: c.color),
                  const SizedBox(width: 6),
                  Text(c.name, style: TextStyle(color: c.color, fontSize: 12)),
                  const Spacer(),
                  Text(
                    '${post.author} · ${timeAgo(post.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                post.question,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              if (post.answers.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  post.answers.first.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  _UpvoteButton(post: post),
                  const SizedBox(width: 12),
                  const Icon(Icons.chat_bubble_outline, size: 18),
                  const SizedBox(width: 4),
                  Text(plural(post.answers.length, 'answer')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpvoteButton extends StatelessWidget {
  final CommunityPost post;
  const _UpvoteButton({required this.post});

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () => context.read<AppState>().toggleUpvote(post),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Icon(
            post.upvotedByMe ? Icons.thumb_up : Icons.thumb_up_outlined,
            size: 18,
            color: post.upvotedByMe ? Theme.of(context).colorScheme.primary : null,
          ),
          const SizedBox(width: 4),
          Text('${post.upvotes}'),
        ],
      ),
    ),
  );
}

class PostDetailScreen extends StatefulWidget {
  final CommunityPost post;
  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  @override
  Widget build(BuildContext context) {
    context.watch<AppState>();
    final p = widget.post;
    return Scaffold(
      appBar: AppBar(title: const Text('Question')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                MaxWidth(
                  maxWidth: 720,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.question,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${p.author} · ${timeAgo(p.createdAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (p.details.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(p.details, style: Theme.of(context).textTheme.bodyLarge),
                      ],
                      const SizedBox(height: 8),
                      _UpvoteButton(post: p),
                      const Divider(height: 32),
                      Text(
                        plural(p.answers.length, 'answer'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      for (final a in p.answers)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        a.author,
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                      if (a.byVerifiedHelper) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.verified, size: 16, color: Colors.blue),
                                        const Text(
                                          ' Ask Anything associate',
                                          style: TextStyle(fontSize: 12, color: Colors.blue),
                                        ),
                                      ],
                                      const Spacer(),
                                      Text(
                                        timeAgo(a.createdAt),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(a.text),
                                  const SizedBox(height: 6),
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () => setState(() => a.helpful++),
                                    icon: const Icon(Icons.thumb_up_alt_outlined, size: 16),
                                    label: Text('Helpful (${a.helpful})'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: MaxWidth(
              maxWidth: 720,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.verified_outlined),
                    title: Text(
                      p.answers.isEmpty
                          ? 'An Ask Anything associate will answer soon'
                          : 'Answers come only from our associates & approved professionals',
                    ),
                    subtitle: const Text('Need personal help with this?'),
                    trailing: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AskScreen(initialCategoryId: p.categoryId, initialTitle: p.question),
                        ),
                      ),
                      child: const Text('Ask privately'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
