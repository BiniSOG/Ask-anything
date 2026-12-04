import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'info_screens.dart';
import 'notifications_screen.dart';
import 'safety_screen.dart';
import 'wallet_screen.dart';

/// Languages offered in settings. Wire these to `flutter_localizations`
/// + ARB files to translate the UI.
const kLanguages = ['English', 'Amharic', 'Afaan Oromo', 'Tigrinya', 'Arabic', 'French'];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    final scheme = Theme.of(context).colorScheme;
    final completed = state.requests.where((r) => r.status == RequestStatus.completed).length;

    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          user.initials,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(user.email, style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(
                                    '${state.requests.length} requests · $completed done',
                                  ),
                                ),
                                if (user.isHelper)
                                  const Chip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: Icon(Icons.volunteer_activism, size: 16),
                                    label: Text('Helper'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit profile',
                        onPressed: () => push(const EditProfileScreen()),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: scheme.primaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.volunteer_activism),
                  title: Text(user.isHelper ? 'Your helper profile' : 'Become a helper'),
                  subtitle: Text(
                    user.isHelper
                        ? 'Helping in ${user.helperCategoryIds.length} categories'
                        : 'Earn money helping people with your skills',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => push(const BecomeHelperScreen()),
                ),
              ),
            ),
          ),
          _group(context, 'Account', [
            _tile(
              Icons.account_balance_wallet_outlined,
              'Wallet & payments',
              () => push(const WalletScreen()),
              trailing: Text(money(state.walletBalance)),
            ),
            _tile(
              Icons.notifications_outlined,
              'Notifications',
              () => push(const NotificationsScreen()),
            ),
            _tile(Icons.lock_outline, 'Privacy & data', () => push(const PrivacyScreen())),
          ]),
          _group(context, 'Preferences', [
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Appearance'),
              trailing: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode, size: 18)),
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto, size: 18),
                  ),
                  ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode, size: 18)),
                ],
                selected: {state.themeMode},
                onSelectionChanged: (s) => state.setThemeMode(s.first),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.text_fields),
              title: const Text('Text size'),
              subtitle: Slider(
                value: state.textScale,
                min: 0.9,
                max: 1.4,
                divisions: 5,
                label: '${(state.textScale * 100).round()}%',
                onChanged: state.setTextScale,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language'),
              trailing: DropdownButton<String>(
                value: user.language,
                underline: const SizedBox.shrink(),
                items: [for (final l in kLanguages) DropdownMenuItem(value: l, child: Text(l))],
                onChanged: (v) {
                  user.language = v!;
                  state.updateProfile(user);
                },
              ),
            ),
          ]),
          _group(context, 'Support', [
            _tile(
              Icons.health_and_safety_outlined,
              'Safety centre',
              () => push(const SafetyScreen()),
            ),
            _tile(Icons.help_outline, 'Help centre & FAQ', () => push(const HelpCenterScreen())),
            _tile(
              Icons.description_outlined,
              'Terms & community guidelines',
              () => push(const TermsScreen()),
            ),
            _tile(Icons.info_outline, 'About Ask Anything', () {
              showAboutDialog(
                context: context,
                applicationName: 'Ask Anything',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Help for adults, about anything.',
              );
            }),
          ]),
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Sign out?'),
                      content: const Text('Local data on this device will be cleared.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Sign out'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) state.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, String title, List<Widget> children) => MaxWidth(
    maxWidth: 720,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(child: Column(children: children)),
        ),
      ],
    ),
  );

  Widget _tile(IconData icon, String title, VoidCallback onTap, {Widget? trailing}) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: trailing ?? const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name, _email, _phone, _city;

  @override
  void initState() {
    super.initState();
    final u = context.read<AppState>().user!;
    _name = TextEditingController(text: u.name);
    _email = TextEditingController(text: u.email);
    _phone = TextEditingController(text: u.phone);
    _city = TextEditingController(text: u.city);
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxWidth(
            maxWidth: 560,
            child: Column(
              children: [
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _city,
                  decoration: const InputDecoration(labelText: 'City'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final state = context.read<AppState>();
                      final u = state.user!
                        ..name = _name.text.trim().isEmpty ? state.user!.name : _name.text.trim()
                        ..email = _email.text.trim()
                        ..phone = _phone.text.trim()
                        ..city = _city.text.trim();
                      state.updateProfile(u);
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BecomeHelperScreen extends StatefulWidget {
  const BecomeHelperScreen({super.key});

  @override
  State<BecomeHelperScreen> createState() => _BecomeHelperScreenState();
}

class _BecomeHelperScreenState extends State<BecomeHelperScreen> {
  late final Set<String> _selected;
  late final TextEditingController _bio;
  bool _agree = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AppState>().user!;
    _selected = {...u.helperCategoryIds};
    _bio = TextEditingController(text: u.helperBio);
    _agree = u.isHelper;
  }

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Become a helper')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxWidth(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How it works',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '1. Choose what you can help with\n'
                          '2. Verify your ID (and licence for professional services)\n'
                          '3. Send offers on requests and get paid securely',
                        ),
                      ],
                    ),
                  ),
                ),
                const SectionHeader('I can help with'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in kCategories)
                      FilterChip(
                        avatar: Icon(c.icon, size: 18, color: c.color),
                        label: Text(c.name),
                        selected: _selected.contains(c.id),
                        onSelected: (v) =>
                            setState(() => v ? _selected.add(c.id) : _selected.remove(c.id)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _bio,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'About you & your experience',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ID upload would open the camera / file picker here.'),
                    ),
                  ),
                  icon: const Icon(Icons.badge_outlined),
                  label: const Text('Upload ID for verification'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _agree,
                  onChanged: (v) => setState(() => _agree = v ?? false),
                  title: const Text(
                    'I agree to the helper code of conduct: respect privacy, never ask for '
                    'passwords/PINs, keep payments in the app, and refer emergencies to professionals.',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _selected.isEmpty || !_agree
                      ? null
                      : () {
                          context.read<AppState>().becomeHelper(
                            _selected.toList(),
                            _bio.text.trim(),
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Helper profile submitted for review')),
                          );
                        },
                  child: const Text('Submit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
