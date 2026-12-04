import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'request_detail_screen.dart';

/// Post a request for help.
class AskScreen extends StatefulWidget {
  final String? initialCategoryId;
  final String? initialSubcategory;
  final String? initialTitle;

  /// When set, the request goes directly to this helper.
  final String? directHelperId;

  const AskScreen({
    super.key,
    this.initialCategoryId,
    this.initialSubcategory,
    this.initialTitle,
    this.directHelperId,
  });

  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  final _description = TextEditingController();
  final _budget = TextEditingController();
  final _location = TextEditingController();
  late String _categoryId;
  String? _subcategory;
  HelpMode _mode = HelpMode.chat;
  Urgency _urgency = Urgency.thisWeek;
  bool _anonymous = false;
  bool _authorizationAck = false;
  DateTime? _date;
  final List<String> _attachments = [];
  bool _submitting = false;

  HelpCategory get _category => categoryById(_categoryId);

  @override
  void initState() {
    super.initState();
    final direct = helperById(widget.directHelperId);
    _categoryId = widget.initialCategoryId ?? direct?.categoryIds.first ?? 'other';
    _subcategory = widget.initialSubcategory;
    _title = TextEditingController(text: widget.initialTitle ?? '');
    _mode = _category.inPerson ? HelpMode.inPerson : HelpMode.chat;
    _location.text = context.read<AppState>().user?.city ?? '';
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _budget.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
      initialDate: _date ?? now,
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _addAttachment() async {
    // Placeholder for file_picker / image_picker integration.
    final options = ['Photo of document', 'ID copy', 'Screenshot', 'PDF file'];
    final pick = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Attach', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            for (final o in options)
              ListTile(
                leading: const Icon(Icons.attach_file),
                title: Text(o),
                onTap: () => Navigator.pop(context, o),
              ),
          ],
        ),
      ),
    );
    if (pick != null) {
      setState(() => _attachments.add('$pick ${_attachments.length + 1}'));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == 'government' && _mode == HelpMode.inPerson && !_authorizationAck) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm the authorization note for in-person office errands.'),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    final state = context.read<AppState>();
    final request = HelpRequest(
      id: 'r_${DateTime.now().microsecondsSinceEpoch}',
      categoryId: _categoryId,
      subcategory: _subcategory,
      title: _title.text.trim(),
      description: _description.text.trim(),
      mode: _mode,
      urgency: _urgency,
      budget: double.tryParse(_budget.text.trim()),
      anonymous: _anonymous,
      location: _mode == HelpMode.inPerson ? _location.text.trim() : null,
      preferredDate: _date,
      attachments: List.of(_attachments),
      createdAt: DateTime.now(),
    );
    final navigator = Navigator.of(context);
    // Navigate immediately; offers arrive in the background.
    state.postRequest(request, directHelperId: widget.directHelperId);
    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => RequestDetailScreen(requestId: request.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _category;
    final direct = helperById(widget.directHelperId);
    return Scaffold(
      appBar: AppBar(title: Text(direct == null ? 'Ask for help' : 'Ask ${direct.name}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
          children: [
            MaxWidth(
              maxWidth: 720,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _label('1. What area is it?'),
                    DropdownButtonFormField<String>(
                      initialValue: _categoryId,
                      isExpanded: true,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.category_outlined)),
                      items: [
                        for (final cat in kCategories)
                          DropdownMenuItem(
                            value: cat.id,
                            child: Row(
                              children: [
                                Icon(cat.icon, color: cat.color, size: 20),
                                const SizedBox(width: 10),
                                Flexible(child: Text(cat.name, overflow: TextOverflow.ellipsis)),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _categoryId = v!;
                        _subcategory = null;
                        _mode = _category.inPerson ? HelpMode.inPerson : HelpMode.chat;
                      }),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final s in c.subcategories)
                          ChoiceChip(
                            label: Text(s),
                            selected: _subcategory == s,
                            onSelected: (sel) => setState(() => _subcategory = sel ? s : null),
                          ),
                      ],
                    ),
                    if (c.sensitive)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          'If you are in immediate danger or thinking about harming yourself, '
                          'please contact local emergency services or a crisis line now.',
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                    _label('2. Describe what you need'),
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'Short title',
                        hintText: 'e.g. Renew my driving licence',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().length < 4) ? 'Add a short title' : null,
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _description,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 4,
                      maxLines: 8,
                      decoration: InputDecoration(
                        labelText: 'Details',
                        alignLabelWithHint: true,
                        hintText: _hintFor(c.id),
                      ),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'A few more details help associates give accurate offers'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in _attachments)
                          InputChip(
                            avatar: const Icon(Icons.insert_drive_file_outlined, size: 18),
                            label: Text(a),
                            onDeleted: () => setState(() => _attachments.remove(a)),
                          ),
                        ActionChip(
                          avatar: const Icon(Icons.attach_file, size: 18),
                          label: const Text('Attach file'),
                          onPressed: _addAttachment,
                        ),
                      ],
                    ),
                    _label('3. How would you like help?'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in HelpMode.values)
                          ChoiceChip(
                            avatar: Icon(m.icon, size: 18),
                            label: Text(m.label),
                            selected: _mode == m,
                            onSelected: (_) => setState(() => _mode = m),
                          ),
                      ],
                    ),
                    if (_mode == HelpMode.inPerson) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _location,
                        decoration: const InputDecoration(
                          labelText: 'Location / office address',
                          prefixIcon: Icon(Icons.place_outlined),
                        ),
                        validator: (v) =>
                            _mode == HelpMode.inPerson && (v == null || v.trim().isEmpty)
                            ? 'Where should the associate go?'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        _date == null
                            ? 'Preferred date (optional)'
                            : 'Preferred date: ${formatDate(_date!)}',
                      ),
                    ),
                    _label('4. Urgency & budget'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final u in Urgency.values)
                          ChoiceChip(
                            label: Text(u.label),
                            selected: _urgency == u,
                            selectedColor: u.color.withValues(alpha: 0.2),
                            onSelected: (_) => setState(() => _urgency = u),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _budget,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Budget in USD (optional)',
                        prefixIcon: Icon(Icons.attach_money),
                        helperText: 'Leave empty to receive offers',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        final n = double.tryParse(v.trim());
                        return n == null || n <= 0 ? 'Enter a valid amount' : null;
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _anonymous,
                      onChanged: (v) => setState(() => _anonymous = v),
                      title: const Text('Ask anonymously'),
                      subtitle: const Text('Your name is hidden until you accept an associate'),
                    ),
                    if (_categoryId == 'government' && _mode == HelpMode.inPerson)
                      Card(
                        color: Colors.blue.withValues(alpha: 0.06),
                        child: CheckboxListTile(
                          value: _authorizationAck,
                          onChanged: (v) => setState(() => _authorizationAck = v ?? false),
                          title: const Text('Authorization'),
                          subtitle: const Text(
                            'Some offices require a signed authorization letter or power of '
                            'attorney for someone to act for you. Your associate will tell you '
                            'what is needed. You never hand over passwords or bank PINs.',
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _submitting ? null : _submit,
                      icon: const Icon(Icons.send),
                      label: Text(direct == null ? 'Post request' : 'Send to ${direct.name}'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Posting is free. You only pay when you accept an offer, and payment is '
                      'held in escrow until you confirm the job is done.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
  );

  String _hintFor(String id) => switch (id) {
    'tech' => 'Device, what happened, any error messages…',
    'government' => 'Which office, which document, what you already have…',
    'office' => 'What document, deadline, format you need…',
    'wellbeing' => 'Share as much or as little as you are comfortable with.',
    'legal' => 'What happened, where you are, any deadlines…',
    _ => 'Tell associates what you need and any important details.',
  };
}
