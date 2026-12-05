// Retro Desktop's answer to the shared component inventory (ui_core's RawInventoryRow.all, 89 rows): for each row the
// part that answers it, `RetroDesktop<Stem>`, as a small live specimen, or the reason the look leaves it out. The live
// gallery lists it, and a test verifies it (every row answered once, every specimen the row's own class).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_inventory/ui_core_inventory.dart';

import '../acts.dart';
import '../acts_more.dart';
import '../chart.dart';
import '../chart_set.dart';
import '../chrome.dart';
import '../places.dart';
import '../controls.dart';
import '../entries.dart';
import '../fields_more.dart';
import '../glyphs.dart';
import '../heads.dart';
import '../holds_more.dart';
import '../parts/layout.dart'
    show RetroDesktopColumn, retroDesktopHugMost, retroDesktopHugs;
import '../moves.dart';
import '../pickers.dart';
import '../pickers_more.dart';
import '../raised.dart';
import '../raised_more.dart';
import '../rows.dart';
import '../show.dart';
import '../signatures/lists.dart';
import '../tell.dart';
import '../theme.dart';
import '../tone.dart';
import '../wayfinding.dart';
import '../tokens.dart';

void _none() {}
void _drop(Object? _) {}

// A field shown alone, at the start of its column and from 600 wide up at
// most a field's measure.
Widget _alone(BuildContext context, Widget field) => retroDesktopHugs(context)
    ? Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: retroDesktopHugMost),
          child: field,
        ),
      )
    : field;

const _desk = RetroDesktopNavItem(
  label: 'Desktop',
  short: 'Desktop',
  icon: Icon(RetroDesktopGlyphs.folder),
);
const _mail = RetroDesktopNavItem(
  label: 'Mail',
  short: 'Mail',
  icon: Icon(RetroDesktopGlyphs.email),
);
const _bin = RetroDesktopNavItem(
  label: 'Trash',
  short: 'Trash',
  icon: Icon(RetroDesktopGlyphs.delete),
);

// The specimens' controllers: each specimen owns its own (_Own), made when it is first built and disposed with it, as
// each scroll area keeps its own scroll controller (_OwnScroll).
RawCalendarController _day(BuildContext context) => RawCalendarController(
  firstDate: DateTime(2026, 6),
  lastDate: DateTime(2026, 9, 30),
  selectedDate: DateTime(2026, 6, 14),
  currentDate: DateTime(2026, 6, 10),
);
// The colour picker's starts on the theme's highlight.
RawColorController _colour(BuildContext context) =>
    RawColorController(RetroDesktopTheme.of(context).colors.highlight);
RawDataTableController<_File> _files(BuildContext context) =>
    RawDataTableController<_File>(
      rows: const [
        _File('Budget', 12),
        _File('Letters', 48),
        _File('Notes', 3),
      ],
      columns: [
        RawDataColumn<_File>(id: 'name', label: 'Name', sortKey: (f) => f.name),
        RawDataColumn<_File>(
          id: 'size',
          label: 'Size',
          numeric: true,
          sortKey: (f) => f.size,
        ),
      ],
    );
RawTreeController<String> _folders(BuildContext context) =>
    RawTreeController<String>(
      roots: const ['System'],
      expanded: const ['System'],
      childrenOf: (n) => n == 'System' ? const ['Fonts', 'Sounds'] : const [],
    );

class _File {
  const _File(this.name, this.size);
  final String name;
  final int size;
}

/// The specimens that fill the height they are given; a gallery frames each in a box of this height.
const Map<String, double> retroDesktopInventoryHeights = {
  'NavigationRail': 280,
  'NavigationDrawer': 320,
  'Scaffold': 260,
  'Sheet': 240,
  'Resizable': 160,
  'ScrollArea': 140,
};

const _absentSwipe =
    'Swiping a row aside isn\'t of the period, and nothing here slides; a '
    'row\'s actions go in its contextual menu or a menu button.';

const _absentCarousel =
    'Slides that move and play on their own aren\'t of the period; show one '
    'picture with Previous and Next and where you are.';

const _absentRefresh =
    'Pull to refresh is a phone\'s gesture the desktop never had; a Refresh '
    'command (a button or a menu item) shows the busy pointer while it works.';

const _absentHoverCard =
    'A card that opens on hover isn\'t of the period: Balloon Help showed words,'
    ' which is the tooltip; for more, a popover on a press.';

const _absentMultiSelect =
    'Tags with close boxes inside a field aren\'t of the period; several choices'
    ' are check rows in a sunken list.';

const _absentFab =
    'A button floating over the content isn\'t of the period; the window\'s '
    'default button, in its toolbar, does its job.';

const _absentWheel =
    'A wheel picker is a phone\'s; the period chose from a pop-up button.';

const _absentCommand =
    'A command palette came later; a 1990s desktop ran commands from its menu bar '
    'and their keys.';

/// Retro Desktop's inventory: every row of the shared component list, answered.
final RawInventory retroDesktopInventory = RawInventory(
  look: 'Retro Desktop',
  entries: [
    // Actions
    // Every kind the row names: the default (filled), a plain one (outlined), a quiet one (text) and a destructive one.
    RawInventoryEntry.present(
      'Button',
      (_) => const Wrap(
        spacing: RetroDesktopSpacing.s8,
        runSpacing: RetroDesktopSpacing.s8,
        children: [
          RetroDesktopButton(
            Text('Save'),
            isDefaultAction: true,
            onPressed: _none,
          ),
          RetroDesktopButton(Text('Cancel'), onPressed: _none),
          // Room for the face a quiet button shows held, which stands out past its start by its padding.
          Padding(
            padding: EdgeInsetsDirectional.only(start: RetroDesktopSpacing.s10),
            child: RetroDesktopButton.text(Text('More'), onPressed: _none),
          ),
          RetroDesktopButton(
            Text('Delete'),
            isDestructiveAction: true,
            onPressed: _none,
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'IconButton',
      (_) => const RetroDesktopIconButton(
        Icon(RetroDesktopGlyphs.search),
        semanticLabel: 'Find',
        onPressed: _none,
      ),
    ),
    const RawInventoryEntry.absent('FloatingActionButton', _absentFab),
    RawInventoryEntry.present(
      'ButtonGroup',
      (_) => const RetroDesktopButtonGroup(
        semanticLabel: 'Week',
        items: [
          RetroDesktopButtonGroupItem(label: 'Previous', onPressed: _none),
          RetroDesktopButtonGroupItem(label: 'Today', onPressed: _none),
          RetroDesktopButtonGroupItem(label: 'Next', onPressed: _none),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'ToggleGroup',
      (_) => RetroDesktopToggleGroup<String>(
        semanticLabel: 'Style',
        values: const ['Bold', 'Italic', 'Underline'],
        selected: const {'Bold'},
        labelOf: (v) => v,
        multiple: true,
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'SplitButton',
      (_) => const RetroDesktopSplitButton(
        label: Text('Save'),
        onPressed: _none,
        actions: [
          RawSplitAction(label: 'Save as', onPressed: _none),
          RawSplitAction(label: 'Save a copy', onPressed: _none),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Link',
      (_) => const RetroDesktopLink(Text('Read the manual'), onPressed: _none),
    ),
    RawInventoryEntry.present('Kbd', (_) => const RetroDesktopKbd('Ctrl+S')),
    // Inputs
    RawInventoryEntry.present(
      'TextField',
      (_) =>
          const RetroDesktopTextField(labelText: 'Name', hintText: 'File name'),
    ),
    RawInventoryEntry.present(
      'TextArea',
      (_) => const RetroDesktopTextArea(
        labelText: 'Notes',
        hintText: 'Anything the next reader should know',
      ),
    ),
    RawInventoryEntry.present(
      'SearchField',
      (_) => const RetroDesktopSearchField(hintText: 'Search files'),
    ),
    RawInventoryEntry.present(
      'PasswordField',
      (_) => const RetroDesktopPasswordField(
        labelText: 'Password',
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'InputGroup',
      (_) => const RetroDesktopInputGroup(
        labelText: 'Site',
        prefix: 'https://',
        suffix: '.example.com',
        hintText: 'studio',
      ),
    ),
    RawInventoryEntry.present(
      'InputOtp',
      (_) =>
          const RetroDesktopInputOtp(labelText: 'Verification code', length: 6),
    ),
    RawInventoryEntry.present(
      'NumberField',
      (_) => const RetroDesktopNumberField(
        labelText: 'Copies',
        value: 2,
        min: 1,
        max: 9,
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'Select',
      // Alone, as a filter stands: a field's measure from 600 up; a form's
      // fields take their column.
      (context) => _alone(
        context,
        const RetroDesktopSelect<String>(
          labelText: 'Paper',
          value: 'a4',
          options: [
            RetroDesktopOption('a4', 'A4'),
            RetroDesktopOption('letter', 'Letter'),
          ],
          onChanged: _drop,
        ),
      ),
    ),
    RawInventoryEntry.present(
      'Combobox',
      (_) => const RetroDesktopCombobox<String>(
        labelText: 'Country',
        hintText: 'Type a country',
        options: ['Austria', 'Belgium', 'Chile', 'Denmark'],
        onSelected: _drop,
      ),
    ),
    const RawInventoryEntry.absent('MultiSelect', _absentMultiSelect),
    RawInventoryEntry.present(
      'Checkbox',
      (_) => const RetroDesktopCheckbox(
        semanticLabel: 'Keep a backup',
        value: true,
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'RadioGroup',
      (_) => const RetroDesktopRadioGroup<String>(
        labelText: 'Paper',
        value: 'a4',
        options: [
          RetroDesktopRadio('a4', 'A4'),
          RetroDesktopRadio('letter', 'Letter'),
        ],
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'Switch',
      (_) => const RetroDesktopSwitch(
        semanticLabel: 'Sound',
        value: true,
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'Slider',
      (_) => const RetroDesktopSlider(
        label: Text('Volume'),
        value: .6,
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'RangeSlider',
      (_) => const RetroDesktopRangeSlider(
        label: Text('Price'),
        values: RawRangeValues(20, 80),
        max: 100,
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'SegmentedButton',
      (_) => const RetroDesktopSegmentedButton<String>(
        label: Text('View'),
        value: 'list',
        segments: [
          RetroDesktopButtonSegment('icons', 'Icons'),
          RetroDesktopButtonSegment('list', 'List'),
        ],
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'Chip',
      (_) => const RetroDesktopChip(Text('Drafts'), onPressed: _none),
    ),
    RawInventoryEntry.present(
      'Rating',
      (_) => const RetroDesktopRating(
        semanticLabel: 'Your rating',
        value: 4,
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'FileUpload',
      (_) => const RetroDesktopFileUpload(
        semanticLabel: 'Attachments',
        onChoose: _none,
        files: ['notes.txt'],
        onRemove: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'DatePicker',
      (_) => RetroDesktopDatePicker(
        value: DateTime(2026, 6, 14),
        firstDate: DateTime(2026, 6),
        lastDate: DateTime(2026, 9, 30),
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'DateRangePicker',
      (_) => RetroDesktopDateRangePicker(
        labelText: 'Stay',
        firstDate: DateTime(2026, 6),
        lastDate: DateTime(2026, 9, 30),
        initialMonth: DateTime(2026, 6),
        value: RawDateRange(DateTime(2026, 6, 14), DateTime(2026, 6, 18)),
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'TimePicker',
      (_) => const RetroDesktopTimePicker(
        value: RetroDesktopTime(9, 30),
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'Calendar',
      (_) => _Own(_day, (day) => RetroDesktopCalendar(controller: day)),
    ),
    const RawInventoryEntry.absent('WheelPicker', _absentWheel),
    RawInventoryEntry.present(
      'ColorPicker',
      (_) => _Own(
        _colour,
        (colour) => RetroDesktopColorPicker(controller: colour),
      ),
    ),
    RawInventoryEntry.present(
      'FormField',
      (_) => const RetroDesktopFormField(
        labelText: 'Email',
        helperText: 'The receipt goes here',
        required: true,
        child: RetroDesktopTextField(hintText: 'name@example.com'),
      ),
    ),
    // Navigation
    RawInventoryEntry.present(
      'AppBar',
      (_) => const RetroDesktopAppBar(title: Text('Documents')),
    ),
    RawInventoryEntry.present(
      'NavigationBar',
      (_) => const RetroDesktopNavigationBar(
        items: [_desk, _mail, _bin],
        onDestinationSelected: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'NavigationRail',
      (_) => const RetroDesktopNavigationRail(
        semanticLabel: 'Places',
        items: [_desk, _mail, _bin],
        onDestinationSelected: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'NavigationDrawer',
      (_) => const RetroDesktopNavigationDrawer(
        semanticLabel: 'Places',
        items: [_desk, _mail, _bin],
        onDestinationSelected: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'TabBar',
      (_) => const RetroDesktopTabBar(
        semanticLabel: 'Settings',
        tabs: [Text('General'), Text('Sharing'), Text('Memory')],
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'Breadcrumb',
      (_) => const RetroDesktopBreadcrumb(
        items: [
          RetroDesktopBreadcrumbItem('Disk', onPressed: _none),
          RetroDesktopBreadcrumbItem('Documents', onPressed: _none),
          RetroDesktopBreadcrumbItem('Letters'),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Pagination',
      (_) => const RetroDesktopPagination(count: 5, page: 1, onChanged: _drop),
    ),
    RawInventoryEntry.present(
      'StepProgress',
      (_) => const RetroDesktopStepProgress(
        count: 4,
        currentStep: 1,
        name: 'Details',
      ),
    ),
    RawInventoryEntry.present(
      'PageDots',
      (_) => const RetroDesktopPageDots(
        count: 4,
        selectedIndex: 1,
        semanticLabel: 'Pages',
        onChanged: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'MenuBar',
      (_) => const RetroDesktopMenuBar(
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [
              RawMenuEntry(label: 'New', onPressed: _none),
              RawMenuEntry(label: 'Open', onPressed: _none),
            ],
          ),
          RawMenuEntry(
            label: 'Edit',
            children: [RawMenuEntry(label: 'Undo', onPressed: _none)],
          ),
        ],
      ),
    ),
    const RawInventoryEntry.absent('Command', _absentCommand),
    // Layout
    RawInventoryEntry.present(
      'Scaffold',
      (_) => const RetroDesktopScaffold(
        scroll: false,
        appBar: RetroDesktopAppBar(title: Text('Documents')),
        body: Center(child: Text('Four items')),
      ),
    ),
    RawInventoryEntry.present(
      'Card',
      (_) => const RetroDesktopCard(
        title: Text('Disk'),
        child: Text('40 MB free of 80 MB'),
      ),
    ),
    RawInventoryEntry.present(
      'ListTile',
      (_) => const RetroDesktopListTile(
        title: Text('Budget'),
        subtitle: Text('12 KB'),
        onPressed: _none,
      ),
    ),
    RawInventoryEntry.present(
      'ListSection',
      (_) => const RetroDesktopListSection(
        title: Text('Recent'),
        children: [
          RetroDesktopListTile(
            title: Text('Budget'),
            onPressed: _none,
            isFirst: true,
          ),
          RetroDesktopListTile(title: Text('Letters'), onPressed: _none),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'SectionHeader',
      (_) => const RetroDesktopSectionHeader(
        Text('Recent files'),
        subtitle: Text('Today'),
      ),
    ),
    RawInventoryEntry.present(
      'Disclosure',
      (_) => const RetroDesktopDisclosure(
        title: Text('Advanced'),
        initiallyExpanded: true,
        child: Text('Memory and start-up disk'),
      ),
    ),
    RawInventoryEntry.present(
      'Table',
      (_) => const RetroDesktopTable(
        columns: [
          RetroDesktopTableColumn('Name'),
          RetroDesktopTableColumn('Size', figures: true, end: true),
        ],
        rows: [
          ['Budget', '12 KB'],
          ['Letters', '48 KB'],
        ],
      ),
    ),
    RawInventoryEntry.present(
      'DataTable',
      (_) => _Own(
        _files,
        (files) => RetroDesktopDataTable<_File>(
          controller: files,
          cellText: (f, column) =>
              column.id == 'name' ? f.name : '${f.size} KB',
        ),
      ),
    ),
    RawInventoryEntry.present('Divider', (_) => const RetroDesktopDivider()),
    RawInventoryEntry.present(
      'ScrollArea',
      (_) => _OwnScroll(
        (scroll) => RetroDesktopScrollArea(
          controller: scroll,
          semanticLabel: 'Files',
          child: ListView(
            controller: scroll,
            children: [
              for (var i = 1; i <= 12; i++)
                Padding(
                  padding: const EdgeInsets.all(RetroDesktopSpacing.s6),
                  child: Text('Document $i'),
                ),
            ],
          ),
        ),
      ),
    ),
    RawInventoryEntry.present(
      'Resizable',
      (_) => const RetroDesktopResizable(
        minFirst: 60,
        minSecond: 60,
        first: Center(child: Text('Folders')),
        second: Center(child: Text('Files')),
      ),
    ),
    const RawInventoryEntry.absent('CarouselView', _absentCarousel),
    RawInventoryEntry.present(
      'ReorderableListView',
      (_) => RetroDesktopReorderableListView<String>(
        items: const ['Fonts', 'Sounds', 'Scripts'],
        labelOf: (s) => s,
        itemBuilder: (context, s) => Text(s),
        onReorder: (from, to) {},
      ),
    ),
    const RawInventoryEntry.absent('SwipeActions', _absentSwipe),
    const RawInventoryEntry.absent('RefreshIndicator', _absentRefresh),
    RawInventoryEntry.present(
      'TreeView',
      (_) => _Own(
        _folders,
        (folders) => RetroDesktopTreeView<String>(
          semanticLabel: 'Folders',
          controller: folders,
          labelOf: (n) => n,
        ),
      ),
    ),
    RawInventoryEntry.present(
      'Timeline',
      (_) => const RetroDesktopTimeline(
        entries: [
          RetroDesktopTimelineEntry('Ordered', time: '9:02', done: true),
          RetroDesktopTimelineEntry('Packed', current: true),
          RetroDesktopTimelineEntry('Delivered'),
        ],
      ),
    ),
    // Display
    RawInventoryEntry.present(
      'Avatar',
      (_) => const RetroDesktopAvatar('AL', name: 'Alex Lee'),
    ),
    RawInventoryEntry.present(
      'AvatarGroup',
      (_) => const RetroDesktopAvatarGroup(
        children: [
          RetroDesktopAvatar('AL', name: 'Alex Lee'),
          RetroDesktopAvatar('JM', name: 'Jo Morgan'),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Badge',
      (_) => const RetroDesktopBadge(3, semanticLabel: 'Three unread'),
    ),
    RawInventoryEntry.present(
      'Tag',
      (_) => const RetroDesktopTag(
        Text('Draft'),
        icon: Icon(RetroDesktopGlyphs.tag),
      ),
    ),
    RawInventoryEntry.present(
      'Media',
      (_) => const RetroDesktopMedia(
        slotId: 'desk-photo',
        semanticLabel: 'The desk',
        aspect: 16 / 9,
      ),
    ),
    RawInventoryEntry.present(
      'EmptyState',
      (_) => const RetroDesktopEmptyState(
        title: Text('No documents'),
        message: Text('A new document appears here.'),
      ),
    ),
    RawInventoryEntry.present(
      'DescriptionList',
      (_) => const RetroDesktopDescriptionList([
        RetroDesktopFact('Kind', 'Document'),
        RetroDesktopFact('Size', '12 KB'),
      ]),
    ),
    // Raised
    RawInventoryEntry.present(
      'Dialog',
      (_) => const RetroDesktopDialog(
        title: Text('Save changes?'),
        message: Text('Your changes are lost if you don\'t save them.'),
        actions: [
          RetroDesktopButton(
            Text('Save'),
            wide: true,
            isDefaultAction: true,
            onPressed: _none,
          ),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'BottomSheet',
      (_) => const RetroDesktopBottomSheet(
        title: Text('Share'),
        inPlace: true,
        child: Text('Anyone with the link can read it.'),
      ),
    ),
    RawInventoryEntry.present(
      'Sheet',
      (_) => const RetroDesktopSheet(
        title: Text('Filters'),
        onClose: _none,
        child: Text('Kind and date'),
      ),
    ),
    RawInventoryEntry.present(
      'ActionSheet',
      (_) => const RetroDesktopActionSheet(
        title: Text('Budget'),
        actions: [
          RetroDesktopActionSheetAction('Duplicate', onPressed: _none),
          RetroDesktopActionSheetAction(
            'Delete',
            destructive: true,
            onPressed: _none,
          ),
        ],
        cancelLabel: Text('Cancel'),
        onCancel: _none,
      ),
    ),
    RawInventoryEntry.present(
      'Popover',
      (_) => RetroDesktopPopover(
        label: const Text('Share'),
        content: (context) => const Text('Anyone with the link can read it.'),
      ),
    ),
    const RawInventoryEntry.absent('HoverCard', _absentHoverCard),
    RawInventoryEntry.present(
      'Tooltip',
      (_) => const RetroDesktopTooltip(
        message: 'Find a document',
        child: RetroDesktopIconButton(
          Icon(RetroDesktopGlyphs.search),
          semanticLabel: 'Find',
          onPressed: _none,
        ),
      ),
    ),
    RawInventoryEntry.present(
      'Menu',
      (_) => const RetroDesktopMenu<String>(
        semanticLabel: 'File',
        items: [
          RetroDesktopMenuItem('open', 'Open'),
          RetroDesktopMenuItem('close', 'Close'),
        ],
        onSelected: _drop,
      ),
    ),
    RawInventoryEntry.present(
      'SnackBar',
      (_) => const RetroDesktopSnackBar(
        Text('Saved to Documents'),
        actionLabel: Text('Undo'),
        onAction: _none,
        onDismissed: _none,
      ),
    ),
    RawInventoryEntry.present(
      'Banner',
      (_) => const RetroDesktopBanner(
        title: Text('The disk is almost full'),
        tone: RetroDesktopTone.warning,
      ),
    ),
    // Feedback
    RawInventoryEntry.present(
      'LinearProgressIndicator',
      (_) => const RetroDesktopLinearProgressIndicator(
        value: .6,
        label: Text('Copying'),
      ),
    ),
    RawInventoryEntry.present(
      'CircularProgressIndicator',
      (_) => const RetroDesktopCircularProgressIndicator(
        value: .6,
        semanticLabel: 'Copying',
      ),
    ),
    RawInventoryEntry.present(
      'Skeleton',
      (_) => const RetroDesktopSkeleton(semanticLabel: 'Loading documents'),
    ),
    RawInventoryEntry.present(
      'StatusView',
      (_) => const RetroDesktopStatusView(
        status: RetroDesktopStatus.error,
        title: Text('Could not load'),
        onRetry: _none,
      ),
    ),
    RawInventoryEntry.present(
      'Meter',
      (_) => const RetroDesktopMeter(label: Text('Disk'), value: .7),
    ),
    // Charts
    RawInventoryEntry.present(
      'LineChart',
      (_) => const RetroDesktopLineChart(
        semanticLabel: 'Visits',
        height: 140,
        labels: ['Mon', 'Tue', 'Wed', 'Thu'],
        series: [
          RetroDesktopChartSeries('Visits', [9, 15, 22, 12]),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'BarChart',
      (_) => const RetroDesktopBarChart(
        semanticLabel: 'Files',
        height: 140,
        labels: ['Mon', 'Tue', 'Wed', 'Thu'],
        series: [
          RetroDesktopChartSeries('Documents', [4, 8, 6, 12]),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'AreaChart',
      (_) => const RetroDesktopAreaChart(
        semanticLabel: 'Disk used',
        height: 140,
        labels: ['Jan', 'Feb', 'Mar', 'Apr'],
        series: [
          RetroDesktopChartSeries('Disk used', [12, 15, 21, 24]),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'PieChart',
      (_) => const RetroDesktopPieChart(
        semanticLabel: 'Storage',
        height: 140,
        labels: ['Documents', 'Pictures', 'Other'],
        series: [
          RetroDesktopChartSeries('Storage', [52, 28, 20]),
        ],
      ),
    ),
    RawInventoryEntry.present(
      'Sparkline',
      (_) => const RetroDesktopSparkline(
        semanticLabel: 'Visits',
        values: [4, 6, 5, 9, 8],
      ),
    ),
  ],
);

/// Retro Desktop's inventory, listed: each group under its heading with how many of its rows the look carries, then
/// each row in a card, its class and what a person calls it over its live specimen, or the reason the look leaves it
/// out. It scrolls itself, so it fills a screen that does not scroll (RetroDesktopScaffold(scroll: false)).
///
/// ```dart
/// RetroDesktopScaffold(scroll: false, appBar: const RetroDesktopAppBar(title: Text('Components')), body: const RetroDesktopInventoryGallery())
/// ```
class RetroDesktopInventoryGallery extends StatelessWidget {
  /// Creates a [RetroDesktopInventoryGallery].
  const RetroDesktopInventoryGallery({
    super.key,
    this.controller,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      RetroDesktopSpacing.s16,
      RetroDesktopSpacing.s8,
      RetroDesktopSpacing.s32,
      RetroDesktopSpacing.s32,
    ),
  });

  /// The list's scroll controller.
  final ScrollController? controller;

  /// Space around the list. The scroll bar (16 wide) stands over its end: the default keeps 16 clear of it (the cards
  /// stood against the bar, their edge doubling the track's).
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final own = controller;
    // The period's scroll bar beside the list, as every window that holds more than it shows has one.
    if (own == null) return _OwnScroll((scroll) => _list(context, scroll));
    return _list(context, own);
  }

  Widget _list(BuildContext context, ScrollController scroll) =>
      RetroDesktopScrollArea(
        controller: scroll,
        semanticLabel: 'Components',
        child: _gallery(context, scroll),
      );

  Widget _gallery(BuildContext context, ScrollController scroll) {
    final t = RetroDesktopTheme.of(context);
    return RawInventoryGallery(
      inventory: retroDesktopInventory,
      controller: scroll,
      padding: padding,
      groupBuilder: (context, group, live, total) => Padding(
        padding: const EdgeInsets.only(
          top: RetroDesktopSpacing.s20,
          bottom: RetroDesktopSpacing.s10,
        ),
        child: RetroDesktopSectionHeader(
          Text(group),
          subtitle: Text('$live of $total'),
        ),
      ),
      rowBuilder: (context, row, entry, specimen) {
        final height = retroDesktopInventoryHeights[row.id];
        final sized = specimen == null || height == null
            ? specimen
            : SizedBox(height: height, child: specimen);
        // The specimen's class (type arguments aside), or the row's name
        // where Retro Desktop has none or a release build has minified the
        // class's ("minified:vU"). A row shown as several of one class
        // (the Button row's four kinds) names that class.
        final kind = row.id == 'Button'
            ? 'RetroDesktopButton'
            : '${specimen.runtimeType}'.split('<').first;
        final title = specimen == null || kind.startsWith('minified:')
            ? row.name
            : kind;
        return KeyedSubtree(
          key: ValueKey<String>('inventory-${row.id}'),
          child: Padding(
            padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s10),
            child: RetroDesktopCard(
              child: RetroDesktopColumn(
                gap: 12,
                children: [
                  // The card's title. A class name has no space to break
                  // at: a narrow card shrinks it onto one line instead.
                  // Words wrap at their size (shrunk, a long row name stood
                  // smaller than its neighbours' titles).
                  Semantics(
                    container: true,
                    header: true,
                    child: title.contains(' ')
                        ? Text(title, style: t.textTheme.sub)
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(title, style: t.textTheme.sub),
                          ),
                  ),
                  RetroDesktopColumn(
                    gap: 8,
                    children: [
                      if (title != row.name) ...[
                        Text(row.name, style: t.textTheme.meta),
                        const SizedBox(height: RetroDesktopSpacing.s8),
                      ],
                      sized ??
                          Text(
                            entry?.absentReason != null
                                ? RawInventory.absentLabel(entry!.absentReason!)
                                : 'Missing: the inventory does not answer '
                                      'this row',
                            style: t.textTheme.body,
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsetsDirectional.fromSTEB(
            RetroDesktopSpacing.s16,
            RetroDesktopSpacing.s8,
            RetroDesktopSpacing.s32,
            RetroDesktopSpacing.s32,
          ),
        ),
      );
  }
}

// A scroll view's own controller, made and disposed with it.
// A specimen's own controller: [make] runs once its context can read the theme, and the controller is disposed with
// the specimen.
class _Own<C extends ChangeNotifier> extends StatefulWidget {
  const _Own(this.make, this.builder);
  final C Function(BuildContext context) make;
  final Widget Function(C controller) builder;
  @override
  State<_Own<C>> createState() => _OwnState<C>();
}

class _OwnState<C extends ChangeNotifier> extends State<_Own<C>> {
  C? _own;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _own ??= widget.make(context);
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_own!);
}

class _OwnScroll extends StatefulWidget {
  const _OwnScroll(this.builder);
  final Widget Function(ScrollController scroll) builder;
  @override
  State<_OwnScroll> createState() => _OwnScrollState();
}

class _OwnScrollState extends State<_OwnScroll> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_scroll);
}
