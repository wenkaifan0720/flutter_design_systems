import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawMenuEntry;

import 'kit.dart';

/// What opens over a page: tips, popovers, cards, menus, sheets and the
/// tour (`?s=overlays`). The sheets also stand in the page, as they look
/// open.
class OverlaysSheet extends StatefulWidget {
  /// The sheet.
  const OverlaysSheet({super.key});

  @override
  State<OverlaysSheet> createState() => _OverlaysSheetState();
}

class _OverlaysSheetState extends State<OverlaysSheet> {
  final _keys = [GlobalKey(), GlobalKey(), GlobalKey()];
  int? _step;
  String _did = '';

  List<HologramSheetAction> _actions(BuildContext context) => [
    HologramSheetAction(
      Text(say(context, 'Duplicate', 'تكرار')),
      icon: const Icon(LucideIcons.copy),
      onPressed: () => setState(() => _did = 'duplicate'),
    ),
    HologramSheetAction(
      Text(say(context, 'Move to project…', 'انقل إلى مشروع…')),
      icon: const Icon(LucideIcons.folderInput),
      onPressed: () => setState(() => _did = 'move'),
    ),
    HologramSheetAction(
      Text(say(context, 'Delete entry', 'احذف الإدخال')),
      icon: const Icon(LucideIcons.trash2),
      isDestructiveAction: true,
      onPressed: () => setState(() => _did = 'delete'),
    ),
  ];

  Widget _filters(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HologramCheckbox(
        value: true,
        onChanged: (_) {},
        label: Text(say(context, 'Billable only', 'القابل للفوترة فقط')),
      ),
      const SizedBox(height: 10),
      HologramCheckbox(
        value: false,
        onChanged: (_) {},
        label: Text(say(context, 'Include archived', 'أدرج المؤرشف')),
      ),
      const SizedBox(height: 10),
      HologramSwitch(
        value: true,
        onChanged: (_) {},
        label: Text(say(context, 'Group by client', 'جمّع حسب العميل')),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = HologramTheme.of(context);
    final c = t.colors;
    final steps = [
      HologramTourStep(
        target: _keys[0],
        title: Text(say(context, 'Start a timer', 'ابدأ مؤقتًا')),
        body: Text(
          say(
            context,
            'Every entry starts here; it keeps running when you leave.',
            'كل إدخال يبدأ من هنا، ويستمر حين تغادر.',
          ),
        ),
      ),
      HologramTourStep(
        target: _keys[1],
        title: Text(say(context, 'Filter the week', 'صفِّ الأسبوع')),
        body: Text(
          say(
            context,
            'Show billable work only, or one client.',
            'اعرض العمل القابل للفوترة فقط، أو عميلًا واحدًا.',
          ),
        ),
      ),
      HologramTourStep(
        title: Text(say(context, 'All set', 'كل شيء جاهز')),
        body: Text(
          say(
            context,
            'The tour is in Settings whenever you want it again.',
            'الجولة في الإعدادات متى أردتها مجددًا.',
          ),
        ),
      ),
    ];
    return HologramTour(
      steps: steps,
      step: _step,
      onStepChanged: (s) => setState(() => _step = s),
      child: SheetPage(
        children: [
          SheetSection(say(context, 'Tooltip', 'تلميح'), [
            HologramTooltip(
              message: say(context, 'Start a timer', 'ابدأ مؤقتًا'),
              child: KeyedSubtree(
                key: _keys[0],
                child: HologramIconButton(
                  icon: const Icon(LucideIcons.play),
                  semanticLabel: say(context, 'Start', 'ابدأ'),
                  onPressed: () {},
                ),
              ),
            ),
            HologramTooltip(
              message: say(
                context,
                'Billable hours this week',
                'الساعات القابلة للفوترة هذا الأسبوع',
              ),
              child: HologramChip(
                label: Text(say(context, ltr('31 h 20 m'), '٣١ س ٢٠ د')),
              ),
            ),
          ], cross: WrapCrossAlignment.center),
          SheetSection(
            say(context, 'Popover and hover card', 'منبثقة وبطاقة'),
            [
              HologramPopover(
                semanticLabel: say(context, 'Filter', 'تصفية'),
                builder: (context, anchor) => KeyedSubtree(
                  key: _keys[1],
                  child: HologramButton(
                    onPressed: anchor.toggle,
                    child: Text(say(context, 'Filter', 'تصفية')),
                  ),
                ),
                content: (context, close) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      say(context, 'Filter the week', 'صفِّ الأسبوع'),
                      style: t.textTheme.heading,
                    ),
                    const SizedBox(height: 12),
                    _filters(context),
                    const SizedBox(height: 14),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: HologramButton.primary(
                        onPressed: close,
                        child: Text(say(context, 'Apply', 'طبّق')),
                      ),
                    ),
                  ],
                ),
              ),
              HologramHoverCard(
                card: (context) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      say(context, 'Field study', 'دراسة ميدانية'),
                      style: t.textTheme.heading,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      say(
                        context,
                        '12 h 40 m this week · 4 people',
                        '١٢ س ٤٠ د هذا الأسبوع · ٤ أشخاص',
                      ),
                      style: t.textTheme.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
                child: Text(
                  say(context, '@field-study', '@دراسة-ميدانية'),
                  style: t.textTheme.body.copyWith(color: c.light),
                ),
              ),
            ],
            cross: WrapCrossAlignment.center,
          ),
          SheetSection(say(context, 'Context menu', 'قائمة السياق'), [
            HologramContextMenu(
              entries: [
                RawMenuEntry(
                  label: say(context, 'Edit', 'تحرير'),
                  leading: const Icon(LucideIcons.pencil),
                  shortcut: ltr('E'),
                  onPressed: () {},
                ),
                RawMenuEntry(
                  label: say(context, 'Duplicate', 'تكرار'),
                  leading: const Icon(LucideIcons.copy),
                  shortcut: ltr('⌘ D'),
                  onPressed: () {},
                ),
                RawMenuEntry(
                  label: say(context, 'Move to', 'انقل إلى'),
                  leading: const Icon(LucideIcons.folderInput),
                  children: [
                    RawMenuEntry(
                      label: say(context, 'Field study', 'دراسة ميدانية'),
                      onPressed: () {},
                    ),
                    RawMenuEntry(
                      label: say(context, 'Atlas redesign', 'إعادة تصميم أطلس'),
                      onPressed: () {},
                    ),
                  ],
                ),
                const RawMenuEntry.divider(),
                RawMenuEntry(
                  label: say(context, 'Delete', 'احذف'),
                  leading: const Icon(LucideIcons.trash2),
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              child: HologramCard(
                child: SizedBox(
                  width: 280,
                  child: Text(
                    say(
                      context,
                      'Right-click or long-press this entry',
                      'انقر بالزر الأيمن أو اضغط مطوّلًا على هذا الإدخال',
                    ),
                  ),
                ),
              ),
            ),
          ]),
          SheetSection(say(context, 'Sheets', 'الأوراق'), [
            Builder(
              builder: (context) => HologramButton(
                onPressed: () => showHologramBottomSheet<void>(
                  context: context,
                  title: Text(say(context, 'Filter the week', 'صفِّ الأسبوع')),
                  footer: [
                    Builder(
                      builder: (context) => HologramButton.primary(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(say(context, 'Apply', 'طبّق')),
                      ),
                    ),
                  ],
                  builder: _filters,
                ),
                child: Text(say(context, 'Bottom sheet', 'ورقة سفلية')),
              ),
            ),
            Builder(
              builder: (context) => HologramButton(
                onPressed: () => showHologramSideSheet<void>(
                  context: context,
                  title: Text(say(context, 'Filters', 'عوامل التصفية')),
                  builder: _filters,
                ),
                child: Text(say(context, 'Side sheet', 'ورقة جانبية')),
              ),
            ),
            Builder(
              builder: (context) => HologramButton(
                onPressed: () => showHologramActionSheet(
                  context: context,
                  title: Text(say(context, 'Design review', 'مراجعة التصميم')),
                  message: Text(
                    say(
                      context,
                      ltr('Tue 10:00 – 11:30'),
                      'الثلاثاء ١٠:٠٠ – ١١:٣٠',
                    ),
                  ),
                  actions: _actions(context),
                ),
                child: Text(say(context, 'Action sheet', 'ورقة إجراءات')),
              ),
            ),
            if (_did.isNotEmpty)
              Text(
                say(context, 'Did: $_did', 'نُفّذ: $_did'),
                style: t.textTheme.caption.copyWith(color: c.inkMuted),
              ),
          ], cross: WrapCrossAlignment.center),
          SheetSection(say(context, 'As they stand open', 'كما تبدو مفتوحة'), [
            SizedBox(
              width: 360,
              height: 300,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: HologramSheet(
                  title: Text(say(context, 'Filter the week', 'صفِّ الأسبوع')),
                  onClose: () {},
                  footer: [
                    HologramButton.primary(
                      onPressed: () {},
                      child: Text(say(context, 'Apply', 'طبّق')),
                    ),
                  ],
                  child: _filters(context),
                ),
              ),
            ),
            SizedBox(
              width: 320,
              height: 300,
              child: HologramSideSheet(
                title: Text(say(context, 'Filters', 'عوامل التصفية')),
                onClose: () {},
                child: _filters(context),
              ),
            ),
            SizedBox(
              width: 360,
              child: HologramActionSheet(
                title: Text(say(context, 'Design review', 'مراجعة التصميم')),
                message: Text(
                  say(
                    context,
                    ltr('Tue 10:00 – 11:30'),
                    'الثلاثاء ١٠:٠٠ – ١١:٣٠',
                  ),
                ),
                actions: _actions(context),
                onCancel: () {},
              ),
            ),
          ]),
          SheetSection(say(context, 'Tour', 'جولة'), [
            HologramButton.primary(
              onPressed: () => setState(() => _step = 0),
              child: Text(say(context, 'Take the tour', 'خذ الجولة')),
            ),
          ]),
        ],
      ),
    );
  }
}
