// What the behaviour tests share (behaviour_test, behaviour_styled_test, behaviour_pages_test): the table of
// interactive parts, the host, the checks and the groups.
// The behaviour rule. Every part that takes a callback is enumerated from the source, so a new
// one fails here until it is named in the table. Each one: Tab reaches it, it pops under the focus, Enter and Space press
// it, with no callback it takes no focus and its face is told it is disabled, a hover reaches its face's states, and with
// animations disabled nothing it does leaves a running animation. Each part, and every example page, lays out with no
// exception at 390, 768, 1024 and 1440, at text scale 2.0 and right to left.
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:comic_ui/src/comic/press.dart'
    show comicTargetOf, ComicPressMarks;
import 'package:comic_ui/comic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'pages/agenda_page.dart';
import 'pages/home_page.dart';
import 'support.dart';
import 'tiers.dart';
import 'pages/wall_page.dart';
import 'pages/thread_page.dart';
import 'pages/ledger_page.dart';
import 'pages/method_page.dart';
import 'pages/form_page.dart';
import 'pages/profile_page.dart';

import 'palettes.dart';

/// One interactive part: [build] wires its main callback to `hit`, or none when `hit` is null.
class _Part {
  const _Part(
    this.build, {
    this.keys = true,
    this.pressable = true,
    this.disables = true,
    this.roving = false,
    this.lit = false,
    this.raises = false,
    this.fades = false,
  });
  final Widget Function(VoidCallback? hit) build;

  /// Enter and Space on its first focus stop call its main callback.
  final bool keys;

  /// Tab stops on it. False for a part that takes no focus by design (page dots).
  final bool focus = true;

  /// It stands on ui_core's pressable, so its face is handed the states.
  final bool pressable;

  /// With no callback it takes no focus (a text field still takes text).
  final bool disables;

  /// The keyboard's focus is the grid's own, one cell lit in turn (the calendar): no press holds the focus, the lit
  /// cell's face rings.
  final bool roving;

  /// Its rows light as a menu's under the keyboard, the selection fill in place of a ring.
  final bool lit;

  /// Its press raises a route or a popover (the date field's calendar dialog), whose own scrim fades in as a dialog's does under
  /// Reduce Motion; the still-motion law holds the part's face, so it is not pressed there.
  final bool raises;

  /// Its press changes a word in place, which fades for 150 ms under Reduce Motion and moves nothing.
  final bool fades;
}

ValueChanged<T>? _on<T>(VoidCallback? hit) => hit == null ? null : (_) => hit();

const _tabs = [
  ComicNavItem(label: 'Today', short: 'Today', icon: Icon(LucideIcons.house)),
  ComicNavItem(
    label: 'Places',
    short: 'Places',
    icon: Icon(LucideIcons.compass),
  ),
];

/// What a part's builder made, disposed once its test is over.
final List<ChangeNotifier> _made = [];

T _own<T extends ChangeNotifier>(T value) {
  _made.add(value);
  return value;
}

final _parts = <String, _Part>{
  'ComicPressable': _Part(
    (hit) => ComicPressable(
      semanticLabel: 'Tile',
      onPressed: hit,
      child: const Padding(padding: EdgeInsets.all(12), child: Text('Tile')),
    ),
  ),
  'ComicButton.filled': _Part(
    (hit) => ComicButton.filled(onPressed: hit, child: const Text('Save')),
  ),
  'ComicButton.outlined': _Part(
    (hit) => ComicButton(onPressed: hit, child: const Text('Details')),
  ),
  'ComicButton.text': _Part(
    (hit) => ComicButton.text(onPressed: hit, child: const Text('Later')),
  ),
  'ComicButton.destructive': _Part(
    (hit) => ComicButton(
      isDestructiveAction: true,
      icon: const Icon(ComicGlyphs.trash2),
      onPressed: hit,
      child: const Text('Remove'),
    ),
  ),
  'ComicLink': _Part((hit) => ComicLink(const Text('Read'), onPressed: hit)),
  'ComicIconButton': _Part(
    (hit) => ComicIconButton(
      const Icon(LucideIcons.heart),
      semanticLabel: 'Save',
      onPressed: hit,
    ),
  ),
  'ComicButton': _Part(
    (hit) => ComicButton(onPressed: hit, child: const Text('Go')),
  ),
  'ComicSendButton': _Part((hit) => ComicSendButton(onPressed: hit)),
  'ComicBackButton': _Part(
    (hit) => ComicBackButton(onPressed: hit),
    disables: false,
  ),
  'ComicChip': _Part((hit) => ComicChip(const Text('History'), onPressed: hit)),
  'ComicChip.filter': _Part(
    (hit) => ComicChip.filter(
      const Text('In print'),
      selected: false,
      onSelected: _on(hit),
    ),
  ),
  'ComicChip.removable': _Part(
    (hit) => ComicChip(const Text('History'), onDeleted: hit),
  ),
  'ComicCheckbox': _Part(
    (hit) => ComicCheckbox(
      value: false,
      semanticLabel: 'Agree',
      onChanged: _on(hit),
    ),
  ),
  'ComicCheckRow': _Part(
    (hit) => ComicCheckRow(
      value: false,
      label: const Text('Agree'),
      onChanged: _on(hit),
    ),
  ),
  'ComicSwitch': _Part(
    (hit) =>
        ComicSwitch(value: false, semanticLabel: 'Alerts', onChanged: _on(hit)),
  ),
  'ComicSwitchRow': _Part(
    (hit) => ComicSwitchRow(
      value: false,
      label: const Text('Alerts'),
      onChanged: _on(hit),
    ),
  ),
  'ComicGroupChip': _Part((hit) => ComicGroupChip('The crew', onPressed: hit)),
  'ComicChoiceBox': _Part(
    (hit) => ComicChoiceBox(
      semanticLabel: 'Tonight',
      onPressed: hit,
      child: const Text('Tonight'),
    ),
  ),
  'ComicChoices': _Part(
    (hit) => ComicChoices(
      options: const [
        ComicChoice('All', value: 'all'),
        ComicChoice('Saved', value: 'saved'),
      ],
      onChanged: _on(hit),
    ),
  ),
  'ComicNumberField': _Part(
    (hit) => ComicNumberField(value: 2, unit: 'people', onChanged: _on(hit)),
  ),
  'ComicRadioGroup': _Part(
    (hit) => ComicRadioGroup<String>(
      labelText: 'Format',
      options: const [
        ComicRadio('print', 'Print'),
        ComicRadio('digital', 'Digital'),
      ],
      onChanged: _on(hit),
    ),
  ),
  'ComicSegmentedButton': _Part(
    (hit) => ComicSegmentedButton<String>(
      semanticLabel: 'View',
      segments: const [
        ComicButtonSegment('all', 'All'),
        ComicButtonSegment('saved', 'Saved'),
      ],
      onChanged: _on(hit),
    ),
  ),
  'ComicSlider': _Part(
    (hit) => ComicSlider(label: 'Volume', value: .5, onChanged: _on(hit)),
    keys: false,
    pressable: false,
  ),
  'ComicNavItem': _Part(
    (hit) => ComicNavigationBar(
      destinations: [
        ComicNavItem(
          label: 'Today',
          short: 'Today',
          icon: const Icon(LucideIcons.house),
          onPressed: hit,
        ),
      ],
    ),
  ),
  'ComicNavigationBar': _Part(
    (hit) => ComicNavigationBar(
      destinations: _tabs,
      onDestinationSelected: _on(hit),
    ),
  ),
  'ComicNavigationDrawer': _Part(
    (hit) => ComicNavigationDrawer(
      destinations: _tabs,
      onDestinationSelected: _on(hit),
    ),
  ),
  'ComicTabBar': _Part(
    (hit) => ComicTabBar(tabs: const ['All', 'Saved'], onTap: _on(hit)),
    // One tab stop, the chosen tab: the arrows choose (ui_core's RawTabBar), and Enter on the chosen tab changes
    // nothing, so it calls nothing (routes_values_test).
    keys: false,
  ),
  // On a phone its first stop is the button that opens the list: the callback
  // tells the section that is read, which opening the list doesn't change.
  'ComicContents': _Part(
    (hit) => SizedBox(
      height: 480,
      child: ComicContents(
        onChanged: _on(hit),
        child: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RawContentsHeading(label: 'Arrive', child: Text('Arrive')),
              SizedBox(height: 600),
              RawContentsHeading(label: 'Leave', child: Text('Leave')),
              SizedBox(height: 600),
            ],
          ),
        ),
      ),
    ),
    keys: false,
    disables: false,
    raises: true,
  ),
  'ComicPageDots': _Part(
    (hit) => ComicPageDots(
      pageCount: 4,
      selectedIndex: 1,
      semanticLabel: 'Pages',
      onPageChanged: _on(hit),
    ),
    // One adjustable control, as a slider: arrows step it, a tap goes to the nearest page.
    keys: false,
    pressable: false,
  ),
  'ComicNavigationRail': _Part(
    (hit) => SizedBox(
      height: 400,
      child: ComicNavigationRail(
        destinations: _tabs,
        onDestinationSelected: _on(hit),
      ),
    ),
  ),
  'ComicCrumb': _Part(
    (hit) => ComicBreadcrumb([
      ComicCrumb('Home', onPressed: hit),
      const ComicCrumb('Issue 12'),
    ]),
  ),
  'ComicPagination': _Part(
    (hit) => ComicPagination(pageCount: 6, page: 2, onPageChanged: _on(hit)),
  ),
  'ComicRating': _Part(
    (hit) =>
        ComicRating(semanticLabel: 'Rate it', value: 2, onChanged: _on(hit)),
  ),
  // Its pages are the caller's: a button on one is reached by Tab and pressed by Enter. Its own dots move it whether or
  // not the caller listens, so it keeps a focus stop with no callback.
  'ComicCarouselView': _Part(
    (hit) => ComicCarouselView(
      semanticLabel: 'Covers',
      height: 120,
      onChanged: _on(hit),
      children: [
        ComicButton.filled(onPressed: hit, child: const Text('First')),
        ComicButton.filled(onPressed: hit, child: const Text('Second')),
      ],
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicFileUpload': _Part(
    (hit) => ComicFileUpload(labelText: 'Attachments', onChoose: hit),
  ),
  'ComicMoreLink': _Part(
    (hit) => ComicMoreLink(const Text('See all'), onPressed: hit),
  ),
  'ComicPanelHead': _Part(
    (hit) => ComicPanelHead(
      const Text('Issues'),
      more: const Text('See all'),
      onMore: hit,
    ),
  ),
  'ComicPanel': _Part(
    (hit) => ComicPanel(
      semanticLabel: 'Issue',
      onPressed: hit,
      child: const Text('Issue'),
    ),
  ),
  // It reports the cell it picks; Tab reaches it, the arrows move in it.
  'ComicHeatmap': _Part(
    (hit) => ComicHeatmap(
      semanticLabel: 'Sales',
      rowLabels: const ['Mon'],
      columnLabels: const ['9 AM', '11 AM'],
      values: const [
        [1, 2],
      ],
      onActiveCellChanged: (_) => hit?.call(),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  // It reports the point it picks; Tab reaches it, the arrows move in it.
  'ComicScatter': _Part(
    (hit) => ComicScatter(
      semanticLabel: 'Issues by page count',
      series: const [
        RawChartSeries(
          label: 'Issues',
          points: [RawChartPoint(1, 3), RawChartPoint(2, 4)],
        ),
      ],
      onActivePointChanged: (_) => hit?.call(),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  // Sliders: the arrows step them and a drag moves them; Enter, Space and a
  // tap don't.
  'ComicRulerPicker': _Part(
    (hit) => ComicRulerPicker(
      value: 50,
      semanticLabel: 'Pages',
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ComicDialPicker': _Part(
    (hit) => ComicDialPicker(
      value: 21,
      min: 10,
      max: 30,
      label: 'Studio',
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  // The arrows step the figure in focus; Enter and Space type nothing, the
  // calendar button opens a dialog.
  'ComicDateTimePicker': _Part(
    (hit) => ComicDateTimePicker(
      labelText: 'Signing starts',
      value: DateTime(2026, 11, 12, 9),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ComicStat': _Part(
    (hit) => ComicStat(label: 'Issues sold', value: '1,204', onPressed: hit),
  ),
  // Its press is the Try again button under a message that was not sent.
  'ComicMessageBubble': _Part(
    (hit) => ComicMessageBubble(
      side: RawChatSide.outgoing,
      text: 'Issue',
      status: RawChatStatus.failed,
      onRetry: hit,
    ),
  ),
  'ComicListTile': _Part(
    (hit) => ComicListTile(title: const Text('Issue'), onTap: hit),
  ),
  // Its press is the copy key; with nothing to copy it has none.
  'ComicCodeBlock': _Part(
    (hit) => ComicCodeBlock('Issue 23', copyable: hit != null, onCopy: hit),
    fades: true,
  ),
  // The rows are the app's; its own button comes when the list is scrolled up.
  'ComicFollowEnd': _Part(
    (hit) => SizedBox(
      height: 200,
      child: Builder(
        builder: (context) {
          final lines = _own(ScrollController());
          return ComicFollowEnd(
            controller: lines,
            onFollowingChanged: (_) {},
            child: ListView(
              controller: lines,
              children: [ComicListTile(title: const Text('Issue'), onTap: hit)],
            ),
          );
        },
      ),
    ),
  ),
  // A slider's keys and drag.
  'ComicShares': _Part(
    (hit) => ComicShares(
      semanticLabel: 'Storage',
      parts: const [ComicShare('Photos', 84), ComicShare('Videos', 61)],
      total: 256,
      freeLabel: 'Free',
      onActivePartChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  // Without a press of the app's own it opens the image viewer.
  'ComicThumbnail': _Part(
    (hit) => AspectRatio(
      aspectRatio: 3 / 2,
      child: ComicThumbnail(
        images: [
          RawViewerImage.builder(
            (context) => const ColoredBox(color: Color(0xFF446688)),
            size: const Size(300, 200),
            title: 'A path through birch trees',
          ),
        ],
        index: 0,
        onPressed: hit,
      ),
    ),
    disables: false,
  ),
  // Its cards are picked up, not pressed.
  'ComicBoard': _Part(
    (hit) => SizedBox(
      height: 320,
      child: ComicBoard<String>(
        columns: const [
          RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
          RawBoardColumn(id: 'done', label: 'Done', items: []),
        ],
        labelOf: (item) => item,
        itemBuilder: (context, item) => Text(item),
        onMove: (_) => hit?.call(),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicSoundBars': _Part(
    (hit) => ComicSoundBars(
      levels: const [.3, .8, .5, .9],
      position: const Duration(seconds: 3),
      duration: const Duration(seconds: 9),
      onSeek: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ComicPictureCard': _Part(
    (hit) => ComicPictureCard(
      image: const AssetImage('missing'),
      title: const Text('Issue'),
      onPressed: hit,
    ),
  ),
  'ComicCover': _Part(
    (hit) => ComicCover(masthead: 'Issue', compact: true, onPressed: hit),
  ),
  'ComicCoverBox': _Part(
    (hit) => ComicCover(
      masthead: 'Issue',
      compact: true,
      issue: ComicCoverBox('12', 'pages', onPressed: hit),
    ),
  ),
  'ComicEventPanel': _Part(
    (hit) => ComicEventPanel(when: 'Friday', title: 'Reading', onPressed: hit),
  ),
  'ComicMarkPanel': _Part(
    (hit) => ComicMarkPanel(title: 'Issue', onPressed: hit),
  ),
  'ComicErrorState': _Part(
    (hit) => ComicErrorState(title: const Text('Could not load'), onRetry: hit),
  ),
  'ComicBanner': _Part(
    (hit) => ComicBanner(const Text('Saved'), onDismiss: hit),
  ),
  'ComicSnackBar': _Part(
    (hit) =>
        ComicSnackBar(const Text('Saved'), actionLabel: 'Undo', onAction: hit),
  ),
  'ComicBottomSheet': _Part(
    (hit) => SizedBox(
      height: 400,
      child: ComicBottomSheet(
        title: const Text('Details'),
        onClose: hit,
        child: const Text('The full story'),
      ),
    ),
    disables: false,
  ),
  'ComicMenu': _Part(
    (hit) => ComicMenu<String>(
      items: const [
        ComicMenuItem('save', 'Save'),
        ComicMenuItem('share', 'Share'),
      ],
      onSelected: _on(hit),
    ),
    lit: true,
  ),
  'ComicMenuAnchor': _Part(
    (hit) => ComicMenuAnchor<String>(
      items: const [ComicMenuItem('save', 'Save')],
      onSelected: _on(hit),
      builder: (context, open) =>
          ComicButton(onPressed: open, child: const Text('Open')),
    ),
    keys: false,
    disables: false,
  ),
  'ComicSelect': _Part(
    (hit) => ComicSelect<String>(
      labelText: 'Format',
      options: const [ComicSelectOption('print', 'Print')],
      onChanged: _on(hit),
    ),
    keys: false,
  ),
  'ComicSelectField': _Part(
    (hit) => ComicSelectField(value: 'Thursday', onPressed: hit),
  ),
  'ComicDisclosure': _Part(
    (hit) => ComicDisclosure(
      title: const Text('Details'),
      onExpansionChanged: _on(hit),
      child: const Text('Full story'),
    ),
    disables: false,
  ),
  'ComicTextField': _Part(
    (hit) => ComicTextField(labelText: 'Name', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicSearchField': _Part(
    (hit) => ComicSearchField(hintText: 'Search', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicCombobox': _Part(
    (hit) => ComicCombobox<String>(
      labelText: 'City',
      options: const ['Lisbon', 'London'],
      onSelected: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicInputOtp': _Part(
    (hit) => ComicInputOtp(labelText: 'Code', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicTextArea': _Part(
    (hit) => ComicTextArea(labelText: 'Notes', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicReply': _Part(
    (hit) => ComicReply(
      person: const ComicPerson(initials: 'NW'),
      onSend: hit,
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicPasswordField': _Part(
    (hit) => ComicPasswordField(labelText: 'Password', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicInputGroup': _Part(
    (hit) => ComicInputGroup(labelText: 'Price', onChanged: _on(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicRangeSlider': _Part(
    (hit) => ComicRangeSlider(
      label: 'Price',
      values: const RawRangeValues(.2, .7),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ComicCalendar': _Part(
    (hit) => ComicCalendar(
      controller: _own(
        RawCalendarController(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          initialMonth: DateTime(2026, 11),
          currentDate: DateTime(2026, 11, 9),
        ),
      ),
      onChanged: _on(hit),
    ),
    keys: false,
    disables: false,
    roving: true,
  ),
  'ComicDateRangePicker': _Part(
    (hit) => ComicDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      currentDate: DateTime(2026, 11, 9),
      onChanged: _on(hit),
    ),
    keys: false,
    disables: false,
    roving: true,
  ),
  'ComicWheelPicker': _Part(
    (hit) => ComicWheelPicker<int>(
      semanticLabel: 'Copies',
      values: const [1, 2, 3],
      value: 2,
      labelOf: (n) => '$n',
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'ComicCommand': _Part(
    (hit) => ComicCommand(
      maxHeight: 160,
      commands: [RawCommand(label: 'New issue', onPressed: () {})],
      onRun: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicDataTable': _Part(
    (hit) => ComicDataTable<String>(
      controller: _own(
        RawDataTableController<String>(
          rows: const ['Issue 12'],
          columns: [
            RawDataColumn(id: 'title', label: 'Issue', sortKey: (row) => row),
          ],
        ),
      ),
      cellBuilder: (context, row, column) => Text(row),
      onActivate: _on(hit),
    ),
    keys: false,
    disables: false,
  ),
  'ComicTreeView': _Part(
    (hit) => ComicTreeView<String>(
      controller: _own(
        RawTreeController<String>(
          roots: const ['Issue 12'],
          childrenOf: (node) => const [],
        ),
      ),
      labelOf: (node) => node,
      onActivate: _on(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicResizable': _Part(
    (hit) => SizedBox(
      height: 120,
      child: ComicResizable(
        first: const Text('Issues'),
        second: const Text('Page'),
        onChanged: _on(hit),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'ComicSwipeActions': _Part(
    (hit) => ComicSwipeActions(
      endActions: [RawSwipeAction(label: 'Delete', onPressed: () {})],
      onOpenChanged: _on(hit),
      child: ComicListTile(title: const Text('Issue 12'), onTap: hit),
    ),
  ),
  'ComicSheet': _Part(
    (hit) => ComicSheet(
      title: const Text('Filters'),
      showClose: hit != null,
      onClose: hit,
      child: const Text('Only unread'),
    ),
  ),
  // Next takes the first focus; on the one step it is Done, which ends the
  // tour.
  'ComicTour': _Part(
    (hit) => ComicTour(
      steps: const [
        ComicTourStep(title: 'All set', body: 'Take the tour from Help.'),
      ],
      step: 0,
      onStepChanged: (_) => hit?.call(),
      child: const SizedBox(),
    ),
    disables: false,
    fades: true,
  ),
  'ComicPopover': _Part(
    (hit) => ComicPopover(
      semanticLabel: 'Filters',
      anchorBuilder: (context, anchor) =>
          ComicButton(onPressed: hit, child: const Text('Filter')),
      builder: (context, close) => const Text('Only unread'),
    ),
  ),
  'ComicStatusView': _Part(
    (hit) => ComicStatusView.error(
      title: const Text('It did not load'),
      onRetry: hit,
    ),
  ),
  'ComicActionSheet': _Part(
    (hit) => ComicActionSheet<int>(
      actions: [ComicSheetAction('Share', value: 1, enabled: hit != null)],
      onSelected: (_) => hit?.call(),
    ),
    // Its cancel always closes it.
    disables: false,
    lit: true,
  ),
  'ComicButtonGroupItem': _Part(
    (hit) => ComicButtonGroup(
      semanticLabel: 'Text',
      items: [ComicButtonGroupItem('Copy', onPressed: hit)],
    ),
  ),
  'ComicSplitButton': _Part(
    (hit) => ComicSplitButton(
      const Text('Save'),
      onPressed: hit,
      actions: [
        ComicSplitAction('Save a copy', onPressed: hit == null ? null : () {}),
      ],
    ),
  ),
  // Enter and Space raise its calendar; a day chosen there calls onChanged.
  'ComicDateField': _Part(
    (hit) => ComicDateField(value: null, onChanged: _on(hit)),
    keys: false,
    raises: true,
  ),
  'ComicDatePicker': _Part(
    (hit) => ComicDatePicker(value: DateTime(2026, 11, 6), onChanged: _on(hit)),
    keys: false,
    disables: false,
  ),
  'ComicTimePicker': _Part(
    (hit) =>
        ComicTimePicker(value: const ComicTime(19, 30), onChanged: _on(hit)),
    keys: false,
  ),
  'ComicTimeRangePicker': _Part(
    (hit) => ComicTimeRangePicker(
      labelText: 'Doors',
      value: const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 17, minute: 0),
      ),
      onChanged: _on(hit),
    ),
    keys: false,
    pressable: false,
  ),
};

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

/// Public parts that take a callback, read from the library.
Set<String> _interactive() {
  final found = <String>{};
  final cls = RegExp(
    r'^class (Comic\w+)[^{]*\{(.*?)^\}',
    multiLine: true,
    dotAll: true,
  );
  final cb = RegExp(
    r'final (?:VoidCallback|ValueChanged<[^>]+>|void Function\([^)]*\))\? \w+',
  );
  for (final file in Directory(
    'lib/src/comic',
  ).listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    for (final m in cls.allMatches(file.readAsStringSync())) {
      // The text field's editor without its frame is plumbing, out of the barrel; the fields on it are here.
      if (m[1] == 'ComicBareEditor') continue;
      // A split button's menu action is data its button carries, pressed through the button's row in the table.
      if (m[1] == 'ComicSplitAction') continue;
      // A one-line field an app builds on the text field (where it carries one) is pressed through the text field's
      // row.
      if (m[1] == 'ComicInput') continue;
      // The month over a calendar is pressed through the calendar's row.
      if (m[1] == 'ComicMonthName') continue;
      if (cb.hasMatch(m[2]!)) found.add(m[1]!);
    }
  }
  return found;
}

bool _styled = false;
ComicThemeData _appearance(Brightness mode) {
  final plain = printRunTheme('offset', mode);
  if (!_styled) return plain;
  return (plain.copyWith(
    shapeScheme: comicShapeScheme.copyWith(stroke: 4),
    density: ComicDensity.compact,
    components: ComicComponentThemes(
      filledButtonStyle: ComicStyle(
        shape: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed)
              ? const StadiumBorder()
              : null,
        ),
      ),
    ),
  )).copyWith(shapes: comicRounded(8));
}

Widget _host(
  Widget child, {
  bool still = false,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  localizationsDelegates: const [
    ComicLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  builder: (context, page) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(disableAnimations: still, textScaler: TextScaler.linear(scale)),
    child: ComicHost(
      light: _appearance(Brightness.light),
      dark: _appearance(Brightness.dark),
      brightness: Brightness.light,
      child: Directionality(textDirection: direction, child: page!),
    ),
  ),
  home: Material(
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: KeyedSubtree(key: _part, child: child),
      ),
    ),
  ),
);

Future<void> _size(
  WidgetTester tester,
  double width, [
  double height = 1000,
]) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _part = ValueKey('part');

bool _focusInPart(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final part = find.byKey(_part).evaluate().single;
  var inside = false;
  focused.visitAncestorElements((e) {
    if (e == part) inside = true;
    return !inside;
  });
  return inside;
}

/// Every error a build reports, each with the library line of the widget that raised it, so a failure names its
/// place rather than only the first of several.
Future<List<String>> _faults(Future<void> Function() body) async {
  final seen = <String>[];
  final before = FlutterError.onError;
  FlutterError.onError = (d) {
    final at = RegExp(r'lib/src/[\w/]+\.dart:\d+')
        .firstMatch(d.toString())
        ?.group(0);
    seen.add(
      '${d.exceptionAsString().split('\n').first} (${at ?? 'no place'})',
    );
  };
  try {
    await body();
  } finally {
    FlutterError.onError = before;
  }
  return seen;
}

/// A word's column: narrow and tall, a word a letter per line (as pages_test).
List<String> _crushed(WidgetTester tester) => [
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText, skipOffstage: false),
  ))
    if (p.text.toPlainText().trim().length >= 8 &&
        p.size.width < 72 &&
        p.size.height > 3 * p.size.width)
      '"${p.text.toPlainText().trim()}" ${p.size.width.toStringAsFixed(0)}x${p.size.height.toStringAsFixed(0)}',
];

/// The parts popped under the keyboard's focus: a print beside the part or inside it, or a part on its own print
/// lifted off it.
int _pops(WidgetTester tester) =>
    tester.widgetList<CustomPaint>(find.byType(CustomPaint)).where((p) {
      final child = p.child;
      return p.painter?.runtimeType.toString() == '_PopPainter' ||
          p.foregroundPainter?.runtimeType.toString() == '_InsetPrint' ||
          (child is Transform &&
              !child.transformHitTests &&
              (child.transform.getTranslation().x != 0 ||
                  child.transform.getTranslation().y != 0));
    }).length;

/// The part's presses: ui_core's pressables, and the radios on Flutter's `RawRadio`.
Finder get _presses =>
    find.byWidgetPredicate((w) => w is RawButton || w is RawRadio);

/// The states [press] hands its face: a pressable's own, a radio's those it gives its [ComicPressMarks].
Set<WidgetState> _statesOf(WidgetTester tester, Finder press) {
  if (tester.widget(press) is RawButton) {
    return tester.state<RawButtonState>(press).states;
  }
  return tester
      .widget<ComicPressMarks>(
        find
            .descendant(of: press, matching: find.byType(ComicPressMarks))
            .first,
      )
      .states;
}

/// The states each of the part's presses hands its face.
List<Set<WidgetState>> _pressables(WidgetTester tester) => [
  for (var i = 0; i < _presses.evaluate().length; i++)
    _statesOf(tester, _presses.at(i)),
];

/// The widths a part and a page lay out at: a phone, a tablet upright, a small and a large desk.
const _widths = [390.0, 768.0, 1024.0, 1440.0];

/// The faces every behaviour test measures with, and the notifiers a part made, disposed after each test.
void behaviourHarness() {
  setUpAll(loadComicFonts);
  tearDown(() {
    for (final made in _made) {
      made.dispose();
    }
    _made.clear();
  });
}

/// The table's laws and the press's: every part that takes a callback is named, no part keeps a press of its own, a
/// hit in a target's margin reaches the face, a busy press takes none, and the face is handed the states.
void behaviourLaws() {
  test('every part that takes a callback is named in the table', () {
    final found = _interactive();
    // A key names its class, and after a dot the variant it draws (`ComicButton.filled`).
    final named = {for (final k in _parts.keys) k.split('.').first};
    expect(
      found.difference(named),
      isEmpty,
      reason: 'a new control: add it to the table',
    );
    expect(
      named.difference(found),
      isEmpty,
      reason: 'gone from the library: take it out',
    );
  });

  test('no part keeps a press of its own: every tap stands on ui_core\'s pressable', () {
    // The few gesture detectors left are drags (the slider, the sheet's grip, a chart's reading line), the tooltip's
    // long press, the page dots' one control (a tap goes to the nearest page, as a slider's does), and a form field's
    // label, its frame and the command palette's field row, whose tap focuses the field as ui_core's own label
    // does; none of them a press.
    final allowed = {
      'slider.dart': 1,
      'raised.dart': 1,
      'chart.dart': 1,
      'rows.dart': 1,
      'moves.dart': 1,
      'controls.dart': 1,
      // The command palette's field row, and the arrow that opens a table's row: the keys and a screen reader open it
      // by the row.
      'structure.dart': 2,
      // The words a field suggests: Tab takes them by keyboard, a tap here.
      'take_key.dart': 1,
    };
    for (final file in Directory(
      'lib/src/comic',
    ).listSync(recursive: true).whereType<File>()) {
      final name = file.uri.pathSegments.last;
      final n = RegExp(r'GestureDetector\(')
          .allMatches(file.readAsStringSync())
          .length;
      expect(
        n,
        lessThanOrEqualTo(allowed[name] ?? 0),
        reason: '$name has $n GestureDetector(s)',
      );
    }
  });

  testWidgetsOnPlatforms('a hit in the target\'s margin goes to the face', (
    tester,
  ) async {
    var hits = 0;
    // The target's sides stand outward beside the face, so the press stands where the boxes round it leave room
    // for them (at a screen's corner there is none).
    await tester.pumpWidget(
      _host(
        Center(
          child: ComicPressable(
            onPressed: () => hits++,
            semanticLabel: 'Small',
            child: const SizedBox(
              key: ValueKey('small-face'),
              width: 20,
              height: 20,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final face = tester.getRect(find.byKey(const ValueKey('small-face')));
    await tester.tapAt(face.topLeft - const Offset(10, 10));
    expect(hits, 1);
  });

  testWidgetsOnPlatforms('a busy press keeps its focus and takes no press', (
    tester,
  ) async {
    var hits = 0;
    await tester.pumpWidget(
      _host(
        ComicPressable(
          onPressed: () => hits++,
          busy: true,
          semanticLabel: 'Wait',
          child: const SizedBox(width: 60, height: 60),
        ),
      ),
    );
    await tester.pump();
    await _tab(tester);
    expect(_focusInPart(tester), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(hits, 0);
  });

  testWidgetsOnPlatforms('the face is handed the states', (tester) async {
    // Connect the pointer before mounting so the initial platform highlight
    // mode reflects the input device when FocusableActionDetector initializes.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    Set<WidgetState> seen = {};
    await tester.pumpWidget(
      _host(
        ComicPressable(
          onPressed: () {},
          semanticLabel: 'Face',
          builder: (context, states) {
            seen = states;
            return const SizedBox(
              key: ValueKey('state-face'),
              width: 60,
              height: 60,
            );
          },
        ),
      ),
    );
    await tester.pump();
    expect(seen.hovered, isFalse);
    await mouse.moveTo(
      tester.getCenter(find.byKey(const ValueKey('state-face'))),
    );
    await tester.pump();
    expect(seen.hovered, isTrue);
    await _tab(tester);
    await tester.pumpAndSettle();
    expect(
      _focusInPart(tester),
      isTrue,
      reason: '${FocusManager.instance.primaryFocus}',
    );
    expect(
      seen.focused,
      isTrue,
      reason: '${FocusManager.instance.highlightMode}: $seen',
    );
  });
}

/// Each part's behaviour, as drawn or [styled]: Tab, its pop, Enter and Space; with no callback, no focus; a hover;
/// its targets; a press under Reduce Motion; and its layout at each width.
void partBehaviours({required bool styled}) {
  group(styled ? 'styled controls' : 'as drawn controls', () {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    setUp(() {
      _styled = styled;
      // A copy waits for the system's clipboard, and a test has none.
      messenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (_) async => null,
      );
    });
    tearDown(() {
      _styled = false;
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
    for (final (index, MapEntry(key: name, value: part))
        in _parts.entries.indexed) {
      // Every run checks each part on a phone's touch and on a desk's pointer, one as drawn and the other styled,
      // turning part by part, and lays it out at one width in turn (at 2.0 text and right to left too), on that
      // width's platform. The sweep checks the rest of the platforms and the four widths; a layout is one of two, for
      // touch or for a pointer.
      final platforms = {
        (index + (styled ? 1 : 0)).isEven
            ? TargetPlatform.android
            : TargetPlatform.macOS,
      };
      final laidOut = _widths[(index + (styled ? 2 : 0)) % _widths.length];
      group(name, () {
        if (part.focus) {
          testWidgetsOnPlatforms(
            'Tab reaches it and it pops; Enter and Space press it',
            (tester) async {
              await _size(tester, 390);
              var hits = 0;
              await tester.pumpWidget(
                _host(part.build(() => hits++), still: true),
              );
              await tester.pump();
              FocusManager.instance.highlightStrategy =
                  FocusHighlightStrategy.alwaysTraditional;
              addTearDown(
                () => FocusManager.instance.highlightStrategy =
                    FocusHighlightStrategy.automatic,
              );
              final resting = _pops(tester);
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
              await tester.pump();
              expect(
                _focusInPart(tester),
                isTrue,
                reason: 'Tab did not reach $name',
              );
              if (part.pressable && !part.roving) {
                expect(
                  _pressables(tester)
                      .any((s) => s.contains(WidgetState.focused)),
                  isTrue,
                  reason: 'the focused press was not told to pop',
                );
              }
              if (part.pressable && !part.lit) {
                expect(
                  _pops(tester),
                  greaterThan(resting),
                  reason: 'it did not pop',
                );
              }
              if (part.keys) {
                await tester.sendKeyEvent(LogicalKeyboardKey.enter);
                await tester.pump();
                final afterEnter = hits;
                expect(afterEnter, greaterThan(0), reason: 'Enter did nothing');
                if (_focusInPart(tester)) {
                  await tester.sendKeyEvent(LogicalKeyboardKey.space);
                  await tester.pump();
                  expect(
                    hits,
                    greaterThan(afterEnter),
                    reason: 'Space did nothing',
                  );
                }
              }
              await tester.pumpWidget(const SizedBox());
            },
            everyday: platforms,
          );
        }

        if (part.disables) {
          testWidgetsOnPlatforms(
            'with no callback it takes no focus and its face is told',
            (tester) async {
              await _size(tester, 390);
              await tester.pumpWidget(_host(part.build(null), still: true));
              await tester.pump();
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
              await tester.pump();
              expect(
                _focusInPart(tester),
                isFalse,
                reason: 'a disabled $name took focus',
              );
              for (final s in _pressables(tester)) {
                expect(s, contains(WidgetState.disabled));
              }
            },
            everyday: platforms,
          );
        }

        if (part.pressable) {
          testWidgetsOnPlatforms('a hover reaches its face', (tester) async {
            await _size(tester, 390);
            await tester.pumpWidget(_host(part.build(() {}), still: true));
            await tester.pump();
            final first = _presses.first;
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            await mouse.addPointer(location: Offset.zero);
            addTearDown(mouse.removePointer);
            await mouse.moveTo(tester.getCenter(first));
            await tester.pump();
            expect(_statesOf(tester, first), contains(WidgetState.hovered));
          }, everyday: platforms);
        }

        if (part.pressable) {
          testWidgetsOnPlatforms('targets hold the platform minimum', (
            tester,
          ) async {
            await _size(tester, 390);

            await tester.pumpWidget(_host(part.build(() {}), still: true));
            await tester.pump();
            for (final press in _presses.evaluate()) {
              final target = find.byElementPredicate(
                (element) => identical(element, press),
              );
              // A scroll viewport clips a partly visible semantics rect.
              // Reveal the control before measuring its actual target.
              await tester.ensureVisible(target);
              await tester.pump();
              final node = tester.getSemantics(target);
              final minimum = comicTargetOf(press);
              expect(node.rect.width, greaterThanOrEqualTo(minimum));
              expect(node.rect.height, greaterThanOrEqualTo(minimum));
            }
          }, everyday: platforms);
        }

        testWidgetsOnPlatforms(
          'with animations disabled a press leaves nothing running',
          (tester) async {
            await _size(tester, 390);
            await tester.pumpWidget(_host(part.build(() {}), still: true));
            await tester.pump();
            if (part.pressable && !part.raises) {
              await tester.tap(_presses.first, warnIfMissed: false);
            }
            await tester.pump();
            await tester.pump();
            if (part.fades) {
              await tester.pump(const Duration(milliseconds: 160));
            }
            expect(tester.hasRunningAnimations, isFalse);
            expect(tester.takeException(), isNull);
          },
          everyday: platforms,
        );

        for (final width in _widths) {
          testWidgetsOnPlatforms(
            'lays out at $width, at 2.0 text, and right to left',
            (tester) async {
              await _size(tester, width, 1400);
              expect(
                await _faults(() async {
                  await tester.pumpWidget(
                    _host(part.build(() {}), still: true),
                  );
                  await tester.pump();
                }),
                isEmpty,
              );
              expect(
                await _faults(() async {
                  await tester.pumpWidget(
                    _host(part.build(() {}), still: true, scale: 2),
                  );
                  await tester.pump();
                }),
                isEmpty,
                reason: 'at 2.0 text',
              );
              expect(_crushed(tester), isEmpty, reason: 'at 2.0 text');
              expect(
                await _faults(() async {
                  await tester.pumpWidget(
                    _host(
                      part.build(() {}),
                      still: true,
                      direction: TextDirection.rtl,
                    ),
                  );
                  await tester.pump();
                }),
                isEmpty,
                reason: 'right to left',
              );
            },
            everyday: width == laidOut ? {platformAt(width)} : const {},
            across: everydayPlatforms,
          );
        }
      });
    }
  });
}

/// Every example page lays out with no exception and no crushed column at 390, 768, 1024 and 1440, at 2.0 text and
/// right to left.
void examplePageLayouts() {
  group('example pages', () {
    const nav = [
      ComicNavItem(
        label: 'Today',
        short: 'Today',
        icon: Icon(LucideIcons.house),
      ),
      ComicNavItem(
        label: 'Places',
        short: 'Places',
        icon: Icon(LucideIcons.compass),
      ),
    ];
    const brand = ComicBrand(name: 'Your name');
    final pages = <String, Widget Function()>{
      'home': () => const HomePage(),
      'agenda': () => const AgendaPage(),
      'wall': () => const WallPage(),
      'thread': () => const ThreadPage(),
      'ledger': () => const LedgerPage(),
      'method': () => const MethodPage(),
      'form': () => const FormPage(),
      'profile': () => const ProfilePage(),
    };
    for (final (index, page) in pages.entries.indexed) {
      // Every run lays each page out once, its width and its text (as set, at 2.0, right to left) in turn, on
      // that width's platform: with eight pages, every width twice, 2.0 text and right to left at a phone's
      // and a tablet's or a desk's width.
      for (final (w, width) in _widths.indexed) {
        for (final (v, (what, scale, dir)) in const [
          ('', 1.0, TextDirection.ltr),
          (' at 2.0 text', 2.0, TextDirection.ltr),
          (' right to left', 1.0, TextDirection.rtl),
        ].indexed) {
          final everyday = w == index % 4 && v == index % 3;
          testWidgetsOnPlatforms(
            '${page.key} at $width$what',
            (tester) async {
              await _size(tester, width, 900);
              tester.platformDispatcher.textScaleFactorTestValue = scale;
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(disableAnimations: true);
              addTearDown(tester.platformDispatcher.clearAllTestValues);
              expect(
                await _faults(() async {
                  await tester.pumpWidget(
                    comicApp(
                      ComicChromeScope(
                        brand: brand,
                        nav: nav,
                        active: 0,
                        child: page.value(),
                      ),
                      direction: dir,
                    ),
                  );
                  await tester.pump();
                }),
                isEmpty,
              );
              expect(_crushed(tester), isEmpty);
            },
            everyday: everyday ? {platformAt(width)} : const {},
            across: everydayPlatforms,
          );
        }
      }
    }
  });
}
