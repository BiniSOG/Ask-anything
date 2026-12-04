import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const _faq = [
    (
      'How does Ask Anything work?',
      'Post what you need, receive offers from verified associates, accept one, chat, and '
          'release payment when the job is done. For quick questions, use the free Community.',
    ),
    (
      'Can someone really go to a government office for me?',
      'Yes. Errand associates can queue, submit, collect and follow up on documents. Some offices '
          'require you to appear in person or sign an authorization letter – your associate will '
          'tell you exactly what is needed before starting.',
    ),
    (
      'Is emotional support the same as therapy?',
      'Listeners offer a caring ear; licensed counsellors (marked "Licensed") provide '
          'professional support. Neither replaces emergency care – see the Safety centre.',
    ),
    (
      'How do payments work?',
      'When you accept an offer, the amount is held in escrow. It is released to the associate '
          'only when you mark the job complete. Cancelled jobs are refunded to your wallet.',
    ),
    (
      'Can I ask anonymously?',
      'Yes. Toggle "Ask anonymously" when posting – your name is hidden until you accept an offer.',
    ),
    (
      'How are associates vetted?',
      'All associates verify their ID. In-person associates are background checked, and '
          'professionals (lawyers, counsellors, nurses, accountants) verify their licences.',
    ),
    (
      'What if something goes wrong?',
      'Use "Report a problem" on the request. Our support team mediates disputes and can '
          'refund payments held in escrow.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Help centre')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MaxWidth(
          maxWidth: 720,
          child: Card(
            child: Column(
              children: [
                for (final f in _faq)
                  ExpansionTile(
                    title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(f.$2)],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        MaxWidth(
          maxWidth: 720,
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text('Contact support'),
              subtitle: const Text('We usually reply within a few hours'),
              onTap: () =>
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('Support chat would open here.'))),
            ),
          ),
        ),
      ],
    ),
  );
}

class _TextPage extends StatelessWidget {
  final String title;
  final List<(String, String)> sections;
  const _TextPage(this.title, this.sections);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final s in sections)
          MaxWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.$1,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(s.$2),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _TextPage('Terms & guidelines', [
    ('Adults only', 'You must be 18 or older to use Ask Anything.'),
    (
      'Be respectful',
      'No harassment, hate, or discrimination. Treat associates and requesters with respect.',
    ),
    (
      'Lawful requests only',
      'Requests must be legal. Associates will not bribe officials, forge documents, '
          'impersonate you where the law forbids it, or bypass official procedures.',
    ),
    (
      'Professional advice',
      'Legal, medical, financial and psychological guidance is informational unless given '
          'by a licensed professional within their jurisdiction. It is not an emergency service.',
    ),
    ('Payments', 'Keep all payments in the app so they are protected by escrow.'),
    (
      'Placeholder',
      'This is sample text. Have your legal counsel draft the final Terms of Service.',
    ),
  ]);
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const _TextPage('Privacy & data', [
    (
      'What we store',
      'Your profile, requests, messages and payment history, used only to provide the service.',
    ),
    ('Anonymous requests', 'Your identity is hidden from associates until you accept an offer.'),
    (
      'Sensitive conversations',
      'Emotional support and health conversations are private between you and your associate.',
    ),
    (
      'Your control',
      'You can edit your profile or sign out at any time. Signing out clears data stored on this device.',
    ),
    (
      'Placeholder',
      'This is sample text. Publish a full privacy policy compliant with your local laws '
          '(e.g. GDPR) before launch.',
    ),
  ]);
}
