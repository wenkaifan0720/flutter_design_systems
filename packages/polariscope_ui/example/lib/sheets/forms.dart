import 'package:polariscope_ui/polariscope_ui.dart';

/// The form parts past the core: groups, split key, link, search and
/// password, at rest and in their states.
class FormsSheet extends StatefulWidget {
  const FormsSheet({super.key});

  @override
  State<FormsSheet> createState() => _FormsSheetState();
}

class _FormsSheetState extends State<FormsSheet> {
  Set<String> _styles = {'b'};
  Set<String> _align = {'start'};
  Set<String> _remind = {'Mail'};
  Set<String> _days = {'Mon', 'Tue'};
  String _round = '15 min';
  String? _client;
  double? _hours = 7.5;
  List<String> _tags = ['design', 'review'];
  List<String> _files = ['brief.pdf', 'studio-map.png'];
  double _stars = 3.5;
  PolariscopeRangeValues _range = const PolariscopeRangeValues(0.25, 0.7);
  final TextEditingController _query = TextEditingController(text: 'invoice');
  final TextEditingController _secret = TextEditingController(text: 'hunter22');

  @override
  void dispose() {
    _query.dispose();
    _secret.dispose();
    super.dispose();
  }

  Widget _group(BuildContext context, String title, List<Widget> children) {
    final t = PolariscopeTheme.of(context);
    // Each section is a traversal group: Tab walks a section's parts top
    // to bottom before the next section, not across the sheet's columns.
    return FocusTraversalGroup(
      child: SizedBox(
        width: 340,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: t.textTheme.caption.copyWith(
                letterSpacing: 1.2,
                color: t.colors.inkSoft,
              ),
            ),
            const SizedBox(height: 12),
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const SizedBox(height: 14),
              c,
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Wrap(
        spacing: 40,
        runSpacing: 36,
        children: [
          _group(context, 'Button group', [
            PolariscopeButtonGroup(
              semanticLabel: 'Clipboard',
              items: [
                PolariscopeButtonGroupItem(label: 'Copy', onPressed: () {}),
                PolariscopeButtonGroupItem(label: 'Paste', onPressed: () {}),
                const PolariscopeButtonGroupItem(
                  label: 'Clear',
                  onPressed: null,
                ),
              ],
            ),
            PolariscopeButtonGroup(
              iconsOnly: true,
              semanticLabel: 'Move',
              items: [
                PolariscopeButtonGroupItem(
                  label: 'Back',
                  icon: const PolariscopeIcon(PolariscopeIcons.back),
                  onPressed: () {},
                ),
                PolariscopeButtonGroupItem(
                  label: 'Up',
                  icon: const PolariscopeIcon(PolariscopeIcons.arrowUp),
                  onPressed: () {},
                ),
                PolariscopeButtonGroupItem(
                  label: 'Down',
                  icon: const PolariscopeIcon(PolariscopeIcons.arrowDown),
                  onPressed: () {},
                ),
                PolariscopeButtonGroupItem(
                  label: 'Forward',
                  icon: const PolariscopeIcon(PolariscopeIcons.forward),
                  onPressed: () {},
                ),
              ],
            ),
            const PolariscopeButtonGroup(
              semanticLabel: 'Disabled',
              items: [
                PolariscopeButtonGroupItem(label: 'Undo', onPressed: null),
                PolariscopeButtonGroupItem(label: 'Redo', onPressed: null),
              ],
            ),
          ]),
          _group(context, 'Toggle group', [
            PolariscopeToggleGroup<String>(
              semanticLabel: 'Text style',
              iconsOnly: false,
              options: const [
                PolariscopeToggleOption(value: 'b', label: 'Bold'),
                PolariscopeToggleOption(value: 'i', label: 'Italic'),
                PolariscopeToggleOption(value: 'u', label: 'Under'),
              ],
              selected: _styles,
              onSelectionChanged: (s) => setState(() => _styles = s),
            ),
            PolariscopeToggleGroup<String>(
              semanticLabel: 'Days',
              options: const [
                PolariscopeToggleOption(value: 'Mon', label: 'Mon'),
                PolariscopeToggleOption(value: 'Tue', label: 'Tue'),
                PolariscopeToggleOption(value: 'Wed', label: 'Wed'),
                PolariscopeToggleOption(value: 'Thu', label: 'Thu'),
                PolariscopeToggleOption(
                  value: 'Fri',
                  label: 'Fri',
                  enabled: false,
                ),
              ],
              selected: _days,
              onSelectionChanged: (s) => setState(() => _days = s),
            ),
            PolariscopeToggleGroup<String>(
              semanticLabel: 'Align',
              iconsOnly: true,
              multiSelectionEnabled: false,
              emptySelectionAllowed: false,
              options: const [
                PolariscopeToggleOption(
                  value: 'start',
                  label: 'Start',
                  icon: PolariscopeIcon(PolariscopeIcons.chevronStart),
                ),
                PolariscopeToggleOption(
                  value: 'list',
                  label: 'List',
                  icon: PolariscopeIcon(PolariscopeIcons.list),
                ),
                PolariscopeToggleOption(
                  value: 'end',
                  label: 'End',
                  icon: PolariscopeIcon(PolariscopeIcons.chevronEnd),
                ),
              ],
              selected: _align,
              onSelectionChanged: (s) => setState(() => _align = s),
            ),
          ]),
          _group(context, 'Split button and link', [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                PolariscopeSplitButton.primary(
                  label: 'Save',
                  onPressed: () {},
                  actions: [
                    PolariscopeSplitAction(
                      label: 'Save as copy',
                      onPressed: () {},
                    ),
                    PolariscopeSplitAction(
                      label: 'Save and close',
                      onPressed: () {},
                    ),
                  ],
                ),
                PolariscopeSplitButton(
                  label: 'Export',
                  icon: const PolariscopeIcon(PolariscopeIcons.upload),
                  onPressed: () {},
                  actions: [
                    PolariscopeSplitAction(label: 'As CSV', onPressed: () {}),
                    PolariscopeSplitAction(label: 'As PDF', onPressed: () {}),
                  ],
                ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text('Read the', style: t.textTheme.body),
                PolariscopeLink(
                  onPressed: () {},
                  child: const Text('billing terms'),
                ),
                Text('or', style: t.textTheme.body),
                const PolariscopeLink(
                  onPressed: null,
                  child: Text('archived terms'),
                ),
              ],
            ),
          ]),
          _group(context, 'Search and password', [
            const PolariscopeSearchField(hintText: 'Search tasks'),
            PolariscopeSearchField(controller: _query, label: 'Find'),
            PolariscopePasswordField(
              label: 'Password',
              controller: _secret,
              helperText: 'At least 8 characters.',
            ),
            const PolariscopePasswordField(
              label: 'Confirm',
              hintText: 'Type it again',
              errorText: 'The passwords differ.',
            ),
          ]),
          _group(context, 'Radio group and combobox', [
            PolariscopeRadioGroup<String>(
              legendText: 'Round time to',
              options: const ['5 min', '15 min', '30 min'],
              labelOf: (v) => v,
              isEnabled: (v) => v != '30 min',
              groupValue: _round,
              onChanged: (v) => setState(() => _round = v),
            ),
            PolariscopeRadioGroup<String>(
              legendText: 'Week starts',
              direction: Axis.horizontal,
              options: const ['Mon', 'Sun'],
              labelOf: (v) => v,
              groupValue: null,
              errorText: 'Choose a day.',
              onChanged: (_) {},
            ),
            PolariscopeCombobox<String>(
              label: 'Client',
              hintText: 'Type to filter',
              options: const [
                'Open studio',
                'Northwind',
                'Harbour & Co',
                'Lumen labs',
              ],
              value: _client,
              displayStringForOption: (c) => c,
              onSelected: (c) => setState(() => _client = c),
            ),
          ]),
          _group(context, 'Number and code', [
            PolariscopeNumberField(
              label: 'Hours',
              value: _hours,
              min: 0,
              max: 24,
              step: 0.5,
              fractionDigits: 1,
              helperText: 'In half hours.',
              onChanged: (v) => setState(() => _hours = v),
            ),
            const PolariscopeNumberField(
              label: 'Rate',
              value: 95,
              onChanged: null,
            ),
            const PolariscopeOtpField(label: 'Sign-in code'),
            const PolariscopeOtpField(
              label: 'Short code',
              length: 4,
              errorText: 'That code has run out.',
            ),
          ]),
          _group(context, 'Tags and files', [
            PolariscopeTagInput<String>(
              label: 'Tags',
              hintText: 'Add a tag',
              values: _tags,
              options: const ['billing', 'design', 'research', 'review'],
              onCreate: (t) => t.trim().isEmpty ? null : t.trim(),
              onChanged: (v) => setState(() => _tags = v),
            ),
            PolariscopeFileUpload(
              label: 'Attachments',
              message: 'PDF or PNG, up to 10 MB',
              buttonLabel: 'Add files',
              files: _files,
              onPressed: () => setState(
                () => _files = [..._files, 'receipt-${_files.length}.pdf'],
              ),
              onRemoved: (i) =>
                  setState(() => _files = [..._files]..removeAt(i)),
            ),
          ]),
          _group(context, 'Rating and range', [
            PolariscopeRating(
              value: _stars,
              allowHalf: true,
              semanticLabel: 'Rating',
              onChanged: (v) => setState(() => _stars = v),
            ),
            const PolariscopeRating(value: 4, readOnly: true, onChanged: null),
            const PolariscopeRating(value: 2, onChanged: null, size: 22),
            PolariscopeRangeSlider(
              values: _range,
              startLabel: 'From',
              endLabel: 'To',
              onChanged: (v) => setState(() => _range = v),
            ),
            PolariscopeRangeSlider(
              values: const PolariscopeRangeValues(0.1, 0.4),
              onChanged: null,
            ),
          ]),
          _group(context, 'On a plate', [
            PolariscopeCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PolariscopeNumberField(
                    label: 'Break, minutes',
                    value: 15,
                    min: 0,
                    step: 5,
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: 14),
                  PolariscopeTagInput<String>(
                    label: 'People',
                    values: const ['Ada', 'Grace'],
                    errorText: 'Grace is away that week.',
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ]),
          _group(context, 'Checkbox group', [
            PolariscopeCheckboxGroup<String>(
              legendText: 'Remind me by',
              options: const ['Mail', 'Text', 'Push'],
              labelOf: (v) => v,
              value: _remind,
              selectAllLabel: 'All channels',
              helperText: 'We never send more than one a day.',
              onChanged: (v) => setState(() => _remind = v),
            ),
            PolariscopeCheckboxGroup<String>(
              legendText: 'Agree to',
              options: const ['Terms', 'Privacy'],
              labelOf: (v) => v,
              value: const {},
              required: true,
              errorText: 'Both are needed to go on.',
              onChanged: (_) {},
            ),
          ]),
        ],
      ),
    );
  }
}
