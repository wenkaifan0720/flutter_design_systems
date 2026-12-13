import 'dart:math' as math;

import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'stage.dart';
import 'stint/today.dart';

/// The gallery: every part in its states, by night or by day, in each
/// effects preset. `?day`, `?preset=full|calm|plain`, `?dir=rtl` and
/// `?lang=ar` in the web address set the first view; `?s=today` (with
/// `form=desktop`) shows Stint's Today instead, `?ts=2` doubles the text.
/// The page's query (`?day&preset=full`), or on a device the same words
/// given as `--dart-define=HOLOGRAM_QUERY=day&preset=full`.
final Map<String, String> galleryQuery = {
  ...Uri.splitQueryString(const String.fromEnvironment('HOLOGRAM_QUERY')),
  ...Uri.base.queryParameters,
};

class HologramGalleryApp extends StatefulWidget {
  /// The gallery.
  const HologramGalleryApp({super.key});

  @override
  State<HologramGalleryApp> createState() => _HologramGalleryAppState();
}

class _HologramGalleryAppState extends State<HologramGalleryApp> {
  late bool _night = !galleryQuery.containsKey('day');
  late HologramEffects _effects = switch (galleryQuery['preset']) {
    'full' => HologramEffects.fullProjection,
    'plain' => HologramEffects.plain,
    _ => HologramEffects.calm,
  };
  final Map<String, String> _q = galleryQuery;
  late final bool _ar = _q['lang'] == 'ar';
  late final bool _rtl = _q['dir'] == 'rtl' || _ar;
  late final double _ts = double.tryParse(_q['ts'] ?? '') ?? 1;

  @override
  Widget build(BuildContext context) {
    final app = HologramApp(
      title: 'Hologram',
      debugShowCheckedModeBanner: false,
      brightness: _night ? Brightness.dark : Brightness.light,
      effects: _effects,
      locale: Locale(_ar ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      builder: (context, child) => Directionality(
        textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: _q['part'] != null
          ? PartStage(part: _q['part']!)
          : _q['s'] == 'today'
          ? TodayScreen(desktop: _q['form'] == 'desktop')
          : _Gallery(
              night: _night,
              effects: _effects,
              onNight: (v) => setState(() => _night = v),
              onEffects: (v) => setState(() => _effects = v),
            ),
    );
    if (_ts == 1) return app;
    return MediaQuery.fromView(
      view: View.of(context),
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(_ts)),
          child: app,
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({
    required this.night,
    required this.effects,
    required this.onNight,
    required this.onEffects,
  });

  final bool night;
  final HologramEffects effects;
  final ValueChanged<bool> onNight;
  final ValueChanged<HologramEffects> onEffects;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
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
    final theme = HologramTheme.of(context);
    final t = theme.textTheme;
    Widget section(
      String name,
      List<Widget> children, {
      bool wrap = true,
      WrapCrossAlignment cross = WrapCrossAlignment.start,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: t.heading),
          const SizedBox(height: 14),
          if (wrap)
            Wrap(
              spacing: 14,
              runSpacing: 14,
              crossAxisAlignment: cross,
              children: children,
            )
          else
            ...children,
        ],
      ),
    );
    // A column grows with the reader's text, up to the page's width.
    Widget column(List<Widget> children, {double width = 320}) => SizedBox(
      width: math.min(
        MediaQuery.textScalerOf(context).scale(width),
        MediaQuery.sizeOf(context).width - 48,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            c,
          ],
        ],
      ),
    );
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 64),
        children: [
          Text('Hologram', style: t.headline),
          const SizedBox(height: 20),
          section('View', [
            HologramButton(
              onPressed: () => widget.onNight(!widget.night),
              icon: Icon(widget.night ? LucideIcons.sun : LucideIcons.moon),
              child: Text(widget.night ? 'Day' : 'Night'),
            ),
            for (final (name, preset) in [
              ('Full projection', HologramEffects.fullProjection),
              ('Calm', HologramEffects.calm),
              ('Plain', HologramEffects.plain),
            ])
              HologramChip(
                label: Text(name),
                selected: widget.effects == preset,
                onSelected: (_) => widget.onEffects(preset),
              ),
          ], cross: WrapCrossAlignment.center),
          section('Buttons', [
            HologramButton.primary(
              onPressed: () => showHologramToast(
                context,
                const Text('2 orders assigned to Mia'),
                tone: HologramTone.success,
              ),
              child: const Text('Assign'),
            ),
            HologramButton(onPressed: () {}, child: const Text('Save draft')),
            HologramButton.text(onPressed: () {}, child: const Text('Cancel')),
            HologramButton(
              onPressed: () {},
              isDestructiveAction: true,
              icon: const Icon(LucideIcons.trash2),
              child: const Text('Delete'),
            ),
            const HologramButton.primary(onPressed: null, child: Text('Send')),
            const HologramButton(onPressed: null, child: Text('Disabled')),
            HologramIconButton(
              icon: const Icon(LucideIcons.search),
              semanticLabel: 'Search',
              onPressed: () {},
            ),
            HologramIconButton(
              icon: const Icon(LucideIcons.star),
              semanticLabel: 'Starred',
              selected: true,
              onPressed: () {},
            ),
          ]),
          section('Text fields', [
            column([
              const HologramTextField(
                labelText: 'Task',
                hintText: 'What are you working on?',
              ),
              HologramTextField(
                labelText: 'Search',
                hintText: 'Projects, people',
                leading: const Icon(LucideIcons.search),
              ),
            ]),
            column([
              const HologramTextField(
                labelText: 'Hours',
                hintText: '0',
                errorText: 'Enter a number of hours.',
              ),
              const HologramTextField(
                labelText: 'Client',
                hintText: 'Not editable',
                enabled: false,
              ),
            ]),
          ]),
          section('Choices', [
            column([
              HologramCheckbox(
                value: _all,
                tristate: true,
                label: const Text('All tasks'),
                onChanged: (v) => setState(() => _all = v),
              ),
              HologramCheckbox(
                value: _a,
                label: const Text('Billable'),
                onChanged: (v) => setState(() => _a = v!),
              ),
              HologramCheckbox(
                value: _b,
                label: const Text('Overtime'),
                onChanged: (v) => setState(() => _b = v!),
              ),
              const HologramCheckbox(
                value: true,
                label: Text('Locked'),
                onChanged: null,
              ),
            ], width: 220),
            column([
              HologramRadioGroup<String>(
                semanticLabel: 'Group by',
                options: const [
                  HologramRadioOption(value: 'day', label: 'By day'),
                  HologramRadioOption(value: 'week', label: 'By week'),
                  HologramRadioOption(
                    value: 'month',
                    label: 'By month',
                    enabled: false,
                  ),
                ],
                groupValue: _span,
                onChanged: (v) => setState(() => _span = v),
              ),
            ], width: 220),
            column([
              HologramSwitch(
                value: _reminders,
                label: const Text('Reminders'),
                onChanged: (v) => setState(() => _reminders = v),
              ),
              HologramSwitch(
                value: _sounds,
                label: const Text('Sounds'),
                onChanged: (v) => setState(() => _sounds = v),
              ),
              const HologramSwitch(
                value: true,
                label: Text('Managed'),
                onChanged: null,
              ),
            ], width: 220),
          ]),
          section('Slider and progress', [
            column([
              HologramSlider(
                value: _focus,
                semanticLabel: 'Focus',
                onChanged: (v) => setState(() => _focus = v),
              ),
              const HologramSlider(value: 0.6, onChanged: null),
              const HologramProgress(value: 0.78, semanticLabel: 'Week goal'),
              const HologramProgress(semanticLabel: 'Syncing'),
            ]),
          ]),
          section('Select and menu', [
            column([
              HologramSelect<String>(
                labelText: 'Project',
                items: const [
                  HologramSelectItem(value: 'studio', label: 'Studio'),
                  HologramSelectItem(value: 'web', label: 'Website'),
                  HologramSelectItem(value: 'app', label: 'Mobile app'),
                  HologramSelectItem(
                    value: 'old',
                    label: 'Archived',
                    enabled: false,
                  ),
                ],
                value: _project,
                onChanged: (v) => setState(() => _project = v),
              ),
            ], width: 260),
            HologramMenu(
              semanticLabel: 'Entry actions',
              entries: [
                RawMenuEntry(
                  label: 'Edit',
                  leading: const Icon(LucideIcons.pencil),
                  shortcut: '⌘E',
                  onPressed: () {},
                ),
                RawMenuEntry(
                  label: 'Duplicate',
                  leading: const Icon(LucideIcons.copy),
                  onPressed: () {},
                ),
                const RawMenuEntry.divider(),
                RawMenuEntry(
                  label: 'Delete',
                  leading: const Icon(LucideIcons.trash2),
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              builder: (context, anchor) => HologramButton(
                onPressed: anchor.toggle,
                icon: const Icon(LucideIcons.ellipsis),
                child: const Text('Actions'),
              ),
            ),
          ]),
          section('Tabs and chips', [
            SizedBox(
              width: 360,
              child: HologramTabs(
                tabs: const [Text('Today'), Text('Week'), Text('Month')],
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            HologramChip(
              label: const Text('Studio'),
              selected: _studio,
              onSelected: (v) => setState(() => _studio = v),
            ),
            HologramChip(
              label: const Text('Website'),
              selected: _web,
              onSelected: (v) => setState(() => _web = v),
            ),
            const HologramChip(label: Text('Billable')),
            const HologramChip(
              label: Text('Over budget'),
              tone: HologramTone.danger,
            ),
            const HologramChip(
              label: Text('On track'),
              tone: HologramTone.success,
            ),
          ]),
          section('Cards and rows', [
            SizedBox(
              width: 300,
              child: HologramCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This week', style: t.secondary),
                    const SizedBox(height: 4),
                    Text(_ltr('31 h 20 m'), style: t.figure),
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
                    ('Design review', 'Studio', _ltr('1 h 30 m')),
                    ('Client call', 'Website', _ltr('45 m')),
                    ('Write proposal', 'Mobile app', _ltr('2 h')),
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
          section('Dialog and toast', [
            HologramButton(
              onPressed: () => showHologramDialog<bool>(
                context: context,
                builder: (context) => HologramDialog(
                  title: const Text('Discard this entry?'),
                  content: const Text(
                    '1 h 20 m of Design review will be lost.',
                  ),
                  actions: [
                    HologramButton.text(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Keep'),
                    ),
                    HologramButton.primary(
                      isDestructiveAction: true,
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Discard'),
                    ),
                  ],
                ),
              ),
              child: const Text('Open dialog'),
            ),
            HologramButton(
              onPressed: () => showHologramToast(
                context,
                const Text('Timer stopped at 1 h 20 m'),
                actionLabel: const Text('Undo'),
                onAction: () {},
              ),
              child: const Text('Show toast'),
            ),
          ]),
        ],
      ),
    );
  }
}

/// A duration kept in reading order inside right-to-left text.
String _ltr(String s) => '\u2066$s\u2069';
