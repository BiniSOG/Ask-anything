import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../models/models.dart';
import '../screens/helper_profile_screen.dart';
import '../state/app_state.dart';

/// Constrains content width on large screens (web / tablets).
///
/// Only limits width: its height always follows the child (`heightFactor: 1`),
/// so it is safe in slots with loose height such as `bottomNavigationBar`.
class MaxWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const MaxWidth({super.key, required this.child, this.maxWidth = 900});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      // Fill the available width so content stays left-aligned.
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// The Ask Anything logo (same artwork as the launcher icon).
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icon/app_logo.png',
    width: size,
    height: size,
    semanticLabel: 'Ask Anything logo',
  );
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 8, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

class HelperAvatar extends StatelessWidget {
  final Helper helper;
  final double radius;
  const HelperAvatar(this.helper, {super.key, this.radius = 24});

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      CircleAvatar(
        radius: radius,
        backgroundColor: helper.avatarColor.withValues(alpha: 0.15),
        child: Text(
          helper.initials,
          style: TextStyle(
            color: helper.avatarColor,
            fontWeight: FontWeight.w700,
            fontSize: radius * 0.7,
          ),
        ),
      ),
      if (helper.online)
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: radius * 0.5,
            height: radius * 0.5,
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
            ),
          ),
        ),
    ],
  );
}

class RatingLabel extends StatelessWidget {
  final double rating;
  final int count;
  const RatingLabel(this.rating, this.count, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
      const SizedBox(width: 2),
      Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600)),
      Text(' ($count)', style: TextStyle(color: Theme.of(context).colorScheme.outline)),
    ],
  );
}

class TrustBadges extends StatelessWidget {
  final Helper helper;
  const TrustBadges(this.helper, {super.key});

  @override
  Widget build(BuildContext context) {
    final badges = <(IconData, String, Color)>[
      if (helper.licensedProfessional)
        (Icons.workspace_premium, 'Approved professional', Colors.purple)
      else
        (Icons.verified, 'Ask Anything associate', Colors.blue),
      if (helper.backgroundChecked) (Icons.shield_outlined, 'Background checked', Colors.teal),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final b in badges)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: b.$3.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(b.$1, size: 14, color: b.$3),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    b.$2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: b.$3),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class HelperCard extends StatelessWidget {
  final Helper helper;
  const HelperCard(this.helper, {super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<AppState>().favouriteHelperIds.contains(helper.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => HelperProfileScreen(helperId: helper.id))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HelperAvatar(helper, radius: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            helper.name,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ),
                        if (fav) const Icon(Icons.favorite, size: 18, color: Colors.pink),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      helper.headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        RatingLabel(helper.rating, helper.reviewCount),
                        Text(
                          '\$${helper.hourlyRate.toStringAsFixed(0)}/hr',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Replies ${helper.responseTime}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TrustBadges(helper),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  final HelpCategory category;
  final VoidCallback onTap;
  const CategoryTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(category.icon, color: category.color, size: 28),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class StatusChip extends StatelessWidget {
  final RequestStatus status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: status.color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(status.icon, size: 14, color: status.color),
        const SizedBox(width: 4),
        Text(
          status.label,
          style: TextStyle(fontSize: 12, color: status.color, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class CategoryIcon extends StatelessWidget {
  final String categoryId;
  final double size;
  const CategoryIcon(this.categoryId, {super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final c = categoryById(categoryId);
    return Container(
      padding: EdgeInsets.all(size * 0.45),
      decoration: BoxDecoration(
        color: c.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(c.icon, color: c.color, size: size),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.outline),
          ),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    ),
  );
}

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${d.day}/${d.month}/${d.year}';
}

String formatDate(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

String money(double v) =>
    '${v < 0 ? '-' : ''}\$${v.abs().toStringAsFixed(v.abs() % 1 == 0 ? 0 : 2)}';
