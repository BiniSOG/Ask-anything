import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Wallet & payments. Payments for accepted offers are held in escrow
/// until the user confirms the job is done.
///
/// Demo only: integrate a payment provider (Stripe, Chapa, Telebirr,
/// M-Pesa, PayPal…) in place of [AppState.topUp] for production.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  static const _methods = [
    (Icons.credit_card, 'Card'),
    (Icons.phone_android, 'Mobile money'),
    (Icons.account_balance, 'Bank transfer'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxWidth(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [scheme.primary, AppTheme.accent]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available balance',
                        style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        money(state.walletBalance),
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.lock_outline, size: 16, color: scheme.onPrimary),
                          const SizedBox(width: 6),
                          Text(
                            '${money(state.escrowHeld)} held in escrow',
                            style: TextStyle(color: scheme.onPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonalIcon(
                        onPressed: () => _topUp(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Top up'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.verified_user_outlined),
                    title: Text('Protected payments'),
                    subtitle: Text(
                      'Money is released to the associate only after you mark the job done. '
                      'Cancelled jobs are refunded. Never pay associates outside the app.',
                    ),
                  ),
                ),
                const SectionHeader('Transactions'),
                if (state.transactions.isEmpty)
                  const Padding(padding: EdgeInsets.all(16), child: Text('No transactions yet.')),
                for (final t in state.transactions)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (t.amount >= 0 ? Colors.green : Colors.orange).withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(
                        t.amount > 0
                            ? Icons.south_west
                            : t.amount < 0
                            ? Icons.north_east
                            : Icons.check,
                        color: t.amount >= 0 ? Colors.green : Colors.orange,
                      ),
                    ),
                    title: Text(t.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${t.status} · ${formatDate(t.date)}'),
                    trailing: t.amount == 0
                        ? null
                        : Text(
                            '${t.amount > 0 ? '+' : ''}${money(t.amount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: t.amount > 0 ? Colors.green : null,
                            ),
                          ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _topUp(BuildContext context) {
    double amount = 25;
    String method = _methods.first.$2;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Top up wallet', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final a in const [10.0, 25.0, 50.0, 100.0])
                      ChoiceChip(
                        label: Text(money(a)),
                        selected: amount == a,
                        onSelected: (_) => setSheet(() => amount = a),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final m in _methods)
                  ListTile(
                    leading: Icon(m.$1),
                    title: Text(m.$2),
                    trailing: method == m.$2
                        ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                        : const Icon(Icons.circle_outlined),
                    onTap: () => setSheet(() => method = m.$2),
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    context.read<AppState>().topUp(amount, method);
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${money(amount)} added to your wallet')),
                    );
                  },
                  child: Text('Add ${money(amount)}'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
