import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'helper_profile_screen.dart';
import 'wallet_screen.dart';

class RequestDetailScreen extends StatelessWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final r = state.requestById(requestId);
    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.search_off, title: 'Request not found', message: ''),
      );
    }
    final c = categoryById(r.categoryId);
    final helper = helperById(r.assignedHelperId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request'),
        actions: [
          if (r.isActive)
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'cancel') {
                  final ok = await _confirm(
                    context,
                    'Cancel this request?',
                    r.agreedPrice != null
                        ? 'The amount in escrow will be refunded to your wallet.'
                        : null,
                  );
                  if (ok) state.setStatus(r, RequestStatus.cancelled);
                } else if (v == 'report') {
                  _report(context);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'cancel', child: Text('Cancel request')),
                PopupMenuItem(value: 'report', child: Text('Report a problem')),
              ],
            ),
        ],
      ),
      bottomNavigationBar: helper == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: MaxWidth(
                  maxWidth: 720,
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => ChatScreen(requestId: r.id))),
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: Text('Chat with ${helper.name.split(' ').first}'),
                        ),
                      ),
                      if (r.mode == HelpMode.voice || r.mode == HelpMode.video) ...[
                        const SizedBox(width: 10),
                        IconButton.filledTonal(
                          iconSize: 26,
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Starting ${r.mode.label.toLowerCase()}…')),
                          ),
                          icon: Icon(r.mode.icon),
                        ),
                      ],
                    ],
                  ),
                ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryIcon(r.categoryId),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          [c.name, if (r.subcategory != null) r.subcategory].join(' › '),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    r.title,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  StatusChip(r.status),
                  const SizedBox(height: 14),
                  Text(r.description, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 14),
                  _Progress(status: r.status),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _info(Icons.schedule, 'Posted', timeAgo(r.createdAt)),
                        _info(r.mode.icon, 'Help mode', r.mode.label),
                        _info(Icons.bolt, 'Urgency', r.urgency.label),
                        if (r.location != null && r.location!.isNotEmpty)
                          _info(Icons.place_outlined, 'Location', r.location!),
                        if (r.preferredDate != null)
                          _info(Icons.event, 'Preferred date', formatDate(r.preferredDate!)),
                        if (r.budget != null) _info(Icons.attach_money, 'Budget', money(r.budget!)),
                        if (r.agreedPrice != null)
                          _info(
                            Icons.lock_outline,
                            'Agreed price (in escrow)',
                            money(r.agreedPrice!),
                          ),
                        if (r.anonymous)
                          _info(Icons.visibility_off_outlined, 'Privacy', 'Anonymous'),
                        if (r.attachments.isNotEmpty)
                          _info(Icons.attach_file, 'Attachments', r.attachments.join(', ')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (helper != null) ...[
            const MaxWidth(maxWidth: 720, child: SectionHeader('Your associate')),
            MaxWidth(
              maxWidth: 720,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HelperCard(helper),
              ),
            ),
            if (r.status == RequestStatus.matched || r.status == RequestStatus.inProgress)
              MaxWidth(
                maxWidth: 720,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await _confirm(
                        context,
                        'Mark as completed?',
                        'This releases ${money(r.agreedPrice ?? 0)} from escrow to ${helper.name}.',
                      );
                      if (ok) state.setStatus(r, RequestStatus.completed);
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Job done – release payment'),
                  ),
                ),
              ),
            if (r.status == RequestStatus.completed)
              MaxWidth(
                maxWidth: 720,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: r.myRating == null
                      ? FilledButton.icon(
                          onPressed: () => _rateDialog(context, r, helper),
                          icon: const Icon(Icons.star_outline),
                          label: Text('Rate ${helper.name.split(' ').first}'),
                        )
                      : Card(
                          child: ListTile(
                            leading: const Icon(Icons.star, color: Colors.amber),
                            title: Text('You rated ${r.myRating}/5'),
                            subtitle: (r.myReview ?? '').isEmpty ? null : Text(r.myReview!),
                          ),
                        ),
                ),
              ),
          ],
          if (r.status == RequestStatus.open) ...[
            MaxWidth(
              maxWidth: 720,
              child: SectionHeader(
                r.offers.isEmpty ? 'Finding associates…' : 'Offers (${r.offers.length})',
              ),
            ),
            if (r.offers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            for (final o in r.offers)
              MaxWidth(
                maxWidth: 720,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _OfferCard(request: r, offer: o),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) => ListTile(
    dense: true,
    leading: Icon(icon, size: 20),
    title: Text(label),
    trailing: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Text(
        value,
        textAlign: TextAlign.end,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
  );

  static Future<bool> _confirm(BuildContext context, String title, String? body) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    );
    return r ?? false;
  }

  static void _report(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Report a problem', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            for (final reason in const [
              'Associate asked for payment outside the app',
              'Inappropriate behaviour',
              'Asked for passwords or PINs',
              'Did not show up / no progress',
              'Something else',
            ])
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(reason),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Thanks. Our trust & safety team will review within 24h.'),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  static void _rateDialog(BuildContext context, HelpRequest r, Helper helper) {
    int stars = 5;
    final review = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('How was ${helper.name.split(' ').first}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setState(() => stars = i),
                      icon: Icon(
                        i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: Colors.amber,
                        size: 34,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: review,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Write a short review (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Later')),
            FilledButton(
              onPressed: () {
                context.read<AppState>().rate(r, stars, review.text.trim());
                Navigator.pop(dialogContext);
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  final RequestStatus status;
  const _Progress({required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == RequestStatus.cancelled) return const SizedBox.shrink();
    const steps = [
      RequestStatus.open,
      RequestStatus.matched,
      RequestStatus.inProgress,
      RequestStatus.completed,
    ];
    const labels = ['Posted', 'Matched', 'In progress', 'Done'];
    final current = steps.indexOf(status);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Column(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: i <= current ? scheme.primary : scheme.outlineVariant,
                  child: Icon(
                    i < current ? Icons.check : Icons.circle,
                    size: i < current ? 14 : 8,
                    color: scheme.onPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(labels[i], style: const TextStyle(fontSize: 11)),
              ],
            ),
            if (i < steps.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 16),
                  color: i < current ? scheme.primary : scheme.outlineVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final HelpRequest request;
  final Offer offer;
  const _OfferCard({required this.request, required this.offer});

  @override
  Widget build(BuildContext context) {
    final h = helperById(offer.helperId)!;
    final state = context.read<AppState>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => HelperProfileScreen(helperId: h.id))),
              child: Row(
                children: [
                  HelperAvatar(h),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        RatingLabel(h.rating, h.reviewCount),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        money(offer.price),
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(offer.eta, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(offer.message),
            const SizedBox(height: 10),
            TrustBadges(h),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final ok = state.acceptOffer(request, offer);
                  if (!ok) {
                    final top = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Not enough balance'),
                        content: Text(
                          'You need ${money(offer.price)} but have ${money(state.walletBalance)}. Top up your wallet?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Top up'),
                          ),
                        ],
                      ),
                    );
                    if (top == true && context.mounted) {
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const WalletScreen()));
                    }
                  }
                },
                child: Text('Accept for ${money(offer.price)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
