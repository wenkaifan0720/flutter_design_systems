import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'kit.dart';

/// What a page shows and tells (`?s=display`): banners, skeletons, status
/// views, spinners; badges, avatars, media, rules, descriptions, section
/// headers, disclosures and accordions, list groups, chat, the floating
/// key, a scroll area and a split view.
class DisplaySheet extends StatefulWidget {
  /// The sheet.
  const DisplaySheet({super.key});

  @override
  State<DisplaySheet> createState() => _DisplaySheetState();
}

// [n] in Arabic-Indic digits.
String _arabic(int n) =>
    String.fromCharCodes([for (final d in '$n'.codeUnits) 0x0660 + d - 0x30]);

class _DisplaySheetState extends State<DisplaySheet> {
  bool _banner = true;
  bool _daily = true;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _feedback(BuildContext context) => SheetColumn(width: 400, [
    if (_banner)
      HologramBanner(
        tone: HologramTone.warning,
        title: Text(say(context, 'Offline', 'غير متصل')),
        message: Text(
          say(
            context,
            'Entries are kept here until you are back.',
            'تُحفظ الإدخالات هنا حتى تعود.',
          ),
        ),
        onDismiss: () => setState(() => _banner = false),
      ),
    HologramBanner(
      tone: HologramTone.success,
      message: Text(
        say(
          context,
          'Week 19 was sent to Atlas.',
          'أُرسل الأسبوع ١٩ إلى أطلس.',
        ),
      ),
      actions: [
        HologramButton(
          onPressed: () {},
          child: Text(say(context, 'View', 'اعرض')),
        ),
      ],
    ),
    Row(
      children: [
        HologramSkeleton.circle(
          semanticLabel: say(context, 'Loading', 'جارٍ التحميل'),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HologramSkeleton.text(width: 160),
              SizedBox(height: 8),
              HologramSkeleton.text(),
            ],
          ),
        ),
      ],
    ),
    Row(
      children: [
        HologramSpinner(semanticLabel: say(context, 'Saving', 'جارٍ الحفظ')),
        const SizedBox(width: 16),
        HologramSpinner(
          value: 0.62,
          size: 28,
          semanticLabel: say(context, 'Upload', 'الرفع'),
        ),
        const SizedBox(width: 16),
        const HologramSpinner(tone: HologramTone.danger, size: 28),
      ],
    ),
    HologramSurface(
      kind: HologramSurfaceKind.plane,
      radius: HologramTheme.of(context).panelRadius,
      child: HologramStatusView(
        icon: const Icon(LucideIcons.listTodo),
        title: Text(say(context, 'No tasks yet', 'لا مهام بعد')),
        message: Text(
          say(context, 'Add one to start your day.', 'أضف مهمة لتبدأ يومك.'),
        ),
        actions: [
          HologramButton.primary(
            onPressed: () {},
            child: Text(say(context, 'Add a task', 'أضف مهمة')),
          ),
        ],
      ),
    ),
    HologramStatusView(
      compact: true,
      tone: HologramTone.danger,
      title: Text(say(context, 'Could not sync', 'تعذّرت المزامنة')),
      message: Text(say(context, 'Check your connection.', 'تحقّق من اتصالك.')),
    ),
  ]);

  Widget _people(BuildContext context) => SheetColumn(width: 400, [
    Wrap(
      spacing: 20,
      runSpacing: 14,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        HologramBadge(
          label: say(context, '3', '٣'),
          semanticLabel: say(context, '3 unread', '٣ غير مقروءة'),
          child: const Icon(LucideIcons.bell),
        ),
        HologramBadge(
          semanticLabel: say(context, 'New', 'جديد'),
          child: const Icon(LucideIcons.mail),
        ),
        HologramBadge(
          label: say(context, 'New', 'جديد'),
          tone: HologramTone.info,
        ),
        HologramBadge(
          label: say(context, 'Paid', 'مدفوع'),
          tone: HologramTone.success,
          icon: const Icon(LucideIcons.check),
        ),
        HologramChip(
          label: Text(say(context, 'Billable', 'قابل للفوترة')),
          tone: HologramTone.success,
        ),
      ],
    ),
    Row(
      children: [
        HologramAvatar(
          initials: say(context, 'AK', 'آك'),
          semanticLabel: say(context, 'Ana Kova', 'آنا كوفا'),
        ),
        const SizedBox(width: 16),
        HologramAvatarGroup(
          max: 3,
          semanticLabel: say(context, 'Five people', 'خمسة أشخاص'),
          children: [
            for (final (en, ar) in const [
              ('AK', 'آك'),
              ('KO', 'كو'),
              ('MR', 'مر'),
              ('RV', 'رف'),
              ('SA', 'سا'),
            ])
              HologramAvatar(initials: say(context, en, ar)),
          ],
        ),
      ],
    ),
    HologramMedia(
      aspectRatio: 16 / 9,
      caption: Text(say(context, 'The studio, May', 'الاستوديو، مايو')),
      semanticLabel: say(context, 'No picture yet', 'لا صورة بعد'),
    ),
    HologramDescriptionList(
      items: [
        HologramDescription(
          say(context, 'Status', 'الحالة'),
          Text(say(context, 'Open', 'مفتوح')),
        ),
        HologramDescription(
          say(context, 'Owner', 'المالك'),
          Text(say(context, 'Ana Kova', 'آنا كوفا')),
        ),
        HologramDescription(
          say(context, 'Logged', 'المسجّل'),
          Text(say(context, '12:45', '١٢:٤٥')),
        ),
      ],
    ),
  ]);

  Widget _lists(BuildContext context) => SheetColumn(width: 400, [
    HologramSectionHeader(
      Text(say(context, 'Today', 'اليوم')),
      trailing: HologramLink(
        Text(say(context, 'Show all', 'اعرض الكل')),
        onPressed: () {},
      ),
    ),
    HologramAccordion<String>(
      initiallyExpanded: const {'round'},
      children: [
        HologramDisclosure(
          value: 'round',
          title: Text(say(context, 'Rounding', 'التقريب')),
          trailing: Text(say(context, '15 min', '١٥ دقيقة')),
          child: Text(
            say(
              context,
              'Entries round up to the next quarter hour.',
              'تُقرَّب الإدخالات إلى ربع الساعة التالي.',
            ),
          ),
        ),
        HologramDisclosure(
          value: 'bill',
          title: Text(say(context, 'Billing', 'الفوترة')),
          child: Text(
            say(
              context,
              'Invoices go out on the 1st.',
              'تصدر الفواتير في الأول.',
            ),
          ),
        ),
        HologramDisclosure(
          value: 'off',
          enabled: false,
          title: Text(say(context, 'Payroll', 'الرواتب')),
          child: const SizedBox(),
        ),
      ],
    ),
    HologramListGroup(
      header: Text(say(context, 'Reminders', 'التذكيرات')),
      footer: Text(
        say(context, 'Sent at 17:00 local.', 'تُرسل الساعة ١٧:٠٠ محليًا.'),
      ),
      children: [
        // The switch is the row's one control, heard as a switch: the row
        // itself takes no tap.
        HologramListRow(
          title: Text(say(context, 'Daily summary', 'ملخص يومي')),
          trailing: HologramSwitch(
            value: _daily,
            semanticLabel: say(context, 'Daily summary', 'ملخص يومي'),
            onChanged: (v) => setState(() => _daily = v),
          ),
        ),
        HologramListRow(
          title: Text(say(context, 'Weekly report', 'تقرير أسبوعي')),
          subtitle: Text(say(context, 'Mondays', 'أيام الاثنين')),
          onTap: () {},
        ),
      ],
    ),
    const HologramDivider(),
    HologramChatBubble(
      side: HologramChatSide.incoming,
      sender: say(context, 'Ana', 'آنا'),
      text: say(context, 'Are the May hours in?', 'هل أُدخلت ساعات مايو؟'),
      time: DateTime(2026, 5, 12, 9, 41),
    ),
    HologramChatBubble(
      side: HologramChatSide.outgoing,
      text: say(context, 'All but Friday.', 'كلها عدا الجمعة.'),
      position: HologramChatRunPosition.first,
    ),
    HologramChatBubble(
      side: HologramChatSide.outgoing,
      text: say(context, 'Sending them now.', 'أرسلها الآن.'),
      position: HologramChatRunPosition.last,
      time: DateTime(2026, 5, 12, 9, 43),
      status: HologramChatStatus.failed,
      onRetry: () {},
    ),
  ]);

  Widget _panes(BuildContext context) => SheetColumn(width: 560, [
    SizedBox(
      height: 180,
      child: HologramSurface(
        kind: HologramSurfaceKind.plane,
        radius: HologramTheme.of(context).panelRadius,
        child: HologramSplitView(
          initialFraction: 0.4,
          minFirst: 120,
          minSecond: 160,
          semanticLabel: say(context, 'Resize the list', 'غيّر حجم القائمة'),
          first: HologramScrollArea(
            controller: _scroll,
            alwaysShown: true,
            semanticLabel: say(context, 'Entries', 'الإدخالات'),
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              children: [
                for (var i = 1; i <= 14; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      say(context, 'Entry $i', 'الإدخال ${_arabic(i)}'),
                    ),
                  ),
              ],
            ),
          ),
          second: Center(child: Text(say(context, 'Detail', 'التفاصيل'))),
        ),
      ),
    ),
    Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Wrap(
        spacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          HologramFloatingButton.extended(
            icon: const Icon(LucideIcons.plus),
            label: Text(say(context, 'New task', 'مهمة جديدة')),
            onPressed: () {},
          ),
          HologramFloatingButton(
            icon: const Icon(LucideIcons.plus),
            semanticLabel: say(context, 'New task', 'مهمة جديدة'),
            onPressed: () {},
          ),
        ],
      ),
    ),
  ]);

  @override
  Widget build(BuildContext context) => SheetPage(
    children: [
      SheetSection(say(context, 'Feedback', 'الإفادة'), [_feedback(context)]),
      SheetSection(say(context, 'Display', 'العرض'), [
        _people(context),
        _lists(context),
      ]),
      SheetSection(
        say(context, 'Panes and the main key', 'الألواح والمفتاح الرئيسي'),
        [_panes(context)],
      ),
    ],
  );
}
