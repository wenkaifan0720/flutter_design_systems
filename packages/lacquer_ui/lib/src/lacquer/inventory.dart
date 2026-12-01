/// Live specimens of the Lacquer parts in [RawInventoryRow.all]: each one
/// answers to its keys, pointer and screen reader as it will in an app.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/inventory.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'actions.dart';
import 'button.dart';
import 'charts.dart';
import 'choices.dart';
import 'collections.dart';
import 'display.dart';
import 'entry.dart';
import 'feedback.dart';
import 'lists.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'pickers.dart';
import 'popovers.dart';
import 'sliders.dart';
import 'text_field.dart';
import 'theme.dart';
import 'wayfinding.dart';

void _none() {}

const _places = [
  LacquerDestination(
    icon: Icon(LucideIcons.libraryBig),
    label: Text('Library'),
  ),
  LacquerDestination(icon: Icon(LucideIcons.notebookPen), label: Text('Notes')),
  LacquerDestination(icon: Icon(LucideIcons.settings), label: Text('Settings')),
];

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);

RawInventoryEntry _row(String id, WidgetBuilder builder) =>
    RawInventoryEntry.present(id, builder);

/// A value a specimen keeps, so it answers as it will in an app.
class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);

  final T initial;
  final Widget Function(BuildContext context, T value, ValueChanged<T> set)
  builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The component specimens in the Lacquer inventory.
abstract final class LacquerInventory {
  /// Every inventory row: a live Lacquer specimen, or the reason Lacquer
  /// leaves the row out. [RawInventory.verify] checks it answers them all.
  static final RawInventory registry = _registry();
}

const _pages = [
  LacquerChartSeries(
    label: 'Pages',
    points: [
      LacquerChartPoint(0, 12),
      LacquerChartPoint(1, 30),
      LacquerChartPoint(2, 18),
      LacquerChartPoint(3, 26),
      LacquerChartPoint(4, 40),
    ],
  ),
];

RawInventory _registry() => RawInventory(
  look: 'Lacquer',
  entries: [
    // Actions.
    _row(
      'Button',
      (_) => const Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          LacquerButton.primary(onPressed: _none, child: Text('Add book')),
          LacquerButton(onPressed: _none, child: Text('Shelve')),
          LacquerButton.text(onPressed: _none, child: Text('Later')),
          LacquerButton(
            onPressed: _none,
            isDestructiveAction: true,
            child: Text('Remove'),
          ),
        ],
      ),
    ),
    _row(
      'IconButton',
      (_) => const LacquerIconButton(
        icon: Icon(LucideIcons.pencil),
        semanticLabel: 'Edit',
        onPressed: _none,
      ),
    ),
    const RawInventoryEntry.absent(
      'FloatingActionButton',
      "Lacquer keeps a screen's one main action on the page, as the primary "
          "button (LacquerButton.primary: polished brass by night, the palette's "
          'lacquer by day) or in the app bar; a disc floating over the content '
          'would break the inlaid frame',
    ),
    _row(
      'ButtonGroup',
      (_) => const LacquerButtonGroup(
        items: [
          LacquerButtonGroupItem(label: Text('Bold'), onPressed: _none),
          LacquerButtonGroupItem(label: Text('Italic'), onPressed: _none),
          LacquerButtonGroupItem(label: Text('Quote'), onPressed: _none),
        ],
      ),
    ),
    _row(
      'ToggleGroup',
      (_) => _Live<Set<String>>(
        const {'bold'},
        (context, on, set) => LacquerToggleGroup<String>(
          semanticLabel: 'Style',
          selected: on,
          onSelectionChanged: set,
          toggles: const [
            LacquerToggle(
              value: 'bold',
              label: Text('Bold'),
              icon: Icon(LucideIcons.bold),
            ),
            LacquerToggle(
              value: 'italic',
              label: Text('Italic'),
              icon: Icon(LucideIcons.italic),
            ),
            LacquerToggle(
              value: 'underline',
              label: Text('Underline'),
              icon: Icon(LucideIcons.underline),
            ),
          ],
        ),
      ),
    ),
    _row(
      'SplitButton',
      (_) => const LacquerSplitButton(
        label: Text('Save'),
        onPressed: _none,
        actions: [
          LacquerSplitAction(label: 'Save a copy', onPressed: _none),
          LacquerSplitAction(label: 'Save as draft', onPressed: _none),
        ],
      ),
    ),
    _row(
      'Link',
      (_) => const LacquerLink(Text('Reading terms'), onPressed: _none),
    ),
    _row(
      'Kbd',
      (_) => const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LacquerKbd(Text('⌘')),
          SizedBox(width: 4),
          LacquerKbd(Text('K')),
        ],
      ),
    ),

    // Inputs.
    _row(
      'TextField',
      (_) => const LacquerTextField(labelText: 'Title', hintText: 'Orlando'),
    ),
    _row('TextArea', (_) => const LacquerTextArea(labelText: 'Note')),
    _row('SearchField', (_) => const LacquerSearchField()),
    _row(
      'PasswordField',
      (_) => const LacquerPasswordField(labelText: 'Password'),
    ),
    _row(
      'InputGroup',
      (_) => const LacquerInputGroup(
        labelText: 'Goal',
        prefixText: 'about',
        suffixText: 'pages',
      ),
    ),
    _row('InputOtp', (_) => const LacquerOtpField(length: 4)),
    _row(
      'NumberField',
      (_) => _Live<double?>(
        12,
        (context, v, set) => LacquerNumberField(
          value: v,
          min: 1,
          max: 99,
          semanticLabel: 'Copies',
          onChanged: set,
        ),
      ),
    ),
    _row(
      'Select',
      (_) => _Live<String?>(
        'fiction',
        (context, v, set) => LacquerSelect<String>(
          labelText: 'Shelf',
          value: v,
          onChanged: set,
          items: const [
            LacquerSelectItem(value: 'fiction', label: Text('Fiction')),
            LacquerSelectItem(value: 'poetry', label: Text('Poetry')),
            LacquerSelectItem(value: 'essays', label: Text('Essays')),
          ],
        ),
      ),
    ),
    _row(
      'Combobox',
      (_) => const LacquerCombobox<String>(
        labelText: 'Author',
        options: ['Austen', 'Baldwin', 'Morrison', 'Woolf'],
      ),
    ),
    _row(
      'MultiSelect',
      (_) => _Live<List<String>>(
        const ['Poetry'],
        (context, tags, set) => LacquerTagInput<String>(
          labelText: 'Shelves',
          values: tags,
          options: const ['Essays', 'Fiction', 'Poetry'],
          onCreate: (text) => text,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'Checkbox',
      (_) => _Live<bool>(
        true,
        (context, v, set) => LacquerCheckboxListTile(
          title: const Text('Remind me to read'),
          value: v,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'RadioGroup',
      (_) => _Live<String>(
        'daily',
        (context, v, set) => LacquerRadioGroup<String>(
          semanticLabel: 'Reminder',
          options: const ['daily', 'weekly'],
          labelOf: (o) => o == 'daily' ? 'Every day' : 'Every week',
          groupValue: v,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'Switch',
      (_) => _Live<bool>(
        true,
        (context, v, set) => LacquerSwitchListTile(
          title: const Text('Night reading'),
          value: v,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'Slider',
      (_) => _Live<double>(
        0.4,
        (context, v, set) =>
            LacquerSlider(value: v, onChanged: set, semanticLabel: 'Type size'),
      ),
    ),
    _row(
      'RangeSlider',
      (_) => _Live<LacquerRangeValues>(
        const LacquerRangeValues(0.2, 0.7),
        (context, v, set) => LacquerRangeSlider(
          values: v,
          onChanged: set,
          startLabel: 'Shortest',
          endLabel: 'Longest',
        ),
      ),
    ),
    _row(
      'SegmentedButton',
      (_) => _Live<String>(
        'all',
        (context, v, set) => LacquerSegmentedButton<String>(
          semanticLabel: 'Show',
          value: v,
          onChanged: set,
          segments: const [
            LacquerSegment(value: 'all', label: Text('All')),
            LacquerSegment(value: 'reading', label: Text('Reading')),
            LacquerSegment(value: 'done', label: Text('Done')),
          ],
        ),
      ),
    ),
    _row(
      'Chip',
      (_) => _Live<Set<String>>(
        const {'Poetry'},
        (context, on, set) => LacquerChipGroup(
          children: [
            for (final s in const ['Fiction', 'Poetry', 'Essays'])
              LacquerChip(
                label: Text(s),
                selected: on.contains(s),
                onSelected: (pick) =>
                    set(pick ? {...on, s} : ({...on}..remove(s))),
              ),
          ],
        ),
      ),
    ),
    _row(
      'Rating',
      (_) => _Live<double>(
        4,
        (context, v, set) =>
            LacquerRating(value: v, onChanged: set, semanticLabel: 'Rating'),
      ),
    ),
    _row(
      'FileUpload',
      (_) => const LacquerFileDrop(
        labelText: 'Cover',
        hintText: 'A JPEG, up to 5 MB',
        chooseLabel: Text('Choose a file'),
        onChoose: _none,
      ),
    ),
    _row(
      'DatePicker',
      (_) => _Live<DateTime?>(
        null,
        (context, v, set) => LacquerDatePicker(
          labelText: 'Due back',
          value: v,
          onChanged: set,
          firstDate: _first,
          lastDate: _last,
        ),
      ),
    ),
    _row(
      'DateRangePicker',
      (_) => _Live<LacquerDateRange?>(
        null,
        (context, v, set) => LacquerDateRangePicker(
          labelText: 'Away',
          value: v,
          onChanged: set,
          firstDate: _first,
          lastDate: _last,
        ),
      ),
    ),
    _row(
      'TimePicker',
      (_) => _Live<LacquerTime?>(
        const LacquerTime(hour: 21, minute: 30),
        (context, v, set) =>
            LacquerTimeField(labelText: 'Remind at', value: v, onChanged: set),
      ),
    ),
    _row(
      'Calendar',
      (_) => _Live<DateTime?>(
        DateTime(2026, 11, 23),
        (context, v, set) => LacquerCalendar(
          selectedDate: v,
          onDateChanged: set,
          firstDate: _first,
          lastDate: _last,
          currentDate: DateTime(2026, 11, 23),
        ),
      ),
    ),
    _row(
      'WheelPicker',
      (_) => _Live<int>(
        20,
        (context, v, set) => LacquerWheelPicker<int>(
          semanticLabel: 'Pages a day',
          items: const [10, 20, 30, 40, 50],
          labelOf: (n) => '$n pages',
          value: v,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'ColorPicker',
      (_) => _Live<Color>(
        const Color(0xFF982C1C),
        (context, v, set) => LacquerColorPicker(value: v, onChanged: set),
      ),
    ),
    _row(
      'FormField',
      (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LacquerTextField(
            labelText: 'Title',
            helperText: 'As printed on the spine',
          ),
          SizedBox(height: 16),
          LacquerTextField(labelText: 'ISBN', errorText: 'Thirteen digits'),
        ],
      ),
    ),

    // Navigation.
    _row(
      'AppBar',
      (_) => const LacquerAppBar(
        title: Text('Library'),
        onBack: _none,
        actions: [
          LacquerIconButton(
            icon: Icon(LucideIcons.search),
            semanticLabel: 'Search',
            onPressed: _none,
          ),
        ],
      ),
    ),
    _row(
      'NavigationBar',
      (_) => _Live<int>(
        0,
        (context, i, set) => LacquerNavigationBar(
          destinations: _places,
          selectedIndex: i,
          onDestinationSelected: set,
        ),
      ),
    ),
    _row(
      'NavigationRail',
      (_) => SizedBox(
        height: 280,
        child: _Live<int>(
          0,
          (context, i, set) => LacquerNavigationRail(
            destinations: _places,
            selectedIndex: i,
            onDestinationSelected: set,
          ),
        ),
      ),
    ),
    _row(
      'NavigationDrawer',
      (_) => SizedBox(
        height: 280,
        child: _Live<int>(
          0,
          (context, i, set) => LacquerNavigationDrawer(
            destinations: _places,
            selectedIndex: i,
            onDestinationSelected: set,
          ),
        ),
      ),
    ),
    _row(
      'TabBar',
      (_) => _Live<String>(
        'shelves',
        (context, v, set) => LacquerTabBar<String>(
          semanticLabel: 'Library',
          value: v,
          onChanged: set,
          tabs: const [
            LacquerSegment(value: 'shelves', label: Text('Shelves')),
            LacquerSegment(value: 'authors', label: Text('Authors')),
            LacquerSegment(value: 'notes', label: Text('Notes')),
          ],
        ),
      ),
    ),
    _row(
      'Breadcrumb',
      (_) => const LacquerBreadcrumb(
        crumbs: [
          LacquerCrumb(label: Text('Shelves'), onPressed: _none),
          LacquerCrumb(label: Text('Poetry')),
        ],
      ),
    ),
    _row(
      'Pagination',
      (_) => _Live<int>(
        3,
        (context, p, set) =>
            LacquerPagination(page: p, pageCount: 12, onPageChanged: set),
      ),
    ),
    _row(
      'StepProgress',
      (_) => const LacquerStepProgress(
        steps: [Text('Book'), Text('Shelf'), Text('Reminder')],
        currentStep: 1,
      ),
    ),
    _row(
      'PageDots',
      (_) => _Live<int>(
        0,
        (context, p, set) =>
            LacquerPageDots(pageCount: 4, page: p, onPageChanged: set),
      ),
    ),
    _row(
      'MenuBar',
      (_) => const LacquerMenuBar(
        menus: [
          LacquerMenuBarMenu(
            label: Text('Book'),
            items: [
              LacquerMenuItem(
                label: Text('New book'),
                shortcut: '⌘N',
                onPressed: _none,
              ),
              LacquerMenuItem(label: Text('Shelve'), onPressed: _none),
            ],
          ),
          LacquerMenuBarMenu(
            label: Text('View'),
            items: [
              LacquerMenuItem(label: Text('By author'), onPressed: _none),
            ],
          ),
        ],
      ),
    ),
    _row(
      'Command',
      (_) => const SizedBox(
        height: 320,
        child: LacquerCommandPalette(
          commands: [
            LacquerCommand(
              label: Text('New book'),
              group: 'Books',
              icon: Icon(LucideIcons.plus),
              shortcut: '⌘N',
              onPressed: _none,
            ),
            LacquerCommand(
              label: Text('Shelve'),
              group: 'Books',
              onPressed: _none,
            ),
            LacquerCommand(
              label: Text('Settings'),
              group: 'Go to',
              icon: Icon(LucideIcons.settings),
              onPressed: _none,
            ),
          ],
        ),
      ),
    ),
    _row(
      'Scaffold',
      (_) => SizedBox(
        height: 360,
        child: _Live<int>(
          0,
          (context, i, set) => LacquerScaffold(
            destinations: _places,
            selectedIndex: i,
            onDestinationSelected: set,
            body: Center(child: _places[i].label),
          ),
        ),
      ),
    ),

    // Containers.
    _row(
      'Card',
      (_) => const LacquerCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('Orlando'), Text('Virginia Woolf, 1928')],
        ),
      ),
    ),
    _row(
      'ListTile',
      (_) => const LacquerListTile(
        title: Text('Orlando'),
        subtitle: Text('Virginia Woolf'),
        leading: LacquerMonogram(Text('O')),
        value: Text('62%'),
        onTap: _none,
      ),
    ),
    _row(
      'ListSection',
      (_) => const LacquerListGroup(
        children: [
          LacquerListTile(
            title: Text('Orlando'),
            value: Text('62%'),
            onTap: _none,
          ),
          LacquerListTile(
            title: Text('Beloved'),
            value: Text('18%'),
            onTap: _none,
          ),
          LacquerListTile(
            title: Text('Persuasion'),
            value: Text('Done'),
            onTap: _none,
          ),
        ],
      ),
    ),
    _row(
      'SectionHeader',
      (_) => const LacquerSectionHeader(
        Text('Reading now'),
        trailing: LacquerButton.text(onPressed: _none, child: Text('See all')),
      ),
    ),
    _row(
      'Disclosure',
      (_) => const LacquerDisclosure(
        title: Text('About this edition'),
        child: Text('First published by the Hogarth Press in 1928.'),
      ),
    ),
    _row(
      'Table',
      (_) => const LacquerTable(
        columns: [
          LacquerTableColumn(Text('Book'), flex: 2),
          LacquerTableColumn(Text('Pages'), numeric: true),
        ],
        rows: [
          [Text('Orlando'), Text('333')],
          [Text('Beloved'), Text('324')],
        ],
      ),
    ),
    _row('DataTable', (_) => const _DataTableSpecimen()),
    _row(
      'Divider',
      (_) => const Column(
        children: [
          LacquerDivider(),
          SizedBox(height: 24),
          LacquerDivider(ornament: true),
        ],
      ),
    ),
    _row('ScrollArea', (_) => const _ScrollSpecimen()),
    _row(
      'Resizable',
      (_) => const SizedBox(
        height: 200,
        child: LacquerSplitView(
          semanticLabel: 'Shelves and books',
          first: Center(child: Text('Shelves')),
          second: Center(child: Text('Books')),
        ),
      ),
    ),
    _row(
      'CarouselView',
      (_) => LacquerCarousel(
        semanticLabel: 'Covers',
        itemCount: 4,
        itemBuilder: (context, i) => Center(child: Text('Cover ${i + 1}')),
      ),
    ),
    _row('ReorderableListView', (_) => const _ReorderSpecimen()),
    _row(
      'SwipeActions',
      (_) => const LacquerSwipeRow(
        endActions: [
          LacquerSwipeAction(
            label: Text('Remove'),
            icon: Icon(LucideIcons.trash2),
            isDestructiveAction: true,
            onPressed: _none,
          ),
        ],
        child: LacquerListTile(
          title: Text('Orlando'),
          subtitle: Text('Swipe to remove'),
        ),
      ),
    ),
    _row(
      'RefreshIndicator',
      (_) => SizedBox(
        height: 200,
        child: LacquerPullToRefresh(
          onRefresh: () async {},
          child: ListView(
            children: const [
              LacquerListTile(title: Text('Orlando')),
              LacquerListTile(title: Text('Beloved')),
              LacquerListTile(title: Text('Persuasion')),
            ],
          ),
        ),
      ),
    ),
    _row('TreeView', (_) => const _TreeSpecimen()),
    _row(
      'Timeline',
      (_) => const LacquerTimeline(
        entries: [
          LacquerTimelineEntry(title: Text('Started'), time: Text('Nov 2')),
          LacquerTimelineEntry(title: Text('Half way'), time: Text('Nov 14')),
          LacquerTimelineEntry(title: Text('Finished'), done: false),
        ],
      ),
    ),
    _row('Avatar', (_) => const LacquerAvatar(name: 'Virginia Woolf')),
    _row(
      'AvatarGroup',
      (_) => const LacquerAvatarGroup(
        avatars: [
          LacquerAvatar(name: 'Jane Austen'),
          LacquerAvatar(name: 'James Baldwin'),
          LacquerAvatar(name: 'Toni Morrison'),
          LacquerAvatar(name: 'Virginia Woolf'),
          LacquerAvatar(name: 'Zadie Smith'),
        ],
        max: 3,
      ),
    ),
    _row(
      'Badge',
      (_) => const LacquerBadge(
        count: 3,
        semanticLabel: '3 new notes',
        child: LacquerIconButton(
          icon: Icon(LucideIcons.bell),
          semanticLabel: 'Notes',
          onPressed: _none,
        ),
      ),
    ),
    _row(
      'Tag',
      (_) => const Wrap(
        spacing: 8,
        children: [
          LacquerTag(Text('Reading')),
          LacquerTag(Text('Finished'), tone: LacquerTone.success),
          LacquerTag(Text('Overdue'), tone: LacquerTone.danger),
        ],
      ),
    ),
    _row(
      'Media',
      (_) => const SizedBox(
        width: 200,
        child: LacquerMedia(image: null, semanticLabel: 'The cover of Orlando'),
      ),
    ),
    _row(
      'EmptyState',
      (_) => const LacquerStatusView(
        status: LacquerStatus.empty,
        title: Text('No books yet'),
        message: Text('Add the first one to start a shelf.'),
        actions: [
          LacquerButton.primary(onPressed: _none, child: Text('Add book')),
        ],
      ),
    ),
    _row(
      'DescriptionList',
      (_) => const LacquerDescriptionList(
        entries: [
          LacquerDescription(Text('Author'), Text('Virginia Woolf')),
          LacquerDescription(Text('Published'), Text('1928')),
          LacquerDescription(Text('Pages'), Text('333')),
        ],
      ),
    ),

    // Overlays.
    _row(
      'Dialog',
      (_) => const LacquerDialog(
        title: Text('Remove Orlando?'),
        content: Text('Your notes on it stay in Notes.'),
        actions: [
          LacquerButton.text(onPressed: _none, child: Text('Keep')),
          LacquerButton(
            onPressed: _none,
            isDestructiveAction: true,
            child: Text('Remove'),
          ),
        ],
      ),
    ),
    _row(
      'BottomSheet',
      (context) => LacquerButton(
        onPressed: () => showLacquerBottomSheet<void>(
          context: context,
          title: const Text('Orlando'),
          builder: (_) => const Text('Virginia Woolf, 1928. 333 pages.'),
        ),
        child: const Text('Open the sheet'),
      ),
    ),
    _row(
      'Sheet',
      (context) => LacquerButton(
        onPressed: () => showLacquerSideSheet<void>(
          context: context,
          title: const Text('Filters'),
          builder: (_) => const Text('Shelf, author and year.'),
        ),
        child: const Text('Open the side sheet'),
      ),
    ),
    _row(
      'ActionSheet',
      (context) => LacquerButton(
        onPressed: () => showLacquerActionSheet<String>(
          context: context,
          title: const Text('Orlando'),
          actions: const [
            LacquerSheetAction(label: Text('Share'), value: 'share'),
            LacquerSheetAction(
              label: Text('Remove'),
              value: 'remove',
              isDestructiveAction: true,
            ),
          ],
        ),
        child: const Text('Open the action sheet'),
      ),
    ),
    _row(
      'Popover',
      (_) => LacquerPopover(
        semanticLabel: 'Reading goal',
        builder: (context, toggle, open) =>
            LacquerButton(onPressed: toggle, child: const Text('Goal')),
        content: (context, close) => const Text('Forty pages a day.'),
      ),
    ),
    _row(
      'HoverCard',
      (_) => LacquerHoverCard(
        content: (_) => const Text('English writer, 1882–1941.'),
        child: const LacquerLink(Text('Virginia Woolf'), onPressed: _none),
      ),
    ),
    _row(
      'Tooltip',
      (_) => const LacquerTooltip(
        message: 'Edit',
        child: LacquerIconButton(
          icon: Icon(LucideIcons.pencil),
          semanticLabel: 'Edit',
          onPressed: _none,
        ),
      ),
    ),
    _row(
      'Menu',
      (_) => LacquerMenu(
        semanticLabel: 'Sort',
        items: const [
          LacquerMenuItem(label: Text('By title'), onPressed: _none),
          LacquerMenuItem(label: Text('By author'), onPressed: _none),
          LacquerMenuItem(
            label: Text('Remove all'),
            isDestructiveAction: true,
            onPressed: _none,
          ),
        ],
        builder: (context, toggle, open) =>
            LacquerButton(onPressed: toggle, child: const Text('Sort')),
      ),
    ),
    _row(
      'SnackBar',
      (context) => LacquerButton(
        onPressed: () => showLacquerToast(
          context,
          'Book moved to Finished',
          actionLabel: 'Undo',
          onAction: _none,
        ),
        child: const Text('Show a toast'),
      ),
    ),
    _row(
      'Banner',
      (_) => const LacquerBanner(
        title: Text('Sync paused'),
        message: Text('Your notes save here until you are online.'),
        tone: LacquerTone.warning,
      ),
    ),

    // Feedback.
    _row(
      'LinearProgressIndicator',
      (_) => const LacquerProgressBar(value: 0.4, semanticLabel: 'Uploading'),
    ),
    _row('CircularProgressIndicator', (_) => const LacquerSpinner()),
    _row(
      'Skeleton',
      (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LacquerSkeleton(width: 220),
          SizedBox(height: 8),
          LacquerSkeleton(width: 160),
        ],
      ),
    ),
    _row(
      'StatusView',
      (_) => const LacquerStatusView(
        status: LacquerStatus.error,
        title: Text("Couldn't sync"),
        message: Text('Check the connection and try again.'),
        actions: [LacquerButton(onPressed: _none, child: Text('Try again'))],
      ),
    ),
    _row(
      'Meter',
      (_) => const LacquerMeter(value: 0.62, label: Text('Shelf space')),
    ),

    // Charts.
    _row(
      'LineChart',
      (_) =>
          const LacquerLineChart(semanticLabel: 'Pages a day', series: _pages),
    ),
    _row(
      'BarChart',
      (_) => const LacquerBarChart(
        semanticLabel: 'Books finished',
        categories: ['Sep', 'Oct', 'Nov'],
        series: [
          LacquerChartSeries(
            label: 'Books',
            points: [
              LacquerChartPoint(0, 3),
              LacquerChartPoint(1, 5),
              LacquerChartPoint(2, 4),
            ],
          ),
        ],
      ),
    ),
    _row(
      'AreaChart',
      (_) =>
          const LacquerAreaChart(semanticLabel: 'Pages a day', series: _pages),
    ),
    _row(
      'PieChart',
      (_) => const LacquerPieChart(
        semanticLabel: 'Reading by shelf',
        centerLabel: '42',
        centerCaption: 'books',
        slices: [
          LacquerPieSlice(label: 'Fiction', value: 24),
          LacquerPieSlice(label: 'Poetry', value: 10),
          LacquerPieSlice(label: 'Essays', value: 8),
        ],
      ),
    ),
    _row(
      'Sparkline',
      (_) => const LacquerSparkline(
        values: [3, 5, 4, 8, 6],
        semanticLabel: 'Pages this week',
        width: 160,
      ),
    ),
  ],
);

class _Book {
  const _Book(this.title, this.pages);

  final String title;
  final int pages;
}

class _DataTableSpecimen extends StatefulWidget {
  const _DataTableSpecimen();

  @override
  State<_DataTableSpecimen> createState() => _DataTableSpecimenState();
}

class _DataTableSpecimenState extends State<_DataTableSpecimen> {
  final _table = LacquerTableController<_Book>(
    rows: const [
      _Book('Orlando', 333),
      _Book('Beloved', 324),
      _Book('Persuasion', 249),
    ],
    rowKey: (b) => b.title,
    columns: [
      LacquerDataColumn(id: 'title', label: 'Book', sortKey: (b) => b.title),
      LacquerDataColumn(
        id: 'pages',
        label: 'Pages',
        sortKey: (b) => b.pages,
        numeric: true,
      ),
    ],
  );

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LacquerDataTable<_Book>(
    controller: _table,
    cellBuilder: (context, b, column) =>
        Text(column == 'title' ? b.title : '${b.pages}'),
  );
}

class _ScrollSpecimen extends StatefulWidget {
  const _ScrollSpecimen();

  @override
  State<_ScrollSpecimen> createState() => _ScrollSpecimenState();
}

class _ScrollSpecimenState extends State<_ScrollSpecimen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 180,
    child: LacquerScrollArea(
      controller: _scroll,
      semanticLabel: 'Chapters',
      child: ListView(
        controller: _scroll,
        children: [
          for (var i = 1; i <= 12; i++)
            LacquerListTile(title: Text('Chapter $i')),
        ],
      ),
    ),
  );
}

class _ReorderSpecimen extends StatefulWidget {
  const _ReorderSpecimen();

  @override
  State<_ReorderSpecimen> createState() => _ReorderSpecimenState();
}

class _ReorderSpecimenState extends State<_ReorderSpecimen> {
  final _queue = ['Orlando', 'Beloved', 'Persuasion'];

  @override
  Widget build(BuildContext context) => LacquerReorderableList<String>(
    items: _queue,
    labelOf: (s) => s,
    onReorder: (from, to) =>
        setState(() => _queue.insert(to, _queue.removeAt(from))),
    itemBuilder: (context, s) => Text(s),
  );
}

class _Shelf {
  const _Shelf(this.name, [this.children = const []]);

  final String name;
  final List<_Shelf> children;
}

class _TreeSpecimen extends StatefulWidget {
  const _TreeSpecimen();

  @override
  State<_TreeSpecimen> createState() => _TreeSpecimenState();
}

class _TreeSpecimenState extends State<_TreeSpecimen> {
  static const _roots = [
    _Shelf('Fiction', [_Shelf('Orlando'), _Shelf('Beloved')]),
    _Shelf('Poetry', [_Shelf('Ariel')]),
  ];

  final _tree = LacquerTreeController<_Shelf>(
    roots: _roots,
    childrenOf: (s) => s.children,
    expanded: [_roots.first],
  );

  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LacquerTree<_Shelf>(
    controller: _tree,
    labelOf: (s) => s.name,
    semanticLabel: 'Shelves',
  );
}
