import 'package:flutter/services.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'kit.dart';

/// The fields beyond the plain one and the joined keys (`?s=forms`):
/// search, password, code, number, combobox, tags, several of a list, a
/// group of checkboxes, a field with add-ons, a text area, an upload; key
/// groups, toggles, the segmented control, the split key, the toolbar,
/// links and key caps.
class FormsSheet extends StatefulWidget {
  /// The sheet.
  const FormsSheet({super.key});

  @override
  State<FormsSheet> createState() => _FormsSheetState();
}

class _FormsSheetState extends State<FormsSheet> {
  double _hours = 7.5;
  String? _client;
  List<String>? _tags;
  Set<String>? _people;
  final _days = <String>{'mon', 'wed'};
  final _marks = <String>{'b'};
  String _view = 'week';
  final _files = ['brief.pdf', 'week-19.csv'];
  String _did = '';

  static const _clientsEn = ['Atlas', 'Field study', 'Northwind', 'Orbit'];
  static const _clientsAr = ['أطلس', 'دراسة ميدانية', 'نورثويند', 'أوربت'];

  List<String> _tagOptions(BuildContext context) =>
      say(context, 'en', 'ar') == 'ar'
      ? const ['تصميم', 'مراجعة', 'اجتماع', 'بحث']
      : const ['design', 'review', 'meeting', 'research'];

  List<String> _names(BuildContext context) => say(context, 'en', 'ar') == 'ar'
      ? const ['آنا', 'كوفي', 'مي', 'رافي', 'سارة']
      : const ['Ana', 'Kofi', 'Mei', 'Ravi', 'Sara'];

  List<String> _clients(BuildContext context) =>
      say(context, 'en', 'ar') == 'ar' ? _clientsAr : _clientsEn;

  Widget _fields(BuildContext context) => SheetColumn([
    HologramSearchField(
      hintText: say(context, 'Search entries', 'ابحث في الإدخالات'),
    ),
    HologramPasswordField(
      labelText: say(context, 'Password', 'كلمة المرور'),
      helperText: say(
        context,
        'At least 12 characters',
        'اثنا عشر حرفًا على الأقل',
      ),
    ),
    HologramOtpField(
      length: 6,
      labelText: say(context, 'Code from your app', 'الرمز من تطبيقك'),
    ),
    HologramNumberField(
      labelText: say(context, 'Hours', 'الساعات'),
      value: _hours,
      min: 0,
      max: 24,
      step: 0.5,
      fractionDigits: 1,
      onChanged: (v) => setState(() => _hours = v ?? 0),
    ),
    HologramCombobox<String>(
      labelText: say(context, 'Client', 'العميل'),
      hintText: say(context, 'Type a name', 'اكتب اسمًا'),
      options: _clients(context),
      value: _client,
      onSelected: (v) => setState(() => _client = v),
    ),
  ]);

  Widget _more(BuildContext context) => SheetColumn([
    HologramTagInput<String>(
      labelText: say(context, 'Tags', 'الوسوم'),
      hintText: say(context, 'Add a tag', 'أضف وسمًا'),
      values: _tags ??= _tagOptions(context).take(2).toList(),
      options: _tagOptions(context),
      onCreate: (words) => words.trim().isEmpty ? null : words.trim(),
      onChanged: (v) => setState(() => _tags = v),
    ),
    HologramMultiSelect<String>(
      labelText: say(context, 'People', 'الأشخاص'),
      hintText: say(context, 'Anyone', 'أي شخص'),
      options: _names(context),
      labelOf: (s) => s,
      values: _people ??= _names(context).take(2).toSet(),
      onChanged: (v) => setState(() => _people = v),
    ),
    HologramInputGroup(
      labelText: say(context, 'Rate', 'السعر'),
      leading: const Text('€'),
      trailing: Text(say(context, 'per hour', 'للساعة')),
      hintText: '0.00',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    ),
    HologramInputGroup(
      labelText: say(context, 'Share link', 'رابط المشاركة'),
      textDirection: TextDirection.ltr,
      leading: const Text('https://'),
      trailing: HologramFieldButton(
        icon: const Icon(LucideIcons.copy),
        semanticLabel: say(context, 'Copy', 'نسخ'),
        onPressed: () => setState(() => _did = 'copy'),
      ),
      hintText: 'stint.app/s/…',
    ),
    HologramTextField(
      labelText: say(context, 'Notes', 'ملاحظات'),
      hintText: say(context, 'What did you work on?', 'على ماذا عملت؟'),
      minLines: 3,
      maxLines: 6,
      maxLength: 280,
    ),
  ]);

  Widget _groups(BuildContext context) => SheetColumn([
    HologramCheckboxGroup(
      legendText: say(context, 'Remind me on', 'ذكّرني في'),
      helperText: say(context, 'At 17:00 local', 'الساعة ١٧:٠٠ محليًا'),
      children: [
        for (final (k, en, ar) in const [
          ('mon', 'Monday', 'الاثنين'),
          ('wed', 'Wednesday', 'الأربعاء'),
          ('fri', 'Friday', 'الجمعة'),
        ])
          HologramCheckbox(
            value: _days.contains(k),
            label: Text(say(context, en, ar)),
            onChanged: (on) =>
                setState(() => on == true ? _days.add(k) : _days.remove(k)),
          ),
      ],
    ),
    HologramCheckboxGroup(
      legendText: say(context, 'Before you export', 'قبل التصدير'),
      errorText: say(context, 'Confirm both to go on', 'أكّد الاثنين للمتابعة'),
      required: true,
      children: [
        HologramCheckbox(
          value: true,
          onChanged: (_) {},
          label: Text(say(context, 'Hours are final', 'الساعات نهائية')),
        ),
        HologramCheckbox(
          value: false,
          onChanged: (_) {},
          label: Text(say(context, 'Client has agreed', 'وافق العميل')),
        ),
      ],
    ),
    HologramFileUpload(
      labelText: say(context, 'Attachments', 'المرفقات'),
      buttonLabel: Text(say(context, 'Choose files', 'اختر ملفات')),
      message: Text(
        say(
          context,
          'PDF or CSV, up to 10 MB each',
          'PDF أو CSV، حتى ١٠ ميغابايت لكل ملف',
        ),
      ),
      files: _files,
      onPressed: () => setState(() => _files.add('receipt.png')),
      onRemoved: (i) => setState(() => _files.removeAt(i)),
    ),
  ]);

  Widget _keys(BuildContext context) => SheetColumn(width: 400, [
    HologramButtonGroup(
      semanticLabel: say(context, 'Clipboard', 'الحافظة'),
      items: [
        HologramButtonGroupItem(
          label: say(context, 'Cut', 'قص'),
          icon: const Icon(LucideIcons.scissors),
          onPressed: () => setState(() => _did = 'cut'),
        ),
        HologramButtonGroupItem(
          label: say(context, 'Copy', 'نسخ'),
          icon: const Icon(LucideIcons.copy),
          onPressed: () => setState(() => _did = 'copy'),
        ),
        HologramButtonGroupItem(
          label: say(context, 'Paste', 'لصق'),
          icon: const Icon(LucideIcons.clipboardPaste),
          onPressed: null,
        ),
      ],
    ),
    HologramToggleGroup<String>(
      semanticLabel: say(context, 'Text style', 'نمط النص'),
      iconsOnly: true,
      options: [
        HologramToggleOption(
          value: 'b',
          label: say(context, 'Bold', 'عريض'),
          icon: const Icon(LucideIcons.bold),
        ),
        HologramToggleOption(
          value: 'i',
          label: say(context, 'Italic', 'مائل'),
          icon: const Icon(LucideIcons.italic),
        ),
        HologramToggleOption(
          value: 'u',
          label: say(context, 'Underline', 'تسطير'),
          icon: const Icon(LucideIcons.underline),
        ),
      ],
      selected: _marks,
      onSelectionChanged: (v) => setState(() {
        _marks
          ..clear()
          ..addAll(v);
      }),
    ),
    HologramSegmentedButton<String>(
      semanticLabel: say(context, 'View', 'العرض'),
      expanded: true,
      options: [
        HologramToggleOption(value: 'day', label: say(context, 'Day', 'يوم')),
        HologramToggleOption(
          value: 'week',
          label: say(context, 'Week', 'أسبوع'),
        ),
        HologramToggleOption(
          value: 'month',
          label: say(context, 'Month', 'شهر'),
        ),
      ],
      value: _view,
      onChanged: (v) => setState(() => _view = v),
    ),
    Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        HologramSplitButton.primary(
          label: say(context, 'Save', 'احفظ'),
          onPressed: () => setState(() => _did = 'save'),
          actions: [
            HologramSplitAction(
              label: say(context, 'Save as draft', 'احفظ كمسودة'),
              onPressed: () => setState(() => _did = 'draft'),
            ),
            HologramSplitAction(
              label: say(context, 'Save and close', 'احفظ وأغلق'),
              onPressed: () => setState(() => _did = 'close'),
            ),
          ],
        ),
        HologramSplitButton(
          label: say(context, 'Export', 'صدّر'),
          icon: const Icon(LucideIcons.download),
          onPressed: () => setState(() => _did = 'export'),
          actions: [
            HologramSplitAction(
              label: 'CSV',
              onPressed: () => setState(() => _did = 'csv'),
            ),
            HologramSplitAction(
              label: 'PDF',
              onPressed: () => setState(() => _did = 'pdf'),
            ),
          ],
        ),
      ],
    ),
    HologramToolbar(
      semanticLabel: say(context, 'Entry', 'الإدخال'),
      children: [
        HologramIconButton(
          icon: const Icon(LucideIcons.play),
          semanticLabel: say(context, 'Start', 'ابدأ'),
          onPressed: () => setState(() => _did = 'start'),
        ),
        HologramIconButton(
          icon: const Icon(LucideIcons.pencil),
          semanticLabel: say(context, 'Edit', 'حرّر'),
          onPressed: () => setState(() => _did = 'edit'),
        ),
        const HologramToolbarDivider(),
        HologramIconButton(
          icon: const Icon(LucideIcons.copy),
          semanticLabel: say(context, 'Duplicate', 'كرّر'),
          onPressed: () => setState(() => _did = 'duplicate'),
        ),
        HologramIconButton(
          icon: const Icon(LucideIcons.trash2),
          semanticLabel: say(context, 'Delete', 'احذف'),
          onPressed: null,
        ),
      ],
    ),
    Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: say(
              context,
              'Hours round to the quarter. ',
              'تُقرَّب الساعات إلى الربع. ',
            ),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: HologramLink(
              Text(say(context, 'How rounding works', 'كيف يعمل التقريب')),
              onPressed: () => setState(() => _did = 'link'),
            ),
          ),
        ],
      ),
      style: HologramTheme.of(context).textTheme.body,
    ),
    Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(say(context, 'Find', 'بحث')),
        HologramKbd.shortcut(
          context,
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true),
        ),
        const SizedBox(width: 12),
        Text(say(context, 'Close', 'إغلاق')),
        HologramKbd('Esc', semanticLabel: say(context, 'Escape', 'هروب')),
      ],
    ),
    if (_did.isNotEmpty)
      Text(
        say(context, 'Last: $_did', 'الأخير: $_did'),
        style: HologramTheme.of(context).textTheme.caption,
      ),
  ]);

  @override
  Widget build(BuildContext context) => SheetPage(
    children: [
      SheetSection(say(context, 'Fields', 'الحقول'), [
        _fields(context),
        _more(context),
      ]),
      SheetSection(say(context, 'Groups and files', 'المجموعات والملفات'), [
        _groups(context),
      ]),
      SheetSection(say(context, 'Keys together', 'مفاتيح معًا'), [
        _keys(context),
      ]),
    ],
  );
}
