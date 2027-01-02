/// Keycap's live specimens, one for each part the shared component list
/// (ui_core's rows) names: the gallery's pages show them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void _none() {}

/// [key] with the platform's main modifier: Cmd on Apple's, Ctrl elsewhere.
SingleActivator _primary(LogicalKeyboardKey key) {
  final apple = switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => true,
    _ => false,
  };
  return SingleActivator(key, meta: apple, control: !apple);
}

/// [_primary]'s shortcut as the platform writes it, in words (Rubik draws
/// no ⌘).
String _label(BuildContext context, LogicalKeyboardKey key) =>
    rawShortcutLabel(context, _primary(key), appleSymbols: false);

/// A value a specimen holds and changes, so it can be worked.
class _Held<T> extends StatefulWidget {
  const _Held(this.initial, this.builder);

  final T initial;
  final Widget Function(BuildContext context, T value, ValueChanged<T> set)
  builder;

  @override
  State<_Held<T>> createState() => _HeldState<T>();
}

class _HeldState<T> extends State<_Held<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (v) => setState(() => _value = v));
}

/// A specimen that owns a controller and gives it back when the gallery
/// lets the row go.
class _Owned<C extends ChangeNotifier> extends StatefulWidget {
  const _Owned(this.make, this.builder);

  final C Function() make;
  final Widget Function(BuildContext context, C controller) builder;

  @override
  State<_Owned<C>> createState() => _OwnedState<C>();
}

class _OwnedState<C extends ChangeNotifier> extends State<_Owned<C>> {
  late final C _controller = widget.make();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// A scroll specimen's own controller.
class _Scrolled extends StatefulWidget {
  const _Scrolled();

  @override
  State<_Scrolled> createState() => _ScrolledState();
}

class _ScrolledState extends State<_Scrolled> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeycapScrollArea(
    controller: _controller,
    semanticLabel: 'Notes',
    child: ListView(
      controller: _controller,
      children: [
        for (final title in const [
          'Garden plan',
          'Reading list',
          'Train times',
          'Recipe: dal',
          'Gift ideas',
          'Bike repairs',
          'Quotes',
          'Packing list',
          'Meeting notes',
          'Book club',
        ])
          KeycapListTile(title: Text(title)),
      ],
    ),
  );
}

const _places = [
  KeycapDestination(icon: Icon(LucideIcons.notebookPen), label: Text('Notes')),
  KeycapDestination(icon: Icon(LucideIcons.folder), label: Text('Folders')),
  KeycapDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  KeycapDestination(icon: Icon(LucideIcons.settings), label: Text('Settings')),
];

typedef _Note = ({String title, int words});

const _notes = <_Note>[
  (title: 'Garden plan', words: 412),
  (title: 'Reading list', words: 180),
  (title: 'Train times', words: 96),
];

/// The specimens that fill the height they are given; a gallery frames
/// each in a box of this height.
const Map<String, double> kitSpecimenHeights = {
  'NavigationRail': 320,
  'NavigationDrawer': 320,
  'Scaffold': 360,
  'Resizable': 160,
  'ScrollArea': 200,
  'RefreshIndicator': 200,
  'Sheet': 320,
};

/// Each part's specimen, by the id of its row in the shared component list:
/// the row's name and what builds the specimen.
final Map<String, ({String name, WidgetBuilder build})> kitParts = {
  // Actions
  'Button': (
    name: 'Button (filled/outlined/text/danger)',
    build: (_) => const Wrap(
      spacing: KeycapSpacing.small,
      runSpacing: KeycapSpacing.small,
      children: [
        KeycapButton.accent(onPressed: _none, child: Text('Save')),
        KeycapButton(onPressed: _none, child: Text('Cancel')),
        KeycapButton.modifier(onPressed: _none, child: Text('Shift')),
        KeycapButton.text(onPressed: _none, child: Text('Skip')),
        KeycapButton(
          onPressed: _none,
          isDestructiveAction: true,
          child: Text('Delete'),
        ),
        KeycapButton.accent(
          onPressed: _none,
          isDestructiveAction: true,
          child: Text('Delete note'),
        ),
      ],
    ),
  ),
  'IconButton': (
    name: 'Icon button',
    build: (_) => const KeycapIconButton(
      icon: Icon(LucideIcons.pin),
      semanticLabel: 'Pin',
      onPressed: _none,
    ),
  ),
  'ButtonGroup': (
    name: 'Button group / toolbar',
    build: (_) => const KeycapToolbar(
      semanticLabel: 'Text',
      children: [
        KeycapIconButton(
          icon: Icon(LucideIcons.bold),
          semanticLabel: 'Bold',
          onPressed: _none,
        ),
        KeycapIconButton(
          icon: Icon(LucideIcons.italic),
          semanticLabel: 'Italic',
          onPressed: _none,
        ),
        KeycapIconButton(
          icon: Icon(LucideIcons.list),
          semanticLabel: 'List',
          onPressed: _none,
        ),
      ],
    ),
  ),
  'ToggleGroup': (
    name: 'Toggle button / toggle group',
    build: (_) => _Held<Set<String>>(
      const {'bold'},
      (context, on, set) => KeycapToggleGroup<String>(
        semanticLabel: 'Format',
        options: const [
          KeycapToggleOption(
            value: 'bold',
            icon: Icon(LucideIcons.bold),
            semanticLabel: 'Bold',
          ),
          KeycapToggleOption(
            value: 'italic',
            icon: Icon(LucideIcons.italic),
            semanticLabel: 'Italic',
          ),
          KeycapToggleOption(
            value: 'strike',
            icon: Icon(LucideIcons.strikethrough),
            semanticLabel: 'Strikethrough',
          ),
        ],
        selected: on,
        onSelectionChanged: set,
      ),
    ),
  ),
  'SplitButton': (
    name: 'Split button',
    build: (_) => const KeycapSplitButton(
      label: Text('Export'),
      onPressed: _none,
      menuLabel: 'More ways to export',
      actions: [
        RawSplitAction(label: 'Export as PDF', onPressed: _none),
        RawSplitAction(label: 'Export as text', onPressed: _none),
      ],
    ),
  ),
  'Link': (
    name: 'Link',
    build: (_) =>
        const KeycapLink(onPressed: _none, child: Text('Formatting help')),
  ),
  'Kbd': (
    name: 'Keyboard key (Kbd)',
    build: (_) => KeycapKbd.shortcut(_primary(LogicalKeyboardKey.keyK)),
  ),
  // Inputs
  'TextField': (
    name: 'Text field',
    build: (_) =>
        const KeycapTextField(labelText: 'Title', hintText: 'Garden plan'),
  ),
  'TextArea': (
    name: 'Text area',
    build: (_) => const KeycapTextField(
      labelText: 'Note',
      hintText: 'Start writing',
      maxLines: 4,
      minLines: 3,
    ),
  ),
  'SearchField': (
    name: 'Search field / search bar',
    build: (_) => const KeycapSearchField(hintText: 'Search notes'),
  ),
  'PasswordField': (
    name: 'Password field (reveal)',
    build: (_) => const KeycapPasswordField(labelText: 'Password'),
  ),
  'InputGroup': (
    name: 'Input group (prefix/suffix add-ons)',
    build: (_) => const KeycapInputGroup(
      labelText: 'Address',
      prefixText: 'https://',
      suffixText: '.notes',
    ),
  ),
  'InputOtp': (
    name: 'OTP / PIN code',
    build: (_) => const KeycapOtpField(semanticLabel: 'Sign-in code'),
  ),
  'NumberField': (
    name: 'Number field / quantity stepper',
    build: (_) => _Held<double?>(
      14,
      (context, n, set) => KeycapStepper(
        value: n,
        min: 10,
        max: 28,
        onChanged: set,
        semanticLabel: 'Text size',
        unit: 'pt',
      ),
    ),
  ),
  'Select': (
    name: 'Select / dropdown',
    build: (_) => _Held<String>(
      'edited',
      (context, v, set) => KeycapSelect<String>(
        labelText: 'Sort by',
        value: v,
        onChanged: set,
        items: const [
          KeycapSelectItem(value: 'edited', label: Text('Last edited')),
          KeycapSelectItem(value: 'created', label: Text('Created')),
          KeycapSelectItem(value: 'title', label: Text('Title')),
        ],
      ),
    ),
  ),
  'Combobox': (
    name: 'Combobox / autocomplete',
    build: (_) => _Held<String?>(
      null,
      (context, v, set) => KeycapCombobox<String>(
        labelText: 'Folder',
        value: v,
        onSelected: set,
        options: const ['Work', 'Home', 'Ideas', 'Travel', 'Recipes'],
      ),
    ),
  ),
  'MultiSelect': (
    name: 'Multi-select / tag input',
    build: (_) => _Held<List<String>>(
      const ['garden'],
      (context, v, set) => KeycapTagInput<String>(
        labelText: 'Tags',
        values: v,
        onChanged: set,
        options: const ['garden', 'spring', 'to buy', 'ideas'],
      ),
    ),
  ),
  'Checkbox': (
    name: 'Checkbox',
    build: (_) => _Held<bool>(
      true,
      (context, v, set) => KeycapCheckbox(
        value: v,
        onChanged: (n) => set(n ?? false),
        semanticLabel: 'Sow the beans',
      ),
    ),
  ),
  'RadioGroup': (
    name: 'Radio group',
    build: (_) => _Held<String>(
      'list',
      (context, v, set) => KeycapRadioGroup<String>(
        options: const ['list', 'grid'],
        groupValue: v,
        labelOf: (value) => value == 'grid' ? 'Grid' : 'List',
        semanticLabel: 'Layout',
        onChanged: set,
      ),
    ),
  ),
  'Switch': (
    name: 'Switch',
    build: (_) => _Held<bool>(
      true,
      (context, v, set) =>
          KeycapSwitch(value: v, onChanged: set, semanticLabel: 'Sync'),
    ),
  ),
  'Slider': (
    name: 'Slider',
    build: (_) => _Held<double>(
      0.4,
      (context, v, set) => KeycapSlider(
        value: v,
        onChanged: set,
        semanticLabel: 'Line spacing',
        valueText: (value) => '${(value * 100).round()}%',
      ),
    ),
  ),
  'RangeSlider': (
    name: 'Range slider',
    build: (_) => _Held<RawRangeValues>(
      const RawRangeValues(200, 800),
      (context, v, set) => KeycapRangeSlider(
        values: v,
        onChanged: set,
        max: 1000,
        startLabel: 'Fewest words',
        endLabel: 'Most words',
        valueText: (value) => '${value.round()} words',
      ),
    ),
  ),
  'SegmentedButton': (
    name: 'Segmented control',
    build: (_) => _Held<Set<String>>(
      const {'list'},
      (context, v, set) => KeycapSegmentedButton<String>(
        segments: const [
          KeycapSegment(value: 'list', label: Text('List')),
          KeycapSegment(value: 'grid', label: Text('Grid')),
        ],
        selected: v,
        onSelectionChanged: set,
      ),
    ),
  ),
  'Chip': (
    name: 'Chips (filter/choice/input)',
    build: (_) => _Held<bool>(
      true,
      (context, v, set) => Wrap(
        spacing: KeycapSpacing.small,
        children: [
          KeycapChip(Text('Pinned'), selected: v, onSelected: set),
          const KeycapChip(Text('garden'), onDeleted: _none),
        ],
      ),
    ),
  ),
  'Rating': (
    name: 'Rating',
    build: (_) => _Held<double>(
      4,
      (context, v, set) =>
          KeycapRating(value: v, onChanged: set, semanticLabel: 'How useful'),
    ),
  ),
  'FileUpload': (
    name: 'File upload / drop zone',
    build: (_) => const KeycapDropZone(
      buttonLabel: Text('Choose a file'),
      label: Text('Drop a file to attach'),
      hint: Text('Images or PDFs, up to 10 MB'),
      icon: Icon(LucideIcons.paperclip),
      onPressed: _none,
    ),
  ),
  'DatePicker': (
    name: 'Date picker',
    build: (_) => _Held<DateTime?>(
      DateTime(2026, 11, 20),
      (context, v, set) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.medium,
        children: [
          KeycapDatePicker(
            labelText: 'Remind me on',
            value: v,
            firstDate: DateTime(2026, 11, 16),
            lastDate: DateTime(2027, 2, 28),
            currentDate: DateTime(2026, 11, 16),
            onChanged: set,
          ),
          // The same day in a form's well, among text fields.
          KeycapDateField(
            labelText: 'Due date (form)',
            value: v,
            firstDate: DateTime(2026, 11, 16),
            lastDate: DateTime(2027, 2, 28),
            currentDate: DateTime(2026, 11, 16),
            onChanged: set,
          ),
        ],
      ),
    ),
  ),
  'DateRangePicker': (
    name: 'Date range picker',
    build: (_) => _Held<RawDateRange?>(
      RawDateRange(DateTime(2026, 12, 20), DateTime(2026, 12, 28)),
      (context, v, set) => KeycapDateRangePicker(
        labelText: 'Trip',
        value: v,
        firstDate: DateTime(2026, 11, 16),
        lastDate: DateTime(2027, 2, 28),
        currentDate: DateTime(2026, 11, 16),
        onChanged: set,
      ),
    ),
  ),
  'TimePicker': (
    name: 'Time picker',
    build: (_) => _Held<RawTimeOfDay?>(
      const RawTimeOfDay(hour: 9, minute: 30),
      (context, v, set) =>
          KeycapTimePicker(labelText: 'At', value: v, onChanged: set),
    ),
  ),
  'MonthPicker': (
    name: 'Month picker',
    build: (_) => _Held<DateTime>(
      DateTime(2026, 11),
      (context, v, set) => KeycapDatePicker(
        labelText: 'Invoice for',
        unit: RawCalendarUnit.month,
        value: v,
        firstDate: DateTime(2024),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 16),
        onChanged: set,
      ),
    ),
  ),
  'TimeRangePicker': (
    name: 'Time range picker',
    build: (_) => _Held<RawTimeRange?>(
      const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 17, minute: 30),
      ),
      (context, v, set) => KeycapTimeRangePicker(
        labelText: 'Office hours',
        value: v,
        onChanged: set,
      ),
    ),
  ),
  'Calendar': (
    name: 'Inline calendar',
    build: (_) => _Owned<RawCalendarController>(
      () => RawCalendarController(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2027, 3, 31),
        selectedDate: DateTime(2026, 11, 20),
        currentDate: DateTime(2026, 11, 16),
      ),
      (context, c) => SizedBox(
        width: 7 * RawTapTargets.of(context).touch.width,
        child: KeycapCalendar(controller: c),
      ),
    ),
  ),
  'WheelPicker': (
    name: 'Wheel picker',
    build: (_) => _Held<List<int>>(
      const [2],
      (context, v, set) => KeycapWheelPicker(
        semanticLabel: 'Remind me',
        selection: v,
        onChanged: set,
        columns: (_) => [
          RawPickerColumn(
            itemCount: 5,
            itemLabel: (i) => const [
              'At the time',
              '5 minutes before',
              '15 minutes before',
              '1 hour before',
              '1 day before',
            ][i],
            semanticLabel: 'When',
          ),
        ],
      ),
    ),
  ),
  'ColorPicker': (
    name: 'Color picker',
    build: (_) => _Owned<RawColorController>(
      () => RawColorController(const Color(0xFF2F59CF)),
      (context, c) =>
          SizedBox(width: 280, child: KeycapColorPicker(controller: c)),
    ),
  ),
  'FormField': (
    name: 'Form + field (label, help, error)',
    build: (_) => const KeycapField(
      labelText: 'Folder name',
      helperText: 'Shown in the sidebar',
      required: true,
      child: KeycapTextField(semanticLabel: 'Folder name'),
    ),
  ),
  // Navigation
  'AppBar': (
    name: 'App bar (incl. large/collapsing)',
    build: (_) => const KeycapAppBar(title: Text('Garden plan'), onBack: _none),
  ),
  'NavigationBar': (
    name: 'Bottom navigation bar',
    build: (_) => _Held<int>(
      0,
      (context, i, set) => KeycapNavigationBar(
        destinations: _places,
        selectedIndex: i,
        onDestinationSelected: set,
      ),
    ),
  ),
  'NavigationRail': (
    name: 'Navigation rail',
    build: (_) => _Held<int>(
      0,
      (context, i, set) => KeycapNavigationRail(
        destinations: _places,
        selectedIndex: i,
        onDestinationSelected: set,
      ),
    ),
  ),
  'NavigationDrawer': (
    name: 'Navigation drawer / sidebar',
    build: (_) => _Held<int>(
      0,
      (context, i, set) => KeycapSideNavigation(
        destinations: _places,
        selectedIndex: i,
        onDestinationSelected: set,
      ),
    ),
  ),
  'TabBar': (
    name: 'Tabs',
    build: (_) => _Held<String>(
      'all',
      (context, v, set) => KeycapTabBar<String>(
        tabs: const [
          KeycapSegment(value: 'all', label: Text('All')),
          KeycapSegment(value: 'pinned', label: Text('Pinned')),
          KeycapSegment(value: 'shared', label: Text('Shared')),
        ],
        value: v,
        onChanged: set,
      ),
    ),
  ),
  'Breadcrumb': (
    name: 'Breadcrumbs',
    build: (_) => const KeycapBreadcrumb(
      crumbs: [
        KeycapCrumb(Text('Folders'), onPressed: _none),
        KeycapCrumb(Text('Home'), onPressed: _none),
        KeycapCrumb(Text('Garden plan')),
      ],
    ),
  ),
  'Pagination': (
    name: 'Pagination',
    build: (_) => _Held<int>(
      3,
      (context, p, set) =>
          KeycapPagination(page: p, pageCount: 9, onPageChanged: set),
    ),
  ),
  'StepProgress': (
    name: 'Step progress / wizard',
    build: (_) => const KeycapStepProgress(
      steps: [Text('Account'), Text('Folders'), Text('Sync'), Text('Done')],
      currentStep: 1,
    ),
  ),
  'PageDots': (
    name: 'Page indicator dots',
    build: (_) => _Held<int>(
      1,
      (context, i, set) =>
          KeycapPageDots(pageCount: 4, page: i, onPageChanged: set),
    ),
  ),
  'MenuBar': (
    name: 'Menubar (desktop)',
    build: (context) => KeycapMenuBar(
      menus: [
        RawMenuEntry(
          label: 'File',
          children: [
            RawMenuEntry(
              label: 'New note',
              shortcut: _label(context, LogicalKeyboardKey.keyN),
              onPressed: _none,
            ),
            const RawMenuEntry(label: 'Export', onPressed: _none),
          ],
        ),
        const RawMenuEntry(
          label: 'View',
          children: [
            RawMenuEntry(
              label: 'Show word count',
              checked: true,
              onPressed: _none,
            ),
          ],
        ),
      ],
    ),
  ),
  'Command': (
    name: 'Command palette',
    build: (context) => SizedBox(
      width: 340,
      child: KeycapCommandPalette(
        maxHeight: 200,
        commands: [
          RawCommand(
            label: 'New note',
            group: 'Notes',
            shortcut: _label(context, LogicalKeyboardKey.keyN),
            onPressed: _none,
          ),
          const RawCommand(
            label: 'Open Folders',
            group: 'Go to',
            onPressed: _none,
          ),
          const RawCommand(label: 'Settings', group: 'Go to', onPressed: _none),
        ],
      ),
    ),
  ),
  'Scaffold': (
    name: 'Adaptive app shell / scaffold',
    build: (_) => _Held<int>(
      0,
      (context, i, set) => KeycapScaffold(
        destinations: _places,
        selectedIndex: i,
        onDestinationSelected: set,
        body: Center(child: _places[i].label),
      ),
    ),
  ),
  // Containers
  'Card': (
    name: 'Card',
    build: (_) =>
        const KeycapCard(child: Text('Sow the beans after the last frost.')),
  ),
  'ListTile': (
    name: 'List row / list tile',
    build: (_) => const KeycapListTile(
      title: Text('Garden plan'),
      subtitle: Text('Sow the beans after the last frost'),
      onTap: _none,
    ),
  ),
  'ListSection': (
    name: 'Grouped / inset list',
    build: (_) => const KeycapListGroup(
      header: Text('Account'),
      children: [
        KeycapListTile(title: Text('Profile'), onTap: _none),
        KeycapListTile(
          title: Text('Sync'),
          trailingText: Text('On'),
          onTap: _none,
        ),
      ],
    ),
  ),
  'SectionHeader': (
    name: 'Section header',
    build: (_) => const KeycapSectionHeader(Text('Pinned')),
  ),
  'Disclosure': (
    name: 'Accordion / expansion / collapsible',
    build: (_) => const KeycapDisclosure(
      title: Text('Formatting'),
      child: Text('Start a line with a dash to make a list.'),
    ),
  ),
  'Table': (
    name: 'Table',
    build: (_) => const KeycapTable(
      columns: [
        KeycapTableColumn(Text('Note'), flex: 2),
        KeycapTableColumn(Text('Words'), numeric: true),
      ],
      rows: [
        [Text('Garden plan'), Text('412')],
        [Text('Reading list'), Text('180')],
      ],
    ),
  ),
  'DataTable': (
    name: 'Data table (sort, select, paginate)',
    build: (_) => _Owned<RawDataTableController<_Note>>(
      () => RawDataTableController<_Note>(
        rows: _notes,
        columns: [
          RawDataColumn<_Note>(
            id: 'title',
            label: 'Note',
            sortKey: (n) => n.title,
          ),
          RawDataColumn<_Note>(
            id: 'words',
            label: 'Words',
            numeric: true,
            sortKey: (n) => n.words,
          ),
        ],
      ),
      (context, c) => KeycapDataTable<_Note>(
        controller: c,
        rowLabel: (n) => n.title,
        cellText: (n, column) => column.id == 'words' ? '${n.words}' : n.title,
      ),
    ),
  ),
  'Divider': (name: 'Divider / separator', build: (_) => const KeycapDivider()),
  'ScrollArea': (
    name: 'Scroll area / scrollbar',
    build: (_) => const _Scrolled(),
  ),
  'Resizable': (
    name: 'Resizable panels / split view',
    build: (_) => const KeycapSplitView(
      minFirst: 80,
      minSecond: 80,
      first: Center(child: Text('Notes')),
      second: Center(child: Text('Garden plan')),
    ),
  ),
  'CarouselView': (
    name: 'Carousel',
    build: (_) => KeycapCarousel(
      itemCount: 3,
      height: 140,
      semanticLabel: 'Tips',
      itemBuilder: (context, i) => Center(
        child: Text(const ['Pin a note', 'Tag a note', 'Share a note'][i]),
      ),
    ),
  ),
  'ReorderableListView': (
    name: 'Reorderable list',
    build: (_) => _Held<List<String>>(
      const ['Work', 'Home', 'Ideas'],
      (context, items, set) => KeycapReorderableList<String>(
        items: items,
        title: (i) => i,
        onReorder: (from, to) {
          final next = [...items];
          final moved = next.removeAt(from);
          next.insert(to > from ? to - 1 : to, moved);
          set(next);
        },
      ),
    ),
  ),
  'SwipeActions': (
    name: 'Swipe actions / dismissible',
    build: (_) => const KeycapSwipeActions(
      endActions: [
        RawSwipeAction(
          label: 'Delete',
          isDestructiveAction: true,
          onPressed: _none,
        ),
      ],
      child: KeycapListTile(
        title: Text('Train times'),
        trailingText: Text('96 words'),
      ),
    ),
  ),
  'RefreshIndicator': (
    name: 'Pull to refresh',
    build: (_) => KeycapRefresh(
      onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
      child: ListView(
        children: const [
          KeycapListTile(title: Text('Garden plan')),
          KeycapListTile(title: Text('Reading list')),
        ],
      ),
    ),
  ),
  'TreeView': (
    name: 'Tree view',
    build: (_) => _Owned<RawTreeController<String>>(
      () => RawTreeController<String>(
        roots: const ['Home', 'Work'],
        expanded: const ['Home'],
        childrenOf: (node) => switch (node) {
          'Home' => const ['Garden', 'Recipes'],
          'Work' => const ['Meetings'],
          _ => const [],
        },
      ),
      (context, c) => KeycapTree<String>(controller: c, labelOf: (n) => n),
    ),
  ),
  'Timeline': (
    name: 'Timeline',
    build: (_) => const KeycapTimeline(
      entries: [
        KeycapTimelineEntry(title: Text('Created'), time: Text('Mon 09:40')),
        KeycapTimelineEntry(
          title: Text('Shared with Sam'),
          time: Text('Mon 14:05'),
        ),
        KeycapTimelineEntry(
          title: Text('Editing'),
          detail: Text('Sam is adding the spring beds'),
          state: KeycapTimelineState.current,
        ),
        KeycapTimelineEntry(
          title: Text('Reminder'),
          state: KeycapTimelineState.upcoming,
        ),
      ],
    ),
  ),
  'Avatar': (
    name: 'Avatar',
    build: (_) => const KeycapAvatar(name: 'Ada Brook'),
  ),
  'AvatarGroup': (
    name: 'Avatar group / face pile',
    build: (_) => const KeycapAvatarGroup(
      names: ['Ada Brook', 'Sam Lee', 'Kit Ward', 'Jo Hart', 'Ravi Shah'],
    ),
  ),
  'Badge': (name: 'Badge (count)', build: (_) => const KeycapBadge(count: 3)),
  'Tag': (
    name: 'Tag / label pill',
    build: (_) => const Wrap(
      spacing: KeycapSpacing.small,
      children: [
        KeycapTag(Text('Synced'), tone: KeycapTone.success),
        KeycapTag(Text('Shared'), tone: KeycapTone.info),
        KeycapTag(Text('Draft')),
      ],
    ),
  ),
  'Media': (
    name: 'Image / media with fallback',
    build: (_) => const SizedBox(
      width: 240,
      child: KeycapMedia(
        semanticLabel: 'Seedlings in a tray',
        aspectRatio: 4 / 3,
        placeholder: Icon(LucideIcons.image),
      ),
    ),
  ),
  'EmptyState': (
    name: 'Empty state',
    build: (_) => const KeycapEmptyState(
      title: Text('No notes yet'),
      message: Text('Notes you write stand here, newest first.'),
      icon: Icon(LucideIcons.notebookPen),
      action: KeycapButton.accent(onPressed: _none, child: Text('New note')),
    ),
  ),
  'DescriptionList': (
    name: 'Key-value / description list',
    build: (_) => const KeycapDescriptionList(
      items: [
        (term: Text('Words'), value: Text('412')),
        (term: Text('Folder'), value: Text('Home')),
        (term: Text('Edited'), value: Text('Today, 09:40')),
      ],
    ),
  ),
  // Overlays
  'Dialog': (
    name: 'Dialog / alert dialog',
    build: (_) => const KeycapDialog(
      title: Text('Delete this note?'),
      content: Text('Garden plan goes to Recently deleted for 30 days.'),
      actions: [
        KeycapButton(onPressed: _none, child: Text('Keep')),
        KeycapButton.accent(
          onPressed: _none,
          isDestructiveAction: true,
          child: Text('Delete'),
        ),
      ],
    ),
  ),
  'BottomSheet': (
    name: 'Bottom sheet / modal sheet',
    build: (_) => const KeycapSheet(
      title: Text('Sort'),
      onClose: _none,
      child: Text('Last edited first'),
    ),
  ),
  'Sheet': (
    name: 'Side sheet / drawer overlay',
    build: (_) => const SizedBox(
      width: 300,
      child: KeycapSideSheet(
        title: Text('Details'),
        onClose: _none,
        child: Text('412 words, edited today'),
      ),
    ),
  ),
  'ActionSheet': (
    name: 'Action sheet',
    build: (_) => const KeycapActionSheet(
      title: Text('Garden plan'),
      onCancel: _none,
      actions: [
        KeycapSheetAction(Text('Duplicate'), onPressed: _none),
        KeycapSheetAction(
          Text('Delete'),
          isDestructiveAction: true,
          onPressed: _none,
        ),
      ],
    ),
  ),
  'Popover': (
    name: 'Popover',
    build: (_) => KeycapPopover(
      semanticLabel: 'Word count',
      builder: (context, anchor) =>
          KeycapButton(onPressed: anchor.toggle, child: const Text('Count')),
      content: (context, close) => const Text('412 words, 2,301 letters'),
    ),
  ),
  'HoverCard': (
    name: 'Hover card',
    build: (_) => KeycapHoverCard(
      card: (context) => const Text('Ada Brook, editing since Monday'),
      child: const KeycapLink(onPressed: _none, child: Text('Ada')),
    ),
  ),
  'Tooltip': (
    name: 'Tooltip',
    build: (_) => const KeycapTooltip(
      message: 'Pin to the top',
      child: KeycapIconButton(
        icon: Icon(LucideIcons.pin),
        semanticLabel: 'Pin',
        onPressed: _none,
      ),
    ),
  ),
  'Menu': (
    name: 'Menu / context menu',
    build: (_) => KeycapMenu(
      semanticLabel: 'Note',
      entries: const [
        RawMenuEntry(label: 'Pin', onPressed: _none),
        RawMenuEntry(label: 'Move', onPressed: _none),
        RawMenuEntry.divider(),
        RawMenuEntry(
          label: 'Delete',
          isDestructiveAction: true,
          onPressed: _none,
        ),
      ],
      builder: (context, anchor) => KeycapIconButton(
        icon: const Icon(LucideIcons.ellipsis),
        semanticLabel: 'More',
        onPressed: anchor.toggle,
      ),
    ),
  ),
  'SnackBar': (
    name: 'Toast / snackbar (stacking)',
    build: (context) => KeycapButton(
      onPressed: () => showKeycapToast(
        context,
        Text('Note moved to Work'),
        actionLabel: Text('Undo'),
        onAction: _none,
      ),
      child: const Text('Move a note'),
    ),
  ),
  'Banner': (
    name: 'Banner / inline alert',
    build: (_) => const KeycapBanner(
      title: Text('Offline'),
      message: Text('Changes sync when you are back online.'),
      actions: [KeycapButton.text(onPressed: _none, child: Text('Retry'))],
      onDismissed: _none,
    ),
  ),
  // Feedback
  'LinearProgressIndicator': (
    name: 'Linear progress',
    build: (_) =>
        const KeycapProgressBar(value: 0.4, semanticLabel: 'Exporting'),
  ),
  'CircularProgressIndicator': (
    name: 'Circular progress / spinner',
    build: (_) => const KeycapSpinner(semanticLabel: 'Syncing'),
  ),
  'Skeleton': (
    name: 'Skeleton',
    build: (_) => const Row(
      children: [
        KeycapSkeleton(width: 40, height: 40, radius: 10),
        SizedBox(width: KeycapSpacing.medium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KeycapSkeleton(width: 160, height: 14),
              SizedBox(height: KeycapSpacing.small),
              KeycapSkeleton(width: 100, height: 12),
            ],
          ),
        ),
      ],
    ),
  ),
  'StatusView': (
    name: 'Loading / error / success states',
    build: (_) => const KeycapStatusView(
      status: KeycapStatus.error,
      title: Text('Couldn’t sync'),
      message: Text('Your notes are safe on this device.'),
      action: KeycapButton.accent(onPressed: _none, child: Text('Try again')),
    ),
  ),
  'Meter': (
    name: 'Meter / gauge',
    build: (_) => const KeycapMeter(
      value: 0.62,
      label: Text('Storage'),
      valueLabel: Text('620 of 1,000 MB'),
    ),
  ),
  // Charts
  'LineChart': (
    name: 'Line chart',
    build: (_) => const KeycapLineChart(
      semanticLabel: 'Words written by month',
      labels: ['Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov'],
      series: [
        KeycapChartSeries('This year', [4200, 5800, 5100, 6600, 6100, 7400]),
        KeycapChartSeries('Last year', [3800, 4400, 4900, 4700, 5500, 6000]),
      ],
    ),
  ),
  'BarChart': (
    name: 'Bar chart',
    build: (_) => const KeycapBarChart(
      semanticLabel: 'Notes by folder',
      labels: ['Work', 'Home', 'Ideas', 'Travel'],
      series: [
        KeycapChartSeries('Notes', [14, 6, 9, 11]),
      ],
    ),
  ),
  'AreaChart': (
    name: 'Area chart',
    build: (_) => const KeycapAreaChart(
      semanticLabel: 'Notes by week',
      labels: ['W1', 'W2', 'W3', 'W4', 'W5'],
      series: [
        KeycapChartSeries('Notes', [12, 18, 15, 22, 19]),
      ],
    ),
  ),
  'PieChart': (
    name: 'Donut / pie',
    build: (_) => const KeycapDonutChart(
      semanticLabel: 'Notes by folder',
      centerLabel: 'Notes',
      slices: [('Work', 14), ('Home', 9), ('Ideas', 21)],
    ),
  ),
  'Sparkline': (
    name: 'Sparkline',
    build: (_) => const KeycapSparkline(
      values: [3, 5, 4, 7, 6, 9],
      semanticLabel: 'Notes this week, rising',
    ),
  ),
};
