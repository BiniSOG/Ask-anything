import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

/// Safety centre: emergency resources and safe-use guidance.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Safety centre')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxWidth(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Colors.red.withValues(alpha: 0.08),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.emergency, color: Colors.red),
                            SizedBox(width: 8),
                            Text(
                              'In immediate danger?',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Ask Anything is not an emergency service. If you or someone else is '
                          'in danger, or you are thinking about ending your life, contact your '
                          'local emergency number or a crisis line right now. You deserve support.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SectionHeader('Emergency & crisis contacts'),
                const Card(
                  child: Column(
                    children: [
                      _Contact(
                        'Emergency services',
                        '112 / 911 / 999 (depends on country)',
                        Icons.local_police_outlined,
                      ),
                      _Contact(
                        'Crisis & suicide lines',
                        'Find your local line at findahelpline.com',
                        Icons.support_agent,
                      ),
                      _Contact('Ethiopia – Police', '991', Icons.local_police_outlined),
                      _Contact('Ethiopia – Ambulance', '907', Icons.emergency_outlined),
                      _Contact(
                        'US – Suicide & Crisis Lifeline',
                        'Call or text 988',
                        Icons.phone_in_talk_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Numbers vary by country. Please confirm the right number where you live.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SectionHeader('Stay safe on Ask Anything'),
                const Card(
                  child: Column(
                    children: [
                      _Tip(
                        Icons.password,
                        'Never share passwords, PINs or OTP codes',
                        'No genuine associate needs them. Change them if you shared by mistake.',
                      ),
                      _Tip(
                        Icons.payments_outlined,
                        'Pay only inside the app',
                        'In-app payments are held in escrow and refundable. Off-app payments are not protected.',
                      ),
                      _Tip(
                        Icons.verified_outlined,
                        'Look for verification badges',
                        'ID verified, background checked and licensed badges are checked by our team.',
                      ),
                      _Tip(
                        Icons.description_outlined,
                        'Government errands',
                        'Give only the documents needed. Use a limited, dated authorization letter; '
                            'ask for photos of receipts and stamped papers.',
                      ),
                      _Tip(
                        Icons.home_outlined,
                        'In-person visits',
                        'Meet in public where possible, tell someone you trust, and use in-app chat.',
                      ),
                      _Tip(
                        Icons.flag_outlined,
                        'Report anything suspicious',
                        'Use "Report" on any profile or request. Our team reviews within 24 hours.',
                      ),
                    ],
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

class _Contact extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _Contact(this.title, this.value, this.icon);

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: Colors.red),
    title: Text(title),
    subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
  );
}

class _Tip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _Tip(this.icon, this.title, this.body);

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(body),
  );
}
