/// Cyberdeck's answer to ui_core's 89-row component inventory: 88 live
/// Cyberdeck specimens and 1 deliberately absent row (`FloatingActionButton`).
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_inventory/ui_core_inventory.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'actions.dart';
import 'button.dart';
import 'charts.dart';
import 'choices.dart';
import 'containers.dart';
import 'feedback.dart';
import 'inputs.dart';
import 'lists.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'pickers.dart';
import 'sliders.dart';
import 'text_field.dart';
import 'theme.dart';
import 'wayfinding.dart';

export 'package:ui_core_inventory/ui_core_inventory.dart'
    show RawInventory, RawInventoryEntry, RawInventoryGallery, RawInventoryRow;

/// Cyberdeck's inventory: every row of [RawInventoryRow.all] answered with a
/// live specimen (88 of 89) or an explicit architectural absence (1 of 89).
///
/// ```dart
/// cyberdeckInventory.entries
/// ```
final RawInventory cyberdeckInventory = RawInventory(
  look: 'Cyberdeck',
  entries: [
    // Actions (7 present, 1 deliberately absent)
    RawInventoryEntry.present(
      'Button',
      (context) => CyberdeckButton.primary(
        onPressed: () {},
        child: const Text('Save book'),
      ),
    ),
    RawInventoryEntry.present(
      'IconButton',
      (context) => CyberdeckIconButton(
        icon: cyberdeckGlyph(context, RawGlyph.search),
        semanticLabel: 'Search',
        onPressed: () {},
      ),
    ),
    const RawInventoryEntry.absent(
      'FloatingActionButton',
      'Cyberdeck is a flat, gridded cockpit with no floating shadows over '
          'content; the primary action sits as a filled CyberdeckButton.primary '
          'in the app bar, rail/sidebar header, or screen footer.',
    ),
    RawInventoryEntry.present(
      'ButtonGroup',
      (context) => CyberdeckButtonGroup(
        framed: true,
        children: [
          CyberdeckButton(onPressed: () {}, child: const Text('Filter')),
          CyberdeckButton.primary(onPressed: () {}, child: const Text('Add')),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'ToggleGroup',
      (context) => CyberdeckToggleGroup<String>(
        options: const ['Bold', 'Italic', 'Code'],
        selected: const {'Bold'},
        onSelectionChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'SplitButton',
      (context) => CyberdeckSplitButton(
        label: const Text('Publish'),
        onPressed: () {},
        actions: [
          RawSplitAction(label: 'Save draft', onPressed: () {}),
          RawSplitAction(label: 'Export CSV', onPressed: () {}),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Link',
      (context) =>
          CyberdeckLink(label: const Text('Documentation'), onPressed: () {}),
    ),
    RawInventoryEntry.present(
      'Kbd',
      (context) => const CyberdeckKbd(keys: ['Ctrl', 'K']),
    ),

    // Inputs (26 present)
    RawInventoryEntry.present(
      'TextField',
      (context) =>
          const CyberdeckTextField(labelText: 'Title', hintText: 'Piranesi'),
    ),
    RawInventoryEntry.present(
      'TextArea',
      (context) => const CyberdeckTextField(
        labelText: 'Notes',
        hintText: 'Key passages…',
        minLines: 3,
        maxLines: 4,
      ),
    ),
    RawInventoryEntry.present(
      'SearchField',
      (context) =>
          CyberdeckSearchField(hintText: 'Search books', onChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'PasswordField',
      (context) =>
          CyberdeckPasswordField(labelText: 'Passphrase', onChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'InputGroup',
      (context) => const CyberdeckInputGroup(
        prefix: Text('https://'),
        suffix: Text('.io'),
        hintText: 'shelf',
      ),
    ),
    RawInventoryEntry.present(
      'InputOtp',
      (context) => CyberdeckOtpField(length: 4, onChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'NumberField',
      (context) =>
          CyberdeckNumberField(value: 24, min: 1, max: 100, onChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'Select',
      (context) => CyberdeckSelect<String>(
        labelText: 'Shelf',
        value: 'fiction',
        items: const [
          CyberdeckSelectItem(value: 'fiction', label: Text('Fiction')),
          CyberdeckSelectItem(value: 'nonfiction', label: Text('Non-fiction')),
        ],
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Combobox',
      (context) => CyberdeckCombobox<String>(
        labelText: 'Author',
        options: const ['Ursula K. Le Guin', 'Susanna Clarke', 'George Eliot'],
        onSelected: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'MultiSelect',
      (context) => CyberdeckTagInput<String>(
        values: const ['Sci-fi'],
        options: const ['Sci-fi', 'Classic', 'Essay'],
        hintText: 'Add tag…',
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Checkbox',
      (context) => CyberdeckCheckbox(
        value: true,
        semanticLabel: 'Finished',
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'RadioGroup',
      (context) => CyberdeckRadioGroup<String>(
        options: const ['Night', 'Day'],
        groupValue: 'Night',
        labelOf: (s) => s,
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Switch',
      (context) => CyberdeckSwitch(
        value: true,
        semanticLabel: 'Reminders',
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Slider',
      (context) => CyberdeckSlider(value: 0.65, onChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'RangeSlider',
      (context) => CyberdeckRangeSlider(
        values: const RawRangeValues(0.2, 0.75),
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'SegmentedButton',
      (context) => CyberdeckSegmentedButton<String>(
        segments: const [
          CyberdeckSegment(value: 'full', label: Text('Full')),
          CyberdeckSegment(value: 'quiet', label: Text('Quiet')),
          CyberdeckSegment(value: 'plain', label: Text('Plain')),
        ],
        value: 'full',
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Chip',
      (context) => CyberdeckChip(
        label: const Text('Sci-fi'),
        selected: true,
        onSelected: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Rating',
      (context) => CyberdeckRating(value: 4, onChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'FileUpload',
      (context) => CyberdeckFileUpload(
        title: const Text('Import shelf CSV'),
        subtitle: const Text('CSV, JSON, or EPUB up to 10 MB'),
        buttonLabel: const Text('Choose file'),
        onPick: () {},
      ),
    ),
    RawInventoryEntry.present(
      'DatePicker',
      (context) => CyberdeckDatePicker(
        labelText: 'Date started',
        value: DateTime(2026, 11, 23),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'DateRangePicker',
      (context) => CyberdeckDateRangePicker(
        labelText: 'Reading sprint',
        value: RawDateRange(DateTime(2026, 11, 20), DateTime(2026, 11, 27)),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'TimePicker',
      (context) => CyberdeckTimePicker(
        labelText: 'Daily reminder',
        value: const RawTimeOfDay(hour: 20, minute: 30),
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Calendar',
      (context) => CyberdeckCalendar(
        firstDate: DateTime(2025),
        lastDate: DateTime(2027),
        selectedDate: DateTime(2026, 11, 23),
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'WheelPicker',
      (context) => CyberdeckWheelPicker(
        items: const [Text('12 books'), Text('24 books'), Text('36 books')],
        selectedIndex: 1,
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'ColorPicker',
      (context) => CyberdeckColorPicker(
        value: const Color(0xFFF3EE00),
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'FormField',
      (context) => const CyberdeckFormField(
        labelText: 'Shelf name',
        helperText: 'Visible in the sidebar.',
        child: CyberdeckTextField(hintText: 'Reading list'),
      ),
    ),

    // Navigation (12 present)
    RawInventoryEntry.present(
      'AppBar',
      (context) => const CyberdeckAppBar(
        title: Text('Shelf'),
        readouts: [CyberdeckReadout(label: Text('Books'), value: Text('06'))],
      ),
    ),
    RawInventoryEntry.present(
      'NavigationBar',
      (context) => SizedBox(
        height: 160,
        child: CyberdeckScaffold(
          modeForWidth: (_) => RawNavigationMode.bar,
          destinations: const [
            CyberdeckDestination(
              icon: Icon(LucideIcons.library),
              label: Text('Books'),
            ),
            CyberdeckDestination(
              icon: Icon(LucideIcons.settings),
              label: Text('Settings'),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Center(child: Text('Phone bar')),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'NavigationRail',
      (context) => SizedBox(
        height: 180,
        child: CyberdeckScaffold(
          modeForWidth: (_) => RawNavigationMode.rail,
          destinations: const [
            CyberdeckDestination(
              icon: Icon(LucideIcons.library),
              label: Text('Books'),
            ),
            CyberdeckDestination(
              icon: Icon(LucideIcons.settings),
              label: Text('Settings'),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Center(child: Text('Tablet rail')),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'NavigationDrawer',
      (context) => SizedBox(
        height: 200,
        child: CyberdeckScaffold(
          modeForWidth: (_) => RawNavigationMode.sidebar,
          destinations: const [
            CyberdeckDestination(
              icon: Icon(LucideIcons.library),
              label: Text('Books'),
            ),
            CyberdeckDestination(
              icon: Icon(LucideIcons.settings),
              label: Text('Settings'),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Center(child: Text('Desktop sidebar')),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'TabBar',
      (context) => CyberdeckTabBar(
        tabs: const [Text('All'), Text('Reading'), Text('Finished')],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    ),
    RawInventoryEntry.present(
      'Breadcrumb',
      (context) => CyberdeckBreadcrumb(
        items: [
          CyberdeckBreadcrumbItem(label: const Text('Shelf'), onPressed: () {}),
          const CyberdeckBreadcrumbItem(label: Text('Piranesi')),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Pagination',
      (context) =>
          CyberdeckPagination(page: 2, pageCount: 5, onPageChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'StepProgress',
      (context) => const CyberdeckStepProgress(
        currentStep: 1,
        steps: [
          CyberdeckStep(label: Text('Details')),
          CyberdeckStep(label: Text('Shelf')),
          CyberdeckStep(label: Text('Done')),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'PageDots',
      (context) =>
          CyberdeckPageDots(count: 4, selectedIndex: 1, onChanged: (_) {}),
    ),
    RawInventoryEntry.present(
      'MenuBar',
      (context) => CyberdeckMenuBar(
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [RawMenuEntry(label: 'New book', onPressed: () {})],
          ),
          RawMenuEntry(
            label: 'View',
            children: [RawMenuEntry(label: 'Quiet mode', onPressed: () {})],
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Command',
      (context) => CyberdeckCommandPalette(
        commands: [
          RawCommand(label: 'Add book', shortcut: 'Ctrl+N', onPressed: () {}),
          RawCommand(
            label: 'Open settings',
            shortcut: 'Ctrl+,',
            onPressed: () {},
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Scaffold',
      (context) => SizedBox(
        height: 160,
        child: CyberdeckScaffold(
          destinations: const [
            CyberdeckDestination(
              icon: Icon(LucideIcons.library),
              label: Text('Books'),
            ),
            CyberdeckDestination(
              icon: Icon(LucideIcons.settings),
              label: Text('Settings'),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Center(child: Text('Adaptive scaffold')),
        ),
      ),
    ),

    // Containers (23 present)
    RawInventoryEntry.present(
      'Card',
      (context) =>
          const CyberdeckCard(hero: true, child: Text('17 of 24 books')),
    ),
    RawInventoryEntry.present(
      'ListTile',
      (context) => CyberdeckListTile(
        index: const Text('01'),
        title: const Text('Piranesi'),
        subtitle: const Text('Susanna Clarke'),
        onTap: () {},
      ),
    ),
    RawInventoryEntry.present(
      'ListSection',
      (context) => CyberdeckDataFrame(
        header: const CyberdeckListHeader(
          indexLabel: Text('No.'),
          titleLabel: Text('Title'),
        ),
        children: [
          CyberdeckListTile(
            index: const Text('01'),
            title: const Text('Piranesi'),
            showRule: false,
            onTap: () {},
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'SectionHeader',
      (context) => const CyberdeckSectionHeader(
        index: Text('01'),
        title: Text('Appearance'),
      ),
    ),
    RawInventoryEntry.present(
      'Disclosure',
      (context) => const CyberdeckDisclosure(
        title: Text('Publication details'),
        initiallyExpanded: true,
        child: Text('Bloomsbury · 2020'),
      ),
    ),
    RawInventoryEntry.present(
      'Table',
      (context) => const CyberdeckTable(
        columns: [Text('Title'), Text('Pages')],
        rows: [
          [Text('Piranesi'), Text('272')],
          [Text('Middlemarch'), Text('880')],
        ],
      ),
    ),
    RawInventoryEntry.present('DataTable', (context) => const _DataTableDemo()),
    RawInventoryEntry.present(
      'Divider',
      (context) => const CyberdeckDivider(label: Text('Section break')),
    ),
    RawInventoryEntry.present(
      'ScrollArea',
      (context) => const SizedBox(
        height: 100,
        child: CyberdeckScrollArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Line 01'),
                Text('Line 02'),
                Text('Line 03'),
                Text('Line 04'),
                Text('Line 05'),
              ],
            ),
          ),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'Resizable',
      (context) => const SizedBox(
        height: 100,
        child: CyberdeckSplitView(
          first: Center(child: Text('Index')),
          second: Center(child: Text('Reader')),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'CarouselView',
      (context) => CyberdeckCarousel(
        height: 96,
        itemCount: 3,
        itemBuilder: (context, i) => Center(child: Text('Slide 0${i + 1}')),
      ),
    ),
    RawInventoryEntry.present(
      'ReorderableListView',
      (context) => CyberdeckReorderableList<String>(
        items: const ['Piranesi', 'The Dispossessed'],
        labelOf: (s) => s,
        onReorder: (_, _) {},
      ),
    ),
    RawInventoryEntry.present(
      'SwipeActions',
      (context) => CyberdeckSwipeActions(
        endActions: [RawSwipeAction(label: 'Archive', onPressed: () {})],
        child: CyberdeckListTile(
          title: const Text('Swipe row'),
          showRule: false,
          onTap: () {},
        ),
      ),
    ),
    RawInventoryEntry.present(
      'RefreshIndicator',
      (context) => SizedBox(
        height: 90,
        child: CyberdeckRefreshIndicator(
          onRefresh: () async {},
          child: ListView(
            children: const [
              Padding(
                padding: EdgeInsets.all(CyberdeckSpacing.regular),
                child: Text('Pull down to refresh'),
              ),
            ],
          ),
        ),
      ),
    ),
    RawInventoryEntry.present('TreeView', (context) => const _TreeDemo()),
    RawInventoryEntry.present(
      'Timeline',
      (context) => const CyberdeckTimeline(
        items: [
          CyberdeckTimelineItem(
            title: Text('Started reading'),
            time: Text('NOV 20'),
            active: true,
          ),
          CyberdeckTimelineItem(
            title: Text('Added note'),
            time: Text('NOV 23'),
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Avatar',
      (context) => const CyberdeckAvatar(initials: 'UL'),
    ),
    RawInventoryEntry.present(
      'AvatarGroup',
      (context) => const CyberdeckAvatarGroup(
        avatars: [
          CyberdeckAvatar(initials: 'UL'),
          CyberdeckAvatar(initials: 'SC'),
        ],
        overflowCount: 2,
      ),
    ),
    RawInventoryEntry.present(
      'Badge',
      (context) => const CyberdeckBadge(count: 6),
    ),
    RawInventoryEntry.present(
      'Tag',
      (context) => const CyberdeckTag(
        label: Text('Finished'),
        tone: CyberdeckTagTone.success,
      ),
    ),
    RawInventoryEntry.present(
      'Media',
      (context) => const SizedBox(
        width: 220,
        child: CyberdeckMedia(semanticLabel: 'Cover specimen'),
      ),
    ),
    RawInventoryEntry.present(
      'EmptyState',
      (context) => const CyberdeckEmptyState(
        title: Text('No books match'),
        message: Text('Clear your filter to view the shelf.'),
      ),
    ),
    RawInventoryEntry.present(
      'DescriptionList',
      (context) => const CyberdeckDescriptionList(
        entries: [
          CyberdeckDescriptionEntry(
            term: Text('Author'),
            value: Text('Susanna Clarke'),
          ),
          CyberdeckDescriptionEntry(term: Text('Pages'), value: Text('272')),
        ],
      ),
    ),

    // Overlays (10 present)
    RawInventoryEntry.present(
      'Dialog',
      (context) => const CyberdeckDialog(
        title: Text('Delete book?'),
        isDestructiveAction: true,
        content: Text('This cannot be undone.'),
      ),
    ),
    RawInventoryEntry.present(
      'BottomSheet',
      (context) => CyberdeckSheet(
        title: const Text('Sort by'),
        onClose: () {},
        child: const Text('Title · Author · Progress'),
      ),
    ),
    RawInventoryEntry.present(
      'Sheet',
      (context) => SizedBox(
        height: 160,
        child: CyberdeckSideSheet(
          title: const Text('Filters'),
          onClose: () {},
          child: const Text('Shelf filters'),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'ActionSheet',
      (context) => CyberdeckActionSheet(
        actions: [
          CyberdeckActionSheetItem(
            label: const Text('Rename'),
            onPressed: () {},
          ),
          CyberdeckActionSheetItem(
            label: const Text('Delete'),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Popover',
      (context) => CyberdeckPopover(
        anchorBuilder: (context, anchor) => CyberdeckButton(
          onPressed: anchor.toggle,
          child: const Text('Inspect'),
        ),
        overlayBuilder: (context, info) => const Text('Metadata popover'),
      ),
    ),
    RawInventoryEntry.present(
      'HoverCard',
      (context) => const CyberdeckHoverCard(
        content: Text('Published 2020 · 272 pages'),
        child: Text('Hover for summary'),
      ),
    ),
    RawInventoryEntry.present(
      'Tooltip',
      (context) => CyberdeckTooltip(
        message: 'Sync shelf',
        child: CyberdeckIconButton(
          icon: const Icon(LucideIcons.refreshCw),
          semanticLabel: 'Sync',
          onPressed: () {},
        ),
      ),
    ),
    RawInventoryEntry.present(
      'Menu',
      (context) => CyberdeckMenu(
        items: [
          CyberdeckMenuItem(label: const Text('Rename'), onPressed: () {}),
          CyberdeckMenuItem(
            label: const Text('Delete'),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
        anchorBuilder: (context, anchor) => CyberdeckButton(
          onPressed: anchor.toggle,
          child: const Text('Actions'),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'SnackBar',
      (context) => CyberdeckButton(
        onPressed: () => showCyberdeckToast(
          context,
          const Text('Book archived'),
          actionLabel: const Text('Undo'),
          onAction: () {},
        ),
        child: const Text('Show toast'),
      ),
    ),
    RawInventoryEntry.present(
      'Banner',
      (context) => const CyberdeckBanner(
        title: Text('Offline'),
        message: Text('Showing cached books.'),
        tone: CyberdeckTagTone.warning,
      ),
    ),

    // Feedback (5 present)
    RawInventoryEntry.present(
      'LinearProgressIndicator',
      (context) => const CyberdeckProgressBar(value: 0.7),
    ),
    RawInventoryEntry.present(
      'CircularProgressIndicator',
      (context) => const CyberdeckSpinner(),
    ),
    RawInventoryEntry.present(
      'Skeleton',
      (context) => const CyberdeckSkeleton(width: 200, height: 18),
    ),
    RawInventoryEntry.present(
      'StatusView',
      (context) => const CyberdeckStatusView(
        kind: CyberdeckStatusKind.success,
        title: Text('Synced'),
        message: Text('All books up to date.'),
      ),
    ),
    RawInventoryEntry.present(
      'Meter',
      (context) => const CyberdeckMeter(
        label: Text('Reading goal'),
        value: 0.71,
        valueText: '17/24',
      ),
    ),

    // Charts (5 present)
    RawInventoryEntry.present(
      'LineChart',
      (context) => const CyberdeckLineChart(
        semanticLabel: 'Books read per month',
        height: 140,
        series: [
          RawChartSeries(
            label: '2026',
            points: [
              RawChartPoint(0, 2),
              RawChartPoint(1, 4),
              RawChartPoint(2, 3),
              RawChartPoint(3, 6),
            ],
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'BarChart',
      (context) => const CyberdeckBarChart(
        semanticLabel: 'Pages per quarter',
        height: 140,
        series: [
          RawChartSeries(
            label: 'Pages',
            points: [
              RawChartPoint(0, 420),
              RawChartPoint(1, 610),
              RawChartPoint(2, 530),
              RawChartPoint(3, 780),
            ],
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'AreaChart',
      (context) => const CyberdeckAreaChart(
        semanticLabel: 'Reading hours',
        height: 140,
        series: [
          RawChartSeries(
            label: 'Hours',
            points: [
              RawChartPoint(0, 5),
              RawChartPoint(1, 9),
              RawChartPoint(2, 7),
              RawChartPoint(3, 12),
            ],
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'PieChart',
      (context) => const CyberdeckDonutChart(
        semanticLabel: 'Shelf breakdown',
        size: 150,
        slices: [
          RawPieSlice(label: 'Finished', value: 12),
          RawPieSlice(label: 'Reading', value: 5),
          RawPieSlice(label: 'Queued', value: 7),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Sparkline',
      (context) => const CyberdeckSparkline(
        semanticLabel: 'Weekly activity',
        values: [2, 5, 3, 7, 6, 9],
      ),
    ),
  ],
);

class _DataTableDemo extends StatefulWidget {
  const _DataTableDemo();

  @override
  State<_DataTableDemo> createState() => _DataTableDemoState();
}

class _DataTableDemoState extends State<_DataTableDemo> {
  late final RawDataTableController<String> _controller =
      RawDataTableController<String>(
        rows: const ['Piranesi', 'Middlemarch'],
        columns: [
          RawDataColumn<String>(id: 'title', label: 'Title', sortKey: (r) => r),
        ],
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CyberdeckDataTable<String>(
    controller: _controller,
    cellBuilder: (context, row, col) => Text(row),
  );
}

class _TreeDemo extends StatefulWidget {
  const _TreeDemo();

  @override
  State<_TreeDemo> createState() => _TreeDemoState();
}

class _TreeDemoState extends State<_TreeDemo> {
  late final RawTreeController<String> _controller = RawTreeController<String>(
    roots: const ['Fiction', 'Non-fiction'],
    expanded: const ['Fiction'],
    childrenOf: (node) =>
        node == 'Fiction' ? const ['Piranesi', 'Middlemarch'] : const [],
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CyberdeckTreeView<String>(controller: _controller, labelOf: (s) => s);
}

/// Cyberdeck's live inventory gallery framing every row of
/// [cyberdeckInventory] in Cyberdeck's section headers and cards.
///
/// ```dart
/// const CyberdeckInventoryGallery()
/// ```
class CyberdeckInventoryGallery extends StatelessWidget {
  /// Displays the 89-row Cyberdeck inventory.
  const CyberdeckInventoryGallery({super.key, this.controller});

  /// Optional scroll controller.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    return RawInventoryGallery(
      inventory: cyberdeckInventory,
      controller: controller,
      padding: const EdgeInsets.all(CyberdeckSpacing.regular),
      groupBuilder: (context, group, present, total) => CyberdeckSectionHeader(
        index: Text('$present/$total'),
        title: Text(group),
      ),
      rowBuilder: (context, row, entry, specimen) => KeyedSubtree(
        key: ValueKey<String>('inventory-${row.id}'),
        child: Padding(
          padding: const EdgeInsets.only(bottom: CyberdeckSpacing.medium),
          child: CyberdeckCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.name.toUpperCase(),
                  style: theme.textTheme.caption.copyWith(
                    color: theme.colors.inkMuted,
                  ),
                ),
                const SizedBox(height: CyberdeckSpacing.small),
                specimen ??
                    Text(
                      RawInventory.absentLabel(
                        entry?.absentReason ?? 'Unanswered',
                      ),
                      style: theme.textTheme.secondary,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
