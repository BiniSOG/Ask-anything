import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';
import 'request_detail_screen.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My requests'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Active (${state.activeRequests.length})'),
              Tab(text: 'History (${state.pastRequests.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestList(
              requests: state.activeRequests,
              empty: EmptyState(
                icon: Icons.assignment_outlined,
                title: 'No active requests',
                message: 'Ask a question or request a service – associates respond fast.',
                action: FilledButton.icon(
                  onPressed: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const AskScreen())),
                  icon: const Icon(Icons.add),
                  label: const Text('Ask for help'),
                ),
              ),
            ),
            _RequestList(
              requests: state.pastRequests,
              empty: const EmptyState(
                icon: Icons.history,
                title: 'Nothing here yet',
                message: 'Completed and cancelled requests will appear here.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  final List<HelpRequest> requests;
  final Widget empty;
  const _RequestList({required this.requests, required this.empty});

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) return empty;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final r = requests[i];
        final helper = helperById(r.assignedHelperId);
        return MaxWidth(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => RequestDetailScreen(requestId: r.id))),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CategoryIcon(r.categoryId),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.title,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [r.mode.label, r.urgency.label, timeAgo(r.createdAt)].join(' · '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              StatusChip(r.status),
                              if (r.status == RequestStatus.open)
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(
                                    r.offers.isEmpty
                                        ? 'Finding associates…'
                                        : plural(r.offers.length, 'offer'),
                                  ),
                                ),
                              if (helper != null)
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  avatar: HelperAvatar(helper, radius: 10),
                                  label: Text(helper.name),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
