import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'kit.dart';

/// The core parts in their states, with the view's controls on top: by day
/// or by night, and the effects preset.
class CoreSheet extends StatefulWidget {
  /// The sheet, showing [night] and [effects] and changing them through
  /// [onNight] and [onEffects].
  const CoreSheet({
    super.key,
    required this.night,
    required this.effects,
    required this.onNight,
    required this.onEffects,
  });

  /// Whether the gallery is by night.
  final bool night;

  /// The effects preset.
  final HologramEffects effects;

  /// Called to switch between night and day.
  final ValueChanged<bool> onNight;

  /// Called with a preset chosen.
  final ValueChanged<HologramEffects> onEffects;

  @override
  State<CoreSheet> createState() => _CoreSheetState();
}

class _CoreSheetState extends State<CoreSheet> {
  bool? _all = false;
  bool _a = true;
  bool _b = false;
  String _span = 'day';
  bool _reminders = true;
  bool _sounds = false;
  double _focus = 0.4;
  String? _project = 'studio';
  int _tab = 0;
  bool _studio = true;
  bool _web = false;
  int _row = 1;

  @override
  Widget build(BuildContext context) {
    final t = HologramTheme.of(context).textTheme;
    String w(String en, String ar) => say(context, en, ar);
    return SheetPage(
      children: [
        Text(w('Hologram', 'هولوغرام'), style: t.headline),
        const SizedBox(height: 20),
        SheetSection(w('View', 'العرض'), [
          HologramButton(
            onPressed: () => widget.onNight(!widget.night),
            icon: Icon(widget.night ? LucideIcons.sun : LucideIcons.moon),
            child: Text(widget.night ? w('Day', 'نهار') : w('Night', 'ليل')),
          ),
          for (final (name, preset) in [
            (
              w('Full projection', 'إسقاط كامل'),
              HologramEffects.fullProjection,
            ),
            (w('Calm', 'هادئ'), HologramEffects.calm),
            (w('Plain', 'بسيط'), HologramEffects.plain),
          ])
            HologramChip(
              label: Text(name),
              selected: widget.effects == preset,
              onSelected: (_) => widget.onEffects(preset),
            ),
        ], cross: WrapCrossAlignment.center),
        SheetSection(w('Buttons', 'الأزرار'), [
          HologramButton.primary(
            onPressed: () => showHologramToast(
              context,
              Text(w('2 orders assigned to Mia', 'أُسند طلبان إلى ميا')),
              tone: HologramTone.success,
            ),
            child: Text(w('Assign', 'إسناد')),
          ),
          HologramButton(
            onPressed: () {},
            child: Text(w('Save draft', 'حفظ المسودة')),
          ),
          HologramButton.text(
            onPressed: () {},
            child: Text(w('Cancel', 'إلغاء')),
          ),
          HologramButton(
            onPressed: () {},
            isDestructiveAction: true,
            icon: const Icon(LucideIcons.trash2),
            child: Text(w('Delete', 'حذف')),
          ),
          HologramButton.primary(
            onPressed: null,
            child: Text(w('Send', 'إرسال')),
          ),
          HologramButton(onPressed: null, child: Text(w('Disabled', 'معطّل'))),
          HologramIconButton(
            icon: const Icon(LucideIcons.search),
            semanticLabel: w('Search', 'بحث'),
            onPressed: () {},
          ),
          HologramIconButton(
            icon: const Icon(LucideIcons.star),
            semanticLabel: w('Starred', 'مميّزة بنجمة'),
            selected: true,
            onPressed: () {},
          ),
        ], cross: WrapCrossAlignment.center),
        SheetSection(w('Text fields', 'حقول النص'), [
          SheetColumn([
            HologramTextField(
              labelText: w('Task', 'المهمة'),
              hintText: w('What are you working on?', 'على ماذا تعمل؟'),
            ),
            HologramTextField(
              labelText: w('Search', 'بحث'),
              hintText: w('Projects, people', 'مشاريع، أشخاص'),
              leading: const Icon(LucideIcons.search),
            ),
          ]),
          SheetColumn([
            HologramTextField(
              labelText: w('Hours', 'الساعات'),
              hintText: w('0', '٠'),
              errorText: w('Enter a number of hours.', 'أدخل عدد الساعات.'),
            ),
            HologramTextField(
              labelText: w('Client', 'العميل'),
              hintText: w('Not editable', 'غير قابل للتعديل'),
              enabled: false,
            ),
          ]),
        ]),
        // Each column's rows stand at their own height, as a radio group's
        // do, so the three columns' rows line up.
        SheetSection(w('Choices', 'الخيارات'), [
          SheetColumn([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HologramCheckbox(
                  value: _all,
                  tristate: true,
                  label: Text(w('All tasks', 'كل المهام')),
                  onChanged: (v) => setState(() => _all = v),
                ),
                HologramCheckbox(
                  value: _a,
                  label: Text(w('Billable', 'قابلة للفوترة')),
                  onChanged: (v) => setState(() => _a = v!),
                ),
                HologramCheckbox(
                  value: _b,
                  label: Text(w('Overtime', 'عمل إضافي')),
                  onChanged: (v) => setState(() => _b = v!),
                ),
                HologramCheckbox(
                  value: true,
                  label: Text(w('Locked', 'مقفلة')),
                  onChanged: null,
                ),
              ],
            ),
          ], width: 220),
          SheetColumn([
            HologramRadioGroup<String>(
              semanticLabel: w('Group by', 'التجميع حسب'),
              options: [
                HologramRadioOption(
                  value: 'day',
                  label: w('By day', 'حسب اليوم'),
                ),
                HologramRadioOption(
                  value: 'week',
                  label: w('By week', 'حسب الأسبوع'),
                ),
                HologramRadioOption(
                  value: 'month',
                  label: w('By month', 'حسب الشهر'),
                  enabled: false,
                ),
              ],
              groupValue: _span,
              onChanged: (v) => setState(() => _span = v),
            ),
          ], width: 220),
          SheetColumn([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HologramSwitch(
                  value: _reminders,
                  label: Text(w('Reminders', 'التذكيرات')),
                  onChanged: (v) => setState(() => _reminders = v),
                ),
                HologramSwitch(
                  value: _sounds,
                  label: Text(w('Sounds', 'الأصوات')),
                  onChanged: (v) => setState(() => _sounds = v),
                ),
                HologramSwitch(
                  value: true,
                  label: Text(w('Managed', 'مُدار')),
                  onChanged: null,
                ),
              ],
            ),
          ], width: 220),
        ]),
        SheetSection(w('Slider and progress', 'المنزلق والتقدّم'), [
          SheetColumn([
            HologramSlider(
              value: _focus,
              semanticLabel: w('Focus', 'التركيز'),
              onChanged: (v) => setState(() => _focus = v),
            ),
            const HologramSlider(value: 0.6, onChanged: null),
            HologramProgress(
              value: 0.78,
              semanticLabel: w('Week goal', 'هدف الأسبوع'),
            ),
            HologramProgress(semanticLabel: w('Syncing', 'جارٍ المزامنة')),
          ]),
        ]),
        SheetSection(w('Select and menu', 'الاختيار والقائمة'), [
          SheetColumn([
            HologramSelect<String>(
              labelText: w('Project', 'المشروع'),
              items: [
                HologramSelectItem(
                  value: 'studio',
                  label: w('Studio', 'الاستوديو'),
                ),
                HologramSelectItem(value: 'web', label: w('Website', 'الموقع')),
                HologramSelectItem(
                  value: 'app',
                  label: w('Mobile app', 'تطبيق الجوال'),
                ),
                HologramSelectItem(
                  value: 'old',
                  label: w('Archived', 'مؤرشف'),
                  enabled: false,
                ),
              ],
              value: _project,
              onChanged: (v) => setState(() => _project = v),
            ),
          ], width: 260),
          HologramMenu(
            semanticLabel: w('Entry actions', 'إجراءات السجل'),
            entries: [
              RawMenuEntry(
                label: w('Edit', 'تعديل'),
                leading: const Icon(LucideIcons.pencil),
                shortcut: '⌘E',
                onPressed: () {},
              ),
              RawMenuEntry(
                label: w('Duplicate', 'تكرار'),
                leading: const Icon(LucideIcons.copy),
                onPressed: () {},
              ),
              const RawMenuEntry.divider(),
              RawMenuEntry(
                label: w('Delete', 'حذف'),
                leading: const Icon(LucideIcons.trash2),
                isDestructiveAction: true,
                onPressed: () {},
              ),
            ],
            builder: (context, anchor) => HologramButton(
              onPressed: anchor.toggle,
              icon: const Icon(LucideIcons.ellipsis),
              child: Text(w('Actions', 'إجراءات')),
            ),
          ),
        ]),
        SheetSection(w('Tabs and chips', 'علامات التبويب والشرائح'), [
          SizedBox(
            width: 360,
            child: HologramTabs(
              tabs: [
                Text(w('Today', 'اليوم')),
                Text(w('Week', 'الأسبوع')),
                Text(w('Month', 'الشهر')),
              ],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
          HologramChip(
            label: Text(w('Studio', 'الاستوديو')),
            selected: _studio,
            onSelected: (v) => setState(() => _studio = v),
          ),
          HologramChip(
            label: Text(w('Website', 'الموقع')),
            selected: _web,
            onSelected: (v) => setState(() => _web = v),
          ),
          HologramChip(label: Text(w('Billable', 'قابلة للفوترة'))),
          HologramChip(
            label: Text(w('Over budget', 'تجاوزت الميزانية')),
            tone: HologramTone.danger,
          ),
          HologramChip(
            label: Text(w('On track', 'على المسار')),
            tone: HologramTone.success,
          ),
        ]),
        SheetSection(w('Cards and rows', 'البطاقات والصفوف'), [
          SizedBox(
            width: 300,
            child: HologramCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w('This week', 'هذا الأسبوع'), style: t.secondary),
                  const SizedBox(height: 4),
                  Text(w(ltr('31 h 20 m'), '٣١ س ٢٠ د'), style: t.figure),
                  const SizedBox(height: 12),
                  const HologramProgress(value: 0.78),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 360,
            child: Column(
              children: [
                for (final (i, (name, sub, time)) in [
                  (
                    w('Design review', 'مراجعة التصميم'),
                    w('Studio', 'الاستوديو'),
                    w(ltr('1 h 30 m'), '١ س ٣٠ د'),
                  ),
                  (
                    w('Client call', 'مكالمة العميل'),
                    w('Website', 'الموقع'),
                    w(ltr('45 m'), '٤٥ د'),
                  ),
                  (
                    w('Write proposal', 'كتابة العرض'),
                    w('Mobile app', 'تطبيق الجوال'),
                    w(ltr('2 h'), '٢ س'),
                  ),
                ].indexed)
                  HologramListRow(
                    leading: const Icon(LucideIcons.clock),
                    title: Text(name),
                    subtitle: Text(sub),
                    trailing: Text(time),
                    selected: _row == i,
                    onTap: () => setState(() => _row = i),
                  ),
              ],
            ),
          ),
        ]),
        SheetSection(w('Dialog and toast', 'الحوار والإشعار'), [
          HologramButton(
            onPressed: () => showHologramDialog<bool>(
              context: context,
              builder: (context) => HologramDialog(
                title: Text(w('Discard this entry?', 'تجاهل هذا السجل؟')),
                content: Text(
                  w(
                    '1 h 20 m of Design review will be lost.',
                    'ستضيع ١ س ٢٠ د من مراجعة التصميم.',
                  ),
                ),
                actions: [
                  HologramButton.text(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(w('Keep', 'إبقاء')),
                  ),
                  HologramButton.primary(
                    isDestructiveAction: true,
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(w('Discard', 'تجاهل')),
                  ),
                ],
              ),
            ),
            child: Text(w('Open dialog', 'فتح الحوار')),
          ),
          HologramButton(
            onPressed: () => showHologramToast(
              context,
              Text(
                w('Timer stopped at 1 h 20 m', 'توقّف المؤقّت عند ١ س ٢٠ د'),
              ),
              actionLabel: Text(w('Undo', 'تراجع')),
              onAction: () {},
            ),
            child: Text(w('Show toast', 'إظهار الإشعار')),
          ),
        ]),
      ],
    );
  }
}
