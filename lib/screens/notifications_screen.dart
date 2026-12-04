import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';
import 'request_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (state.unreadNotifications > 0)
            TextButton(onPressed: state.markAllRead, child: const Text('Mark all read')),
        ],
      ),
      body: state.notifications.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none,
              title: 'All caught up',
              message: 'Offers, messages and updates will show up here.',
            )
          : ListView.builder(
              itemCount: state.notifications.length,
              itemBuilder: (_, i) {
                final n = state.notifications[i];
                return MaxWidth(
                  child: ListTile(
                    tileColor: n.read
                        ? null
                        : Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                    leading: CircleAvatar(child: Icon(n.icon)),
                    title: Text(
                      n.title,
                      style: TextStyle(fontWeight: n.read ? FontWeight.normal : FontWeight.w700),
                    ),
                    subtitle: Text(n.body),
                    trailing: Text(timeAgo(n.date), style: Theme.of(context).textTheme.bodySmall),
                    onTap: () {
                      state.markRead(n);
                      if (n.requestId != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RequestDetailScreen(requestId: n.requestId!),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
