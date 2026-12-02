/// Live specimens of the Sketch parts in [RawInventoryRow.all]: each one
/// answers to its keys, pointer and screen reader as it will in an app.
library;

import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/widgets.dart';
import 'package:ui_core/inventory.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'actions.dart';
import 'button.dart';
import 'charts.dart';
import 'choices.dart';
import 'collections.dart';
import 'display.dart';
import 'entry.dart';
import 'feedback.dart';
import 'icons.dart';
import 'lists.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'pickers.dart';
import 'popovers.dart';
import 'sliders.dart';
import 'text_field.dart';
import 'wayfinding.dart';

void _none() {}

const _places = [
  SketchDestination(icon: SketchIcon(LucideIcons.bookOpen), label: 'Reading'),
  SketchDestination(icon: SketchIcon(LucideIcons.notebookPen), label: 'Notes'),
  SketchDestination(icon: SketchIcon(LucideIcons.settings), label: 'Settings'),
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

/// Sketch's answer to ui_core's shared inventory: every component the looks
/// share, with a live specimen in Sketch or its reason for being absent.
/// `RawInventoryGallery(inventory: SketchInventory.registry)` shows them.
///
/// {@category Theme}
abstract final class SketchInventory {
  /// Every inventory row: a live Sketch specimen, or the reason Sketch
  /// leaves the row out. [RawInventory.verify] checks it answers them all.
  static final RawInventory registry = _registry();
}

const _pages = [
  SketchChartSeries(
    label: 'Pages',
    points: [
      SketchChartPoint(0, 12),
      SketchChartPoint(1, 30),
      SketchChartPoint(2, 18),
      SketchChartPoint(3, 26),
      SketchChartPoint(4, 40),
    ],
  ),
];

RawInventory _registry() => RawInventory(
  look: 'Sketch',
  entries: [
    // Actions.
    _row(
      'Button',
      (_) => const Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          SketchButton.primary(onPressed: _none, child: Text('Add book')),
          SketchButton(onPressed: _none, child: Text('Shelve')),
          SketchButton.text(onPressed: _none, child: Text('Later')),
          SketchButton(
            onPressed: _none,
            isDestructiveAction: true,
            child: Text('Remove'),
          ),
        ],
      ),
    ),
    _row(
      'IconButton',
      (_) => const SketchIconButton(
        icon: SketchIcon(LucideIcons.pencil),
        semanticLabel: 'Edit',
        onPressed: _none,
      ),
    ),
    const RawInventoryEntry.absent(
      'FloatingActionButton',
      "Sketch keeps a screen's one main action on the page, as the primary "
          'button (SketchButton.primary, inked in the accent) or in the app '
          "bar; a disc floating over the content would sit off the page's "
          'paper',
    ),
    _row(
      'ButtonGroup',
      (_) => const SketchButtonGroup(
        items: [
          SketchButtonGroupItem(label: 'Bold', onPressed: _none),
          SketchButtonGroupItem(label: 'Italic', onPressed: _none),
          SketchButtonGroupItem(label: 'Quote', onPressed: _none),
        ],
      ),
    ),
    _row(
      'ToggleGroup',
      (_) => _Live<Set<String>>(
        const {'bold'},
        (context, on, set) => SketchSegmentedButton<String>(
          semanticLabel: 'Style',
          multiSelectionEnabled: true,
          emptySelectionAllowed: true,
          expand: false,
          selected: on,
          onSelectionChanged: set,
          segments: const [
            SketchSegment(value: 'bold', label: 'Bold'),
            SketchSegment(value: 'italic', label: 'Italic'),
            SketchSegment(value: 'mark', label: 'Mark'),
          ],
        ),
      ),
    ),
    _row(
      'SplitButton',
      (_) => const SketchSplitButton.primary(
        label: Text('Save'),
        onPressed: _none,
        actions: [
          SketchSplitAction(label: 'Save a copy', onPressed: _none),
          SketchSplitAction(label: 'Save as a draft', onPressed: _none),
        ],
      ),
    ),
    _row(
      'Link',
      (_) => const SketchLink(Text('Read the first chapter'), onPressed: _none),
    ),
    _row(
      'Kbd',
      (_) => const Wrap(
        spacing: 6,
        children: [SketchKbd(Text('⌘')), SketchKbd(Text('K'))],
      ),
    ),

    // Entry.
    _row(
      'TextField',
      (_) => const SketchTextField(
        labelText: 'Title',
        hintText: 'Middlemarch',
        helperText: 'As it is on the cover',
      ),
    ),
    _row(
      'TextArea',
      (_) => const SketchTextField(
        labelText: 'Note',
        hintText: 'What stayed with you',
        maxLines: 4,
        minLines: 3,
      ),
    ),
    _row(
      'SearchField',
      (_) => const SketchSearchField(hintText: 'Search books'),
    ),
    _row(
      'PasswordField',
      (_) => const SketchPasswordField(labelText: 'Password'),
    ),
    _row(
      'InputGroup',
      (_) => const SketchInputGroup(
        labelText: 'Website',
        prefixText: 'https://',
        suffixText: '.com',
      ),
    ),
    _row('InputOtp', (_) => const SketchOtpField()),
    _row(
      'NumberField',
      (_) => _Live<double?>(
        20,
        (context, v, set) => SketchNumberField(
          labelText: 'Daily goal',
          value: v,
          min: 5,
          max: 120,
          step: 5,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'Select',
      (_) => _Live<String?>(
        'author',
        (context, v, set) => SketchSelect<String>(
          labelText: 'Sort by',
          value: v,
          onChanged: set,
          items: const [
            SketchSelectItem(value: 'author', label: 'Author'),
            SketchSelectItem(value: 'title', label: 'Title'),
            SketchSelectItem(value: 'added', label: 'Date added'),
          ],
        ),
      ),
    ),
    _row(
      'Combobox',
      (_) => const SketchCombobox<String>(
        labelText: 'Author',
        options: [
          'George Eliot',
          'Jane Austen',
          'Toni Morrison',
          'Virginia Woolf',
        ],
      ),
    ),
    _row(
      'MultiSelect',
      (_) => _Live<List<String>>(
        const ['Novels'],
        (context, v, set) => SketchTagInput<String>(
          labelText: 'Genres',
          values: v,
          onChanged: set,
          options: const ['Novels', 'Poetry', 'Essays', 'Letters'],
        ),
      ),
    ),
    _row(
      'Checkbox',
      (_) => _Live<bool?>(
        true,
        (context, v, set) => SketchCheckbox(
          value: v,
          onChanged: set,
          label: const Text('Lent to a friend'),
        ),
      ),
    ),
    _row(
      'RadioGroup',
      (_) => _Live<String?>(
        'paper',
        (context, v, set) => SketchRadioGroup<String>(
          semanticLabel: 'Format',
          options: const ['paper', 'ebook', 'audio'],
          groupValue: v,
          labelOf: (o) => switch (o) {
            'paper' => 'Paper',
            'ebook' => 'E-book',
            _ => 'Audio',
          },
          onChanged: set,
        ),
      ),
    ),
    _row(
      'Switch',
      (_) => _Live<bool>(
        true,
        (context, v, set) =>
            SketchSwitch(value: v, onChanged: set, semanticLabel: 'Reminders'),
      ),
    ),
    _row(
      'Slider',
      (_) => _Live<double>(
        20,
        (context, v, set) => SketchSlider(
          value: v,
          min: 5,
          max: 60,
          divisions: 11,
          onChanged: set,
          semanticLabel: 'Daily goal',
        ),
      ),
    ),
    _row(
      'RangeSlider',
      (_) => _Live<SketchRangeValues>(
        const SketchRangeValues(20, 45),
        (context, v, set) =>
            SketchRangeSlider(values: v, min: 5, max: 60, onChanged: set),
      ),
    ),
    _row(
      'SegmentedButton',
      (_) => _Live<Set<String>>(
        const {'week'},
        (context, v, set) => SketchSegmentedButton<String>(
          semanticLabel: 'Range',
          selected: v,
          onSelectionChanged: set,
          segments: const [
            SketchSegment(value: 'week', label: 'Week'),
            SketchSegment(value: 'month', label: 'Month'),
            SketchSegment(value: 'year', label: 'Year'),
          ],
        ),
      ),
    ),
    _row(
      'Chip',
      (_) => _Live<bool>(
        true,
        (context, v, set) => SketchChip(
          label: const Text('Unread'),
          selected: v,
          onSelected: set,
        ),
      ),
    ),
    _row(
      'Rating',
      (_) => _Live<double>(
        4,
        (context, v, set) => SketchRating(
          value: v,
          onChanged: set,
          semanticLabel: 'Your rating',
        ),
      ),
    ),
    _row(
      'FileUpload',
      (_) => const SketchFileUpload(
        onPressed: _none,
        labelText: 'Cover',
        message: Text('Attach a file to this entry'),
        buttonLabel: Text('Choose a file'),
        files: ['middlemarch.jpg'],
      ),
    ),
    _row(
      'DatePicker',
      (_) => _Live<DateTime?>(
        DateTime(2026, 11, 23),
        (context, v, set) => SketchDatePicker(
          labelText: 'Started on',
          value: v,
          firstDate: _first,
          lastDate: _last,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'DateRangePicker',
      (_) => _Live<SketchDateRange?>(
        null,
        (context, v, set) => SketchDateRangePicker(
          labelText: 'Away',
          hintText: 'Choose the days',
          value: v,
          firstDate: _first,
          lastDate: _last,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'TimePicker',
      (_) => _Live<SketchTime?>(
        const SketchTime(hour: 20, minute: 30),
        (context, v, set) => SketchTimeField(
          labelText: 'Remind me at',
          value: v,
          onChanged: set,
        ),
      ),
    ),
    _row(
      'Calendar',
      (_) => _Live<DateTime>(
        DateTime(2026, 11, 23),
        (context, v, set) => SketchCalendar(
          firstDate: _first,
          lastDate: _last,
          selectedDate: v,
          currentDate: DateTime(2026, 11, 28),
          onDateChanged: set,
        ),
      ),
    ),
    _row(
      'WheelPicker',
      (_) => _Live<List<int>>(
        const [20, 30],
        (context, v, set) => SizedBox(
          height: 220,
          child: SketchWheelPicker(
            semanticLabel: 'Reminder',
            selection: v,
            onChanged: set,
            columns: [
              SketchWheelColumn(
                itemCount: 24,
                itemLabel: (i) => i.toString().padLeft(2, '0'),
                semanticLabel: 'Hour',
              ),
              SketchWheelColumn(
                itemCount: 60,
                itemLabel: (i) => i.toString().padLeft(2, '0'),
                semanticLabel: 'Minute',
              ),
            ],
          ),
        ),
      ),
    ),
    _row(
      'ColorPicker',
      (_) => _Live<Color>(
        const Color(0xFF2F5BD3),
        (context, v, set) => SketchColorPicker(value: v, onChanged: set),
      ),
    ),
    _row(
      'FormField',
      (_) => const SketchField(
        labelText: 'Pages',
        helperText: 'As printed',
        errorText: 'Write a number',
        child: SketchTextField(hintText: '880'),
      ),
    ),

    // Navigation.
    _row(
      'AppBar',
      (_) => const SketchAppBar(
        title: Text('Middlemarch'),
        onBack: _none,
        actions: [
          SketchIconButton(
            icon: SketchIcon(LucideIcons.share2),
            semanticLabel: 'Share',
            onPressed: _none,
          ),
        ],
      ),
    ),
    _row(
      'NavigationBar',
      (_) => _Live<int>(
        0,
        (context, i, set) => SketchNavigationBar(
          destinations: _places,
          selectedIndex: i,
          onDestinationSelected: set,
        ),
      ),
    ),
    _row(
      'NavigationRail',
      (_) => SizedBox(
        height: 320,
        child: _Live<int>(
          0,
          (context, i, set) => SketchNavigationRail(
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
        height: 320,
        child: _Live<int>(
          0,
          (context, i, set) => SketchSideNavigation(
            destinations: _places,
            selectedIndex: i,
            onDestinationSelected: set,
            header: const Text('Sketch'),
          ),
        ),
      ),
    ),
    _row(
      'TabBar',
      (_) => _Live<String>(
        'reading',
        (context, v, set) => SketchTabBar<String>(
          value: v,
          onChanged: set,
          tabs: const [
            SketchSegment(value: 'reading', label: 'Reading'),
            SketchSegment(value: 'finished', label: 'Finished'),
            SketchSegment(value: 'wishlist', label: 'Wishlist'),
          ],
        ),
      ),
    ),
    _row(
      'Breadcrumb',
      (_) => const SketchBreadcrumb(
        crumbs: [
          SketchCrumb(label: 'Library', onPressed: _none),
          SketchCrumb(label: 'Fiction', onPressed: _none),
          SketchCrumb(label: 'Middlemarch'),
        ],
      ),
    ),
    _row(
      'Pagination',
      (_) => _Live<int>(
        3,
        (context, p, set) =>
            SketchPagination(page: p, pageCount: 12, onPageChanged: set),
      ),
    ),
    _row(
      'StepProgress',
      (_) => const SketchStepProgress(
        steps: [Text('Book'), Text('Pace'), Text('Reminders')],
        currentStep: 1,
      ),
    ),
    _row(
      'PageDots',
      (_) => _Live<int>(
        0,
        (context, p, set) =>
            SketchPageDots(pageCount: 4, page: p, onPageChanged: set),
      ),
    ),
    _row(
      'MenuBar',
      (_) => const SketchMenuBar(
        menus: [
          SketchMenuBarMenu(
            label: 'Book',
            items: [
              SketchMenuItem(
                label: 'New book',
                shortcut: '⌘N',
                onPressed: _none,
              ),
              SketchMenuItem(label: 'Shelve', onPressed: _none),
            ],
          ),
          SketchMenuBarMenu(
            label: 'View',
            items: [SketchMenuItem(label: 'By author', onPressed: _none)],
          ),
        ],
      ),
    ),
    _row(
      'Command',
      (_) => const SizedBox(
        height: 320,
        child: SketchCommandPalette(
          commands: [
            SketchCommand(
              label: 'New book',
              group: 'Books',
              icon: SketchIcon(LucideIcons.plus),
              shortcut: '⌘N',
              onPressed: _none,
            ),
            SketchCommand(label: 'Shelve', group: 'Books', onPressed: _none),
            SketchCommand(
              label: 'Settings',
              group: 'Go to',
              icon: SketchIcon(LucideIcons.settings),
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
          (context, i, set) => SketchScaffold(
            destinations: _places,
            selectedIndex: i,
            onDestinationSelected: set,
            body: Center(child: Text(_places[i].label)),
          ),
        ),
      ),
    ),

    // Containers.
    _row(
      'Card',
      (_) => const SketchCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('Middlemarch'), Text('George Eliot, 1871')],
        ),
      ),
    ),
    _row(
      'ListTile',
      (_) => const SketchListTile(
        title: Text('Middlemarch'),
        subtitle: Text('George Eliot'),
        value: '62%',
        onTap: _none,
      ),
    ),
    _row(
      'ListSection',
      (_) => const SketchListGroup(
        children: [
          SketchListTile(
            title: Text('Middlemarch'),
            value: '62%',
            onTap: _none,
          ),
          SketchListTile(title: Text('Beloved'), value: '18%', onTap: _none),
          SketchListTile(
            title: Text('Persuasion'),
            value: 'Done',
            onTap: _none,
          ),
        ],
      ),
    ),
    _row(
      'SectionHeader',
      (_) => const SketchSectionHeader(
        Text('Reading now'),
        trailing: SketchButton.text(onPressed: _none, child: Text('See all')),
      ),
    ),
    _row(
      'Disclosure',
      (_) => const SketchDisclosure(
        title: Text('About this edition'),
        child: Text('First published in eight parts, 1871 to 1872.'),
      ),
    ),
    _row(
      'Table',
      (_) => const SketchTable(
        columns: [
          SketchTableColumn('Book', flex: 2),
          SketchTableColumn('Pages', numeric: true),
        ],
        rows: [
          ['Middlemarch', '880'],
          ['Beloved', '324'],
        ],
      ),
    ),
    _row('DataTable', (_) => const _DataTableSpecimen()),
    _row('Divider', (_) => const SketchDivider()),
    _row('ScrollArea', (_) => const _ScrollSpecimen()),
    _row(
      'Resizable',
      (_) => const SizedBox(
        height: 200,
        child: SketchSplitView(
          first: Center(child: Text('Shelves')),
          second: Center(child: Text('Book')),
        ),
      ),
    ),
    _row(
      'CarouselView',
      (_) => SketchCarousel(
        itemCount: 3,
        semanticLabel: 'New this week',
        itemBuilder: (context, i) =>
            Center(child: Text(['Middlemarch', 'Beloved', 'Persuasion'][i])),
      ),
    ),
    _row(
      'ReorderableListView',
      (_) => _Live<List<String>>(
        const ['Middlemarch', 'Beloved', 'Persuasion'],
        (context, items, set) => SketchReorderableList<String>(
          items: items,
          labelOf: (t) => t,
          itemBuilder: (context, t) => Text(t),
          onReorder: (from, to) {
            final next = [...items];
            final moved = next.removeAt(from);
            next.insert(to > from ? to - 1 : to, moved);
            set(next);
          },
        ),
      ),
    ),
    _row(
      'SwipeActions',
      (_) => const SketchSwipeRow(
        endActions: [
          SketchSwipeAction(
            label: 'Archive',
            icon: SketchIcon(LucideIcons.archive),
            onPressed: _none,
          ),
          SketchSwipeAction(
            label: 'Remove',
            icon: SketchIcon(LucideIcons.trash2),
            onPressed: _none,
            isDestructiveAction: true,
          ),
        ],
        child: SketchListTile(
          title: Text('Middlemarch'),
          subtitle: Text('Swipe for more'),
        ),
      ),
    ),
    _row(
      'RefreshIndicator',
      (_) => SizedBox(
        height: 200,
        child: SketchPullToRefresh(
          onRefresh: () =>
              Future<void>.delayed(const Duration(milliseconds: 600)),
          child: ListView(
            children: const [
              SketchListTile(title: Text('Middlemarch')),
              SketchListTile(title: Text('Beloved')),
            ],
          ),
        ),
      ),
    ),
    _row('TreeView', (_) => const _TreeSpecimen()),
    _row(
      'Timeline',
      // Each day as a date field writes it, in the app's locale.
      (context) {
        final day = RawWidgetsLocalizations.of(context).formatMediumDate;
        return SketchTimeline(
          entries: [
            SketchTimelineEntry(
              title: 'Started Middlemarch',
              time: day(DateTime(2026, 11, 2)),
            ),
            SketchTimelineEntry(
              title: 'Finished book one',
              time: day(DateTime(2026, 11, 14)),
            ),
            SketchTimelineEntry(
              title: 'Finish',
              time: day(DateTime(2026, 12, 20)),
              done: false,
            ),
          ],
        );
      },
    ),
    _row('Avatar', (_) => const SketchAvatar(name: 'Mary Ann Evans')),
    _row(
      'AvatarGroup',
      (_) => const SketchAvatarGroup(
        avatars: [
          SketchAvatar(name: 'Ada Byron'),
          SketchAvatar(name: 'Grace Hopper'),
          SketchAvatar(name: 'Mary Shelley'),
          SketchAvatar(name: 'Jane Austen'),
          SketchAvatar(name: 'Toni Morrison'),
          SketchAvatar(name: 'Zadie Smith'),
        ],
      ),
    ),
    _row(
      'Badge',
      (_) => const SketchBadge(
        count: 3,
        semanticLabel: '3 new notes',
        child: SketchIcon(LucideIcons.bell),
      ),
    ),
    _row(
      'Tag',
      (_) => const SketchTag(label: Text('Reading'), tone: SketchTone.info),
    ),
    _row(
      'Media',
      (_) => SketchMedia(
        image: MemoryImage(_pixel),
        semanticLabel: 'A plain blue cover',
        aspectRatio: 3 / 2,
      ),
    ),
    _row(
      'EmptyState',
      (_) => const SketchStatusView(
        status: SketchStatus.empty,
        title: Text('No books yet'),
        message: Text('Add the first one to start a shelf.'),
        actions: [
          SketchButton.primary(onPressed: _none, child: Text('Add book')),
        ],
      ),
    ),
    _row(
      'DescriptionList',
      (_) => const SketchDescriptionList(
        entries: [
          SketchDescription('Author', 'George Eliot'),
          SketchDescription('Published', '1871'),
          SketchDescription('Pages', '880'),
        ],
      ),
    ),

    // Overlays.
    _row(
      'Dialog',
      (context) => SketchButton(
        onPressed: () => showSketchDialog<void>(
          context: context,
          builder: (context) => SketchDialog(
            title: const Text('Remove this book?'),
            content: const Text('Its notes go with it.'),
            actions: [
              SketchButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Keep'),
              ),
              SketchButton.primary(
                isDestructiveAction: true,
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Remove'),
              ),
            ],
          ),
        ),
        child: const Text('Remove…'),
      ),
    ),
    _row(
      'BottomSheet',
      (context) => SketchButton(
        onPressed: () => showSketchBottomSheet<void>(
          context: context,
          title: const Text('Sort by'),
          builder: (context) => const Text('Author, title or date added'),
        ),
        child: const Text('Sort…'),
      ),
    ),
    _row(
      'Sheet',
      (context) => SketchButton(
        onPressed: () => showSketchSideSheet<void>(
          context: context,
          title: const Text('Filters'),
          builder: (context) => const Text('Every shelf'),
        ),
        child: const Text('Filters…'),
      ),
    ),
    _row(
      'ActionSheet',
      (context) => SketchButton(
        onPressed: () => showSketchActionSheet<String>(
          context: context,
          title: const Text('Middlemarch'),
          actions: const [
            SketchSheetAction(label: 'Move to shelf', value: 'move'),
            SketchSheetAction(
              label: 'Remove',
              value: 'remove',
              isDestructiveAction: true,
            ),
          ],
        ),
        child: const Text('More…'),
      ),
    ),
    _row(
      'Popover',
      (_) => SketchPopover(
        semanticLabel: 'About the book',
        builder: (context, toggle, open) =>
            SketchButton(onPressed: toggle, child: const Text('About')),
        content: (context, close) => const Text('George Eliot, 1871'),
      ),
    ),
    _row(
      'HoverCard',
      (_) => SketchHoverCard(
        content: (context) => const Text('George Eliot (1819–1880), novelist.'),
        child: const SketchLink(Text('George Eliot'), onPressed: _none),
      ),
    ),
    _row(
      'Tooltip',
      (_) => const SketchTooltip(
        message: 'Edit',
        child: SketchIconButton(
          icon: SketchIcon(LucideIcons.pencil),
          semanticLabel: 'Edit',
          onPressed: _none,
        ),
      ),
    ),
    _row(
      'Menu',
      (_) => SketchMenu(
        semanticLabel: 'Book actions',
        items: const [
          SketchMenuItem(
            label: 'Shelve',
            icon: SketchIcon(LucideIcons.bookMarked),
            onPressed: _none,
          ),
          SketchMenuItem(
            label: 'Remove',
            icon: SketchIcon(LucideIcons.trash2),
            isDestructiveAction: true,
            onPressed: _none,
          ),
        ],
        builder: (context, toggle, open) => SketchIconButton(
          icon: const SketchIcon(LucideIcons.ellipsis),
          semanticLabel: 'More',
          onPressed: toggle,
        ),
      ),
    ),
    _row(
      'SnackBar',
      (context) => SketchButton(
        onPressed: () => showSketchToast(
          context,
          'Shelved Middlemarch',
          actionLabel: 'Undo',
          onAction: _none,
        ),
        child: const Text('Shelve'),
      ),
    ),

    // Feedback.
    _row(
      'Banner',
      (_) => const SketchBanner(
        title: Text('Sync is paused'),
        message: Text('Changes stay on this device.'),
        tone: SketchTone.warning,
      ),
    ),
    _row(
      'LinearProgressIndicator',
      (_) => const SketchProgressBar(value: 0.62, semanticLabel: 'Middlemarch'),
    ),
    _row(
      'CircularProgressIndicator',
      (_) => const Wrap(
        spacing: 24,
        children: [SketchSpinner(), SketchSpinner(value: 0.4)],
      ),
    ),
    _row(
      'Skeleton',
      (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SketchSkeleton(width: 40, height: 40, round: true),
          SizedBox(height: 8),
          SketchSkeleton(width: 180),
          SizedBox(height: 6),
          SketchSkeleton(width: 120),
        ],
      ),
    ),
    _row(
      'StatusView',
      (_) => const SketchStatusView(
        status: SketchStatus.error,
        title: Text("Couldn't sync"),
        message: Text('Check the connection and try again.'),
        actions: [SketchButton(onPressed: _none, child: Text('Try again'))],
      ),
    ),
    _row(
      'Meter',
      (_) => const SketchMeter(value: 0.62, label: Text('Shelf space')),
    ),

    // Charts.
    _row(
      'LineChart',
      (_) =>
          const SketchLineChart(semanticLabel: 'Pages a day', series: _pages),
    ),
    _row(
      'BarChart',
      (_) => const SketchBarChart(
        semanticLabel: 'Books finished',
        categories: ['Sep', 'Oct', 'Nov'],
        series: [
          SketchChartSeries(
            label: 'Books',
            points: [
              SketchChartPoint(0, 3),
              SketchChartPoint(1, 5),
              SketchChartPoint(2, 4),
            ],
          ),
        ],
      ),
    ),
    _row(
      'AreaChart',
      (_) =>
          const SketchAreaChart(semanticLabel: 'Pages a day', series: _pages),
    ),
    _row(
      'PieChart',
      (_) => const SketchPieChart(
        semanticLabel: 'Books by genre',
        centerLabel: Text('24'),
        centerCaption: Text('books'),
        slices: [
          SketchPieSlice(label: 'Novels', value: 14),
          SketchPieSlice(label: 'Poetry', value: 6),
          SketchPieSlice(label: 'Essays', value: 4),
        ],
      ),
    ),
    _row(
      'Sparkline',
      (_) => const SketchSparkline(
        width: 160,
        values: [12, 30, 18, 26, 40],
        semanticLabel: 'Pages this week',
      ),
    ),
  ],
);

// A one-pixel blue PNG, so the media specimen needs no asset.
final _pixel = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0xDA,
  0x63,
  0x64,
  0x60,
  0xF8,
  0x5F,
  0x0F,
  0x00,
  0x02,
  0x87,
  0x01,
  0x80,
  0xEB,
  0x47,
  0xBA,
  0x92,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

class _Book {
  const _Book(this.title, this.author, this.pages);

  final String title;
  final String author;
  final int pages;
}

class _DataTableSpecimen extends StatefulWidget {
  const _DataTableSpecimen();

  @override
  State<_DataTableSpecimen> createState() => _DataTableSpecimenState();
}

class _DataTableSpecimenState extends State<_DataTableSpecimen> {
  final _books = SketchTableController<_Book>(
    rows: const [
      _Book('Middlemarch', 'George Eliot', 880),
      _Book('Beloved', 'Toni Morrison', 324),
      _Book('Persuasion', 'Jane Austen', 249),
    ],
    columns: [
      SketchDataColumn<_Book>(
        id: 'title',
        label: 'Title',
        sortKey: (b) => b.title,
        flex: 2,
      ),
      SketchDataColumn<_Book>(
        id: 'author',
        label: 'Author',
        sortKey: (b) => b.author,
        flex: 2,
      ),
      SketchDataColumn<_Book>(
        id: 'pages',
        label: 'Pages',
        sortKey: (b) => b.pages,
        numeric: true,
      ),
    ],
  );

  @override
  void dispose() {
    _books.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SketchDataTable<_Book>(
    controller: _books,
    cell: (b, column) => switch (column) {
      'title' => b.title,
      'author' => b.author,
      _ => '${b.pages}',
    },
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
    child: SketchScrollArea(
      controller: _scroll,
      semanticLabel: 'Notes',
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.all(12),
        children: [for (var i = 1; i <= 20; i++) Text('Note $i')],
      ),
    ),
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
    _Shelf('Fiction', [_Shelf('Middlemarch'), _Shelf('Beloved')]),
    _Shelf('Poetry', [_Shelf('Ariel')]),
  ];

  final _tree = SketchTreeController<_Shelf>(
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
  Widget build(BuildContext context) => SketchTree<_Shelf>(
    controller: _tree,
    labelOf: (s) => s.name,
    semanticLabel: 'Shelves',
  );
}
