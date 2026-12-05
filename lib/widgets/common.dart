import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../models/models.dart';
import '../screens/category_screen.dart';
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
    padding: const EdgeInsets.fromLTRB(16, 28, 8, 10),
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

/// Compact associate row: name + trust mark + price, headline, rating & reply time.
/// The full set of badges lives on the profile screen.
class HelperCard extends StatelessWidget {
  final Helper helper;
  const HelperCard(this.helper, {super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<AppState>().favouriteHelperIds.contains(helper.id);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => HelperProfileScreen(helperId: helper.id))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
          child: Row(
            children: [
              HelperAvatar(helper, radius: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            helper.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 4),
                        TrustMark(helper),
                        if (fav) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.favorite, size: 15, color: Colors.pink),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      helper.headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    const SizedBox(height: 6),
                    // One line that truncates instead of overflowing on narrow screens.
                    Text.rich(
                      TextSpan(
                        children: [
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                          ),
                          TextSpan(
                            text: ' ${helper.rating.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: ' (${helper.reviewCount})  ·  Replies ${helper.responseTime}',
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${helper.hourlyRate.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  Text('per hour', style: theme.textTheme.labelSmall?.copyWith(color: muted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small icon next to a name: associate (blue check) or approved professional.
class TrustMark extends StatelessWidget {
  final Helper helper;
  const TrustMark(this.helper, {super.key});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: helper.licensedProfessional ? 'Approved professional' : 'Ask Anything associate',
    child: Icon(
      helper.licensedProfessional ? Icons.workspace_premium : Icons.verified,
      size: 17,
      color: helper.licensedProfessional ? Colors.purple : Colors.blue,
    ),
  );
}

/// Sticky action area for the bottom of detail screens and forms:
/// separated from content by a hairline, padded, and safe-area aware.
class BottomActionBar extends StatelessWidget {
  final Widget child;
  const BottomActionBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : scheme.surfaceContainer,
        border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: MaxWidth(maxWidth: 720, child: child),
        ),
      ),
    );
  }
}

/// "1 offer", "3 offers".
String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

/// Category shortcut: a soft-coloured icon tile with a label underneath.
class CategoryTile extends StatelessWidget {
  final HelpCategory category;
  final VoidCallback onTap;
  const CategoryTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(category.icon, color: category.color, size: 26),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              category.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, height: 1.2),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Non-scrolling grid of [CategoryTile]s; 4 columns on phones, more on wide screens.
class CategoryGrid extends StatelessWidget {
  final List<HelpCategory> categories;
  const CategoryGrid({super.key, required this.categories});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final w = constraints.maxWidth;
      final columns = w >= 900
          ? 8
          : w >= 600
          ? 6
          : 4;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 6,
          crossAxisSpacing: 4,
          // Room for the icon plus two lines of label, scaled with text size.
          mainAxisExtent: 72 + 34 * MediaQuery.textScalerOf(context).scale(1),
        ),
        itemCount: categories.length,
        itemBuilder: (context, i) => CategoryTile(
          category: categories[i],
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => CategoryScreen(categoryId: categories[i].id))),
        ),
      );
    },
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
