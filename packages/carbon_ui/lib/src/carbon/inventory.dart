/// Live specimens of the Carbon parts in [RawInventoryRow.all]: each one
/// answers to its keys, pointer and screen reader as it will in an app.
library;

import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/widgets.dart';
import 'package:ui_core/inventory.dart';
import 'package:ui_core/ui_core.dart';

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
  CarbonDestination(icon: CarbonIcon(CarbonIcons.book), label: 'Reading'),
  CarbonDestination(icon: CarbonIcon(CarbonIcons.notebook), label: 'Notes'),
  CarbonDestination(icon: CarbonIcon(CarbonIcons.settings), label: 'Settings'),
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

/// Carbon's answer to ui_core's shared inventory: every component the looks
/// share, with a live specimen in Carbon or its reason for being absent.
/// `RawInventoryGallery(inventory: CarbonInventory.registry)` shows them.
///
/// {@category Theme}
abstract final class CarbonInventory {
  /// Every inventory row: a live Carbon specimen, or the reason Carbon
  /// leaves the row out. [RawInventory.verify] checks it answers them all.
  static final RawInventory registry = _registry();
}

const _pages = [
  CarbonChartSeries(
    label: 'Pages',
    points: [
      CarbonChartPoint(0, 12),
      CarbonChartPoint(1, 30),
      CarbonChartPoint(2, 18),
      CarbonChartPoint(3, 26),
      CarbonChartPoint(4, 40),
    ],
  ),
];

RawInventory _registry() => RawInventory(
  look: 'Carbon',
  entries: [
    // Actions.
    _row(
      'Button',
      (_) => const Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          CarbonButton.primary(onPressed: _none, child: Text('Add book')),
          CarbonButton(onPressed: _none, child: Text('Shelve')),
          CarbonButton.text(onPressed: _none, child: Text('Later')),
          CarbonButton(
            onPressed: _none,
            isDestructiveAction: true,
            child: Text('Remove'),
          ),
        ],
      ),
    ),
    _row(
      'IconButton',
      (_) => const CarbonIconButton(
        icon: CarbonIcon(CarbonIcons.edit),
        semanticLabel: 'Edit',
        onPressed: _none,
      ),
    ),
    const RawInventoryEntry.absent(
      'FloatingActionButton',
      "Carbon keeps a screen's one main action on the page, as the primary "
          'button (CarbonButton.primary, inked in the accent) or in the app '
          "bar; a disc floating over the content would sit off the page's "
          'paper',
    ),
    _row(
      'ButtonGroup',
      (_) => const CarbonButtonGroup(
        items: [
          CarbonButtonGroupItem(label: 'Bold', onPressed: _none),
          CarbonButtonGroupItem(label: 'Italic', onPressed: _none),
          CarbonButtonGroupItem(label: 'Quote', onPressed: _none),
        ],
      ),
    ),
    _row(
      'ToggleGroup',
      (_) => _Live<Set<String>>(
        const {'bold'},
        (context, on, set) => CarbonSegmentedButton<String>(
          semanticLabel: 'Style',
          multiSelectionEnabled: true,
          emptySelectionAllowed: true,
          expand: false,
          selected: on,
          onSelectionChanged: set,
          segments: const [
            CarbonSegment(value: 'bold', label: 'Bold'),
            CarbonSegment(value: 'italic', label: 'Italic'),
            CarbonSegment(value: 'mark', label: 'Mark'),
          ],
        ),
      ),
    ),
    _row(
      'SplitButton',
      (_) => const CarbonSplitButton.primary(
        label: Text('Save'),
        onPressed: _none,
        actions: [
          CarbonSplitAction(label: 'Save a copy', onPressed: _none),
          CarbonSplitAction(label: 'Save as a draft', onPressed: _none),
        ],
      ),
    ),
    _row(
      'Link',
      (_) => const CarbonLink(Text('Read the first chapter'), onPressed: _none),
    ),
    _row(
      'Kbd',
      (_) => const Wrap(
        spacing: 6,
        children: [CarbonKbd(Text('⌘')), CarbonKbd(Text('K'))],
      ),
    ),

    // Entry.
    _row(
      'TextField',
      (_) => const CarbonTextField(
        labelText: 'Title',
        hintText: 'Middlemarch',
        helperText: 'As it is on the cover',
      ),
    ),
    _row(
      'TextArea',
      (_) => const CarbonTextField(
        labelText: 'Note',
        hintText: 'What stayed with you',
        maxLines: 4,
        minLines: 3,
      ),
    ),
    _row(
      'SearchField',
      (_) => const CarbonSearchField(hintText: 'Search books'),
    ),
    _row(
      'PasswordField',
      (_) => const CarbonPasswordField(labelText: 'Password'),
    ),
    _row(
      'InputGroup',
      (_) => const CarbonInputGroup(
        labelText: 'Website',
        prefixText: 'https://',
        suffixText: '.com',
      ),
    ),
    _row('InputOtp', (_) => const CarbonOtpField()),
    _row(
      'NumberField',
      (_) => _Live<double?>(
        20,
        (context, v, set) => CarbonNumberField(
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
        (context, v, set) => CarbonSelect<String>(
          labelText: 'Sort by',
          value: v,
          onChanged: set,
          items: const [
            CarbonSelectItem(value: 'author', label: 'Author'),
            CarbonSelectItem(value: 'title', label: 'Title'),
            CarbonSelectItem(value: 'added', label: 'Date added'),
          ],
        ),
      ),
    ),
    _row(
      'Combobox',
      (_) => const CarbonCombobox<String>(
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
        (context, v, set) => CarbonTagInput<String>(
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
        (context, v, set) => CarbonCheckbox(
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
        (context, v, set) => CarbonRadioGroup<String>(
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
            CarbonSwitch(value: v, onChanged: set, semanticLabel: 'Reminders'),
      ),
    ),
    _row(
      'Slider',
      (_) => _Live<double>(
        20,
        (context, v, set) => CarbonSlider(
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
      (_) => _Live<CarbonRangeValues>(
        const CarbonRangeValues(20, 45),
        (context, v, set) =>
            CarbonRangeSlider(values: v, min: 5, max: 60, onChanged: set),
      ),
    ),
    _row(
      'SegmentedButton',
      (_) => _Live<Set<String>>(
        const {'week'},
        (context, v, set) => CarbonSegmentedButton<String>(
          semanticLabel: 'Range',
          selected: v,
          onSelectionChanged: set,
          segments: const [
            CarbonSegment(value: 'week', label: 'Week'),
            CarbonSegment(value: 'month', label: 'Month'),
            CarbonSegment(value: 'year', label: 'Year'),
          ],
        ),
      ),
    ),
    _row(
      'Chip',
      (_) => _Live<bool>(
        true,
        (context, v, set) => CarbonChip(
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
        (context, v, set) => CarbonRating(
          value: v,
          onChanged: set,
          semanticLabel: 'Your rating',
        ),
      ),
    ),
    _row(
      'FileUpload',
      (_) => const CarbonFileUpload(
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
        (context, v, set) => CarbonDatePicker(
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
      (_) => _Live<CarbonDateRange?>(
        null,
        (context, v, set) => CarbonDateRangePicker(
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
      (_) => _Live<CarbonTime?>(
        const CarbonTime(hour: 20, minute: 30),
        (context, v, set) => CarbonTimeField(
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
        (context, v, set) => CarbonCalendar(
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
          child: CarbonWheelPicker(
            semanticLabel: 'Reminder',
            selection: v,
            onChanged: set,
            columns: [
              CarbonWheelColumn(
                itemCount: 24,
                itemLabel: (i) => i.toString().padLeft(2, '0'),
                semanticLabel: 'Hour',
              ),
              CarbonWheelColumn(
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
        (context, v, set) => CarbonColorPicker(value: v, onChanged: set),
      ),
    ),
    _row(
      'FormField',
      (_) => const CarbonField(
        labelText: 'Pages',
        helperText: 'As printed',
        errorText: 'Write a number',
        child: CarbonTextField(hintText: '880'),
      ),
    ),

    // Navigation.
    _row(
      'AppBar',
      (_) => const CarbonAppBar(
        title: Text('Middlemarch'),
        onBack: _none,
        actions: [
          CarbonIconButton(
            icon: CarbonIcon(CarbonIcons.share),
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
        (context, i, set) => CarbonNavigationBar(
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
          (context, i, set) => CarbonNavigationRail(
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
          (context, i, set) => CarbonSideNavigation(
            destinations: _places,
            selectedIndex: i,
            onDestinationSelected: set,
            header: const Text('Carbon'),
          ),
        ),
      ),
    ),
    _row(
      'TabBar',
      (_) => _Live<String>(
        'reading',
        (context, v, set) => CarbonTabBar<String>(
          value: v,
          onChanged: set,
          tabs: const [
            CarbonSegment(value: 'reading', label: 'Reading'),
            CarbonSegment(value: 'finished', label: 'Finished'),
            CarbonSegment(value: 'wishlist', label: 'Wishlist'),
          ],
        ),
      ),
    ),
    _row(
      'Breadcrumb',
      (_) => const CarbonBreadcrumb(
        crumbs: [
          CarbonCrumb(label: 'Library', onPressed: _none),
          CarbonCrumb(label: 'Fiction', onPressed: _none),
          CarbonCrumb(label: 'Middlemarch'),
        ],
      ),
    ),
    _row(
      'Pagination',
      (_) => _Live<int>(
        3,
        (context, p, set) =>
            CarbonPagination(page: p, pageCount: 12, onPageChanged: set),
      ),
    ),
    _row(
      'StepProgress',
      (_) => const CarbonStepProgress(
        steps: [Text('Book'), Text('Pace'), Text('Reminders')],
        currentStep: 1,
      ),
    ),
    _row(
      'PageDots',
      (_) => _Live<int>(
        0,
        (context, p, set) =>
            CarbonPageDots(pageCount: 4, page: p, onPageChanged: set),
      ),
    ),
    _row(
      'MenuBar',
      (_) => const CarbonMenuBar(
        menus: [
          CarbonMenuBarMenu(
            label: 'Book',
            items: [
              CarbonMenuItem(
                label: 'New book',
                shortcut: '⌘N',
                onPressed: _none,
              ),
              CarbonMenuItem(label: 'Shelve', onPressed: _none),
            ],
          ),
          CarbonMenuBarMenu(
            label: 'View',
            items: [CarbonMenuItem(label: 'By author', onPressed: _none)],
          ),
        ],
      ),
    ),
    _row(
      'Command',
      (_) => const SizedBox(
        height: 320,
        child: CarbonCommandPalette(
          commands: [
            CarbonCommand(
              label: 'New book',
              group: 'Books',
              icon: CarbonIcon(CarbonIcons.add),
              shortcut: '⌘N',
              onPressed: _none,
            ),
            CarbonCommand(label: 'Shelve', group: 'Books', onPressed: _none),
            CarbonCommand(
              label: 'Settings',
              group: 'Go to',
              icon: CarbonIcon(CarbonIcons.settings),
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
          (context, i, set) => CarbonScaffold(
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
      (_) => const CarbonCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('Middlemarch'), Text('George Eliot, 1871')],
        ),
      ),
    ),
    _row(
      'ListTile',
      (_) => const CarbonListTile(
        title: Text('Middlemarch'),
        subtitle: Text('George Eliot'),
        value: '62%',
        onTap: _none,
      ),
    ),
    _row(
      'ListSection',
      (_) => const CarbonListGroup(
        children: [
          CarbonListTile(
            title: Text('Middlemarch'),
            value: '62%',
            onTap: _none,
          ),
          CarbonListTile(title: Text('Beloved'), value: '18%', onTap: _none),
          CarbonListTile(
            title: Text('Persuasion'),
            value: 'Done',
            onTap: _none,
          ),
        ],
      ),
    ),
    _row(
      'SectionHeader',
      (_) => const CarbonSectionHeader(
        Text('Reading now'),
        trailing: CarbonButton.text(onPressed: _none, child: Text('See all')),
      ),
    ),
    _row(
      'Disclosure',
      (_) => const CarbonDisclosure(
        title: Text('About this edition'),
        child: Text('First published in eight parts, 1871 to 1872.'),
      ),
    ),
    _row(
      'Table',
      (_) => const CarbonTable(
        columns: [
          CarbonTableColumn('Book', flex: 2),
          CarbonTableColumn('Pages', numeric: true),
        ],
        rows: [
          ['Middlemarch', '880'],
          ['Beloved', '324'],
        ],
      ),
    ),
    _row('DataTable', (_) => const _DataTableSpecimen()),
    _row('Divider', (_) => const CarbonDivider()),
    _row('ScrollArea', (_) => const _ScrollSpecimen()),
    _row(
      'Resizable',
      (_) => const SizedBox(
        height: 200,
        child: CarbonSplitView(
          first: Center(child: Text('Shelves')),
          second: Center(child: Text('Book')),
        ),
      ),
    ),
    _row(
      'CarouselView',
      (_) => CarbonCarousel(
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
        (context, items, set) => CarbonReorderableList<String>(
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
      (_) => const CarbonSwipeRow(
        endActions: [
          CarbonSwipeAction(
            label: 'Archive',
            icon: CarbonIcon(CarbonIcons.archive),
            onPressed: _none,
          ),
          CarbonSwipeAction(
            label: 'Remove',
            icon: CarbonIcon(CarbonIcons.trashCan),
            onPressed: _none,
            isDestructiveAction: true,
          ),
        ],
        child: CarbonListTile(
          title: Text('Middlemarch'),
          subtitle: Text('Swipe for more'),
        ),
      ),
    ),
    _row(
      'RefreshIndicator',
      (_) => SizedBox(
        height: 200,
        child: CarbonPullToRefresh(
          onRefresh: () =>
              Future<void>.delayed(const Duration(milliseconds: 600)),
          child: ListView(
            children: const [
              CarbonListTile(title: Text('Middlemarch')),
              CarbonListTile(title: Text('Beloved')),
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
        return CarbonTimeline(
          entries: [
            CarbonTimelineEntry(
              title: 'Started Middlemarch',
              time: day(DateTime(2026, 11, 2)),
            ),
            CarbonTimelineEntry(
              title: 'Finished book one',
              time: day(DateTime(2026, 11, 14)),
            ),
            CarbonTimelineEntry(
              title: 'Finish',
              time: day(DateTime(2026, 12, 20)),
              done: false,
            ),
          ],
        );
      },
    ),
    _row('Avatar', (_) => const CarbonAvatar(name: 'Mary Ann Evans')),
    _row(
      'AvatarGroup',
      (_) => const CarbonAvatarGroup(
        avatars: [
          CarbonAvatar(name: 'Ada Byron'),
          CarbonAvatar(name: 'Grace Hopper'),
          CarbonAvatar(name: 'Mary Shelley'),
          CarbonAvatar(name: 'Jane Austen'),
          CarbonAvatar(name: 'Toni Morrison'),
          CarbonAvatar(name: 'Zadie Smith'),
        ],
      ),
    ),
    _row(
      'Badge',
      (_) => const CarbonBadge(
        count: 3,
        semanticLabel: '3 new notes',
        child: CarbonIcon(CarbonIcons.notification),
      ),
    ),
    _row(
      'Tag',
      (_) => const CarbonTag(label: Text('Reading'), tone: CarbonTone.info),
    ),
    _row(
      'Media',
      (_) => CarbonMedia(
        image: MemoryImage(_pixel),
        semanticLabel: 'A plain blue cover',
        aspectRatio: 3 / 2,
      ),
    ),
    _row(
      'EmptyState',
      (_) => const CarbonStatusView(
        status: CarbonStatus.empty,
        title: Text('No books yet'),
        message: Text('Add the first one to start a shelf.'),
        actions: [
          CarbonButton.primary(onPressed: _none, child: Text('Add book')),
        ],
      ),
    ),
    _row(
      'DescriptionList',
      (_) => const CarbonDescriptionList(
        entries: [
          CarbonDescription('Author', 'George Eliot'),
          CarbonDescription('Published', '1871'),
          CarbonDescription('Pages', '880'),
        ],
      ),
    ),

    // Overlays.
    _row(
      'Dialog',
      (context) => CarbonButton(
        onPressed: () => showCarbonDialog<void>(
          context: context,
          builder: (context) => CarbonDialog(
            title: const Text('Remove this book?'),
            content: const Text('Its notes go with it.'),
            actions: [
              CarbonButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Keep'),
              ),
              CarbonButton.primary(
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
      (context) => CarbonButton(
        onPressed: () => showCarbonBottomSheet<void>(
          context: context,
          title: const Text('Sort by'),
          builder: (context) => const Text('Author, title or date added'),
        ),
        child: const Text('Sort…'),
      ),
    ),
    _row(
      'Sheet',
      (context) => CarbonButton(
        onPressed: () => showCarbonSideSheet<void>(
          context: context,
          title: const Text('Filters'),
          builder: (context) => const Text('Every shelf'),
        ),
        child: const Text('Filters…'),
      ),
    ),
    _row(
      'ActionSheet',
      (context) => CarbonButton(
        onPressed: () => showCarbonActionSheet<String>(
          context: context,
          title: const Text('Middlemarch'),
          actions: const [
            CarbonSheetAction(label: 'Move to shelf', value: 'move'),
            CarbonSheetAction(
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
      (_) => CarbonPopover(
        semanticLabel: 'About the book',
        builder: (context, toggle, open) =>
            CarbonButton(onPressed: toggle, child: const Text('About')),
        content: (context, close) => const Text('George Eliot, 1871'),
      ),
    ),
    _row(
      'HoverCard',
      (_) => CarbonHoverCard(
        content: (context) => const Text('George Eliot (1819–1880), novelist.'),
        child: const CarbonLink(Text('George Eliot'), onPressed: _none),
      ),
    ),
    _row(
      'Tooltip',
      (_) => const CarbonTooltip(
        message: 'Edit',
        child: CarbonIconButton(
          icon: CarbonIcon(CarbonIcons.edit),
          semanticLabel: 'Edit',
          onPressed: _none,
        ),
      ),
    ),
    _row(
      'Menu',
      (_) => CarbonMenu(
        semanticLabel: 'Book actions',
        items: const [
          CarbonMenuItem(
            label: 'Shelve',
            icon: CarbonIcon(CarbonIcons.bookmarkFilled),
            onPressed: _none,
          ),
          CarbonMenuItem(
            label: 'Remove',
            icon: CarbonIcon(CarbonIcons.trashCan),
            isDestructiveAction: true,
            onPressed: _none,
          ),
        ],
        builder: (context, toggle, open) => CarbonIconButton(
          icon: const CarbonIcon(CarbonIcons.overflowMenuHorizontal),
          semanticLabel: 'More',
          onPressed: toggle,
        ),
      ),
    ),
    _row(
      'SnackBar',
      (context) => CarbonButton(
        onPressed: () => showCarbonToast(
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
      (_) => const CarbonBanner(
        title: Text('Sync is paused'),
        message: Text('Changes stay on this device.'),
        tone: CarbonTone.warning,
      ),
    ),
    _row(
      'LinearProgressIndicator',
      (_) => const CarbonProgressBar(value: 0.62, semanticLabel: 'Middlemarch'),
    ),
    _row(
      'CircularProgressIndicator',
      (_) => const Wrap(
        spacing: 24,
        children: [CarbonSpinner(), CarbonSpinner(value: 0.4)],
      ),
    ),
    _row(
      'Skeleton',
      (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CarbonSkeleton(width: 40, height: 40, round: true),
          SizedBox(height: 8),
          CarbonSkeleton(width: 180),
          SizedBox(height: 6),
          CarbonSkeleton(width: 120),
        ],
      ),
    ),
    _row(
      'StatusView',
      (_) => const CarbonStatusView(
        status: CarbonStatus.error,
        title: Text("Couldn't sync"),
        message: Text('Check the connection and try again.'),
        actions: [CarbonButton(onPressed: _none, child: Text('Try again'))],
      ),
    ),
    _row(
      'Meter',
      (_) => const CarbonMeter(value: 0.62, label: Text('Shelf space')),
    ),

    // Charts.
    _row(
      'LineChart',
      (_) =>
          const CarbonLineChart(semanticLabel: 'Pages a day', series: _pages),
    ),
    _row(
      'BarChart',
      (_) => const CarbonBarChart(
        semanticLabel: 'Books finished',
        categories: ['Sep', 'Oct', 'Nov'],
        series: [
          CarbonChartSeries(
            label: 'Books',
            points: [
              CarbonChartPoint(0, 3),
              CarbonChartPoint(1, 5),
              CarbonChartPoint(2, 4),
            ],
          ),
        ],
      ),
    ),
    _row(
      'AreaChart',
      (_) =>
          const CarbonAreaChart(semanticLabel: 'Pages a day', series: _pages),
    ),
    _row(
      'PieChart',
      (_) => const CarbonPieChart(
        semanticLabel: 'Books by genre',
        centerLabel: Text('24'),
        centerCaption: Text('books'),
        slices: [
          CarbonPieSlice(label: 'Novels', value: 14),
          CarbonPieSlice(label: 'Poetry', value: 6),
          CarbonPieSlice(label: 'Essays', value: 4),
        ],
      ),
    ),
    _row(
      'Sparkline',
      (_) => const CarbonSparkline(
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
  final _books = CarbonTableController<_Book>(
    rows: const [
      _Book('Middlemarch', 'George Eliot', 880),
      _Book('Beloved', 'Toni Morrison', 324),
      _Book('Persuasion', 'Jane Austen', 249),
    ],
    columns: [
      CarbonDataColumn<_Book>(
        id: 'title',
        label: 'Title',
        sortKey: (b) => b.title,
        flex: 2,
      ),
      CarbonDataColumn<_Book>(
        id: 'author',
        label: 'Author',
        sortKey: (b) => b.author,
        flex: 2,
      ),
      CarbonDataColumn<_Book>(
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
  Widget build(BuildContext context) => CarbonDataTable<_Book>(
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
    child: CarbonScrollArea(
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

  final _tree = CarbonTreeController<_Shelf>(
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
  Widget build(BuildContext context) => CarbonTree<_Shelf>(
    controller: _tree,
    labelOf: (s) => s.name,
    semanticLabel: 'Shelves',
  );
}
