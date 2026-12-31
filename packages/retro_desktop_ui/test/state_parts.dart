// Every part and its states, in one table: state_cells_test holds it to a
// law. A null cell means the state does not
// apply: a field or a slider has no pressed look of its own, and a part with
// no disabled or error state leaves that cell blank.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/press.dart';

import 'support/plain_page.dart';

void _noop() {}
void _take<T>(T _) {}

const stateNames = [
  'idle',
  'hovered',
  'pressed',
  'focused',
  'selected',
  'disabled',
  'error',
];

final _june = DateTime(2026, 6);
final _september = DateTime(2026, 9, 30);

class _Doc {
  const _Doc(this.name, this.size);
  final String name;
  final int size;
}

RawDataTableController<_Doc> _table(bool selected) {
  final controller = RawDataTableController<_Doc>(
    rows: const [_Doc('Budget', 12), _Doc('Letters', 48)],
    columns: [
      RawDataColumn<_Doc>(id: 'name', label: 'Name', sortKey: (d) => d.name),
      RawDataColumn<_Doc>(
        id: 'size',
        label: 'Size',
        numeric: true,
        sortKey: (d) => d.size,
      ),
    ],
  );
  addTearDown(controller.dispose);
  if (selected) controller.selectAll();
  return controller;
}

RawTreeController<String> _tree(bool selected) {
  final controller = RawTreeController<String>(
    roots: const ['System'],
    expanded: const ['System'],
    childrenOf: (n) => n == 'System' ? const ['Fonts', 'Sounds'] : const [],
  );
  addTearDown(controller.dispose);
  if (selected) controller.select('Fonts');
  return controller;
}

final Map<String, Widget? Function(String)> stateParts = {
  'Default button': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopButton(
          const Text('Save'),
          isDefaultAction: true,
          onPressed: s == 'disabled' ? null : _noop,
        ),
  'Line button': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopButton(
          const Text('Open'),
          onPressed: s == 'disabled' ? null : _noop,
        ),
  'Quiet button': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopButton.text(
          const Text('Cancel'),
          onPressed: s == 'disabled' ? null : _noop,
        ),
  'Danger button': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopButton(
          const Text('Delete'),
          isDefaultAction: true,
          isDestructiveAction: true,
          onPressed: s == 'disabled' ? null : _noop,
        ),
  'Icon button': (s) => s == 'error'
      ? null
      : RetroDesktopIconButton(
          const Icon(RetroDesktopGlyphs.search),
          semanticLabel: 'Search',
          selected: s == 'selected',
          onPressed: s == 'disabled' ? null : _noop,
        ),
  'Link': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopLink(
          const Text('Read more'),
          onPressed: s == 'disabled' ? null : _noop,
        ),
  'Popup': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopPopupButton(
          const Text('Medium'),
          onPressed: s == 'disabled' ? null : _noop,
        ),
  'Text field': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 240,
          child: RetroDesktopTextField(
            labelText: 'Name',
            initialValue: 'Alex Lee',
            enabled: s != 'disabled',
            errorText: s == 'error' ? 'Enter your name' : null,
          ),
        ),
  'Search field': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 240,
          child: RetroDesktopSearchField(
            hintText: 'Search files',
            enabled: s != 'disabled',
            errorText: s == 'error' ? 'Nothing found' : null,
          ),
        ),
  'Code field': (s) => s == 'selected' || s == 'pressed'
      ? null
      : RetroDesktopInputOtp(
          labelText: 'Code',
          length: 4,
          enabled: s != 'disabled',
          errorText: s == 'error' ? 'Wrong code' : null,
        ),
  'Select': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 240,
          child: RetroDesktopSelect<String>(
            labelText: 'Size',
            value: 'm',
            options: const [
              RetroDesktopOption('s', 'Small'),
              RetroDesktopOption('m', 'Medium'),
            ],
            onChanged: s == 'disabled' ? null : _take,
            errorText: s == 'error' ? 'Pick a size' : null,
          ),
        ),
  'Checkbox': (s) => RetroDesktopCheckbox(
    semanticLabel: 'Remember me',
    value: s == 'selected',
    isError: s == 'error',
    onChanged: s == 'disabled' ? null : _take,
  ),
  'Radio group': (s) => RetroDesktopRadioGroup<int>(
    labelText: 'Delivery',
    value: s == 'selected' ? 1 : null,
    errorText: s == 'error' ? 'Choose one' : null,
    onChanged: s == 'disabled' ? null : _take,
    options: const [
      RetroDesktopRadio(1, 'Standard'),
      RetroDesktopRadio(2, 'Express'),
    ],
  ),
  'Switch': (s) => s == 'error'
      ? null
      : RetroDesktopSwitch(
          semanticLabel: 'Wi-Fi',
          value: s == 'selected',
          onChanged: s == 'disabled' ? null : _take,
        ),
  'Chip': (s) => s == 'error'
      ? null
      : RetroDesktopChip(
          const Text('Draft'),
          selected: s == 'selected',
          isEnabled: s != 'disabled',
          onPressed: _noop,
        ),
  'Segmented': (s) => s == 'error' || s == 'selected'
      ? null
      : RetroDesktopSegmentedButton<String>(
          label: const Text('View'),
          value: 'b',
          onChanged: s == 'disabled' ? null : _take,
          segments: const [
            RetroDesktopButtonSegment('a', 'List'),
            RetroDesktopButtonSegment('b', 'Grid'),
            RetroDesktopButtonSegment('c', 'Columns'),
          ],
        ),
  'Slider': (s) => s == 'error' || s == 'selected'
      ? null
      : SizedBox(
          width: 240,
          child: RetroDesktopSlider(
            label: const Text('Volume'),
            value: .4,
            onChanged: s == 'disabled' ? null : _take,
          ),
        ),
  'Stepper': (s) => s == 'error' || s == 'selected'
      ? null
      : RetroDesktopNumberField(
          labelText: 'Copies',
          value: 3,
          max: 9,
          onChanged: s == 'disabled' ? null : _take,
        ),
  'Folder tabs': (s) => s == 'error' || s == 'selected'
      ? null
      : SizedBox(
          width: 300,
          child: RetroDesktopTabBar(
            tabs: const [Text('Mail'), Text('Files'), Text('Notes')],
            onChanged: s == 'disabled' ? null : _take,
          ),
        ),
  'Pagination': (s) => s == 'error' || s == 'selected'
      ? null
      : RetroDesktopPagination(
          count: 5,
          page: 2,
          onChanged: s == 'disabled' ? null : _take,
        ),
  'Rating': (s) => s == 'error' || s == 'selected'
      ? null
      : RetroDesktopRating(
          semanticLabel: 'Rating',
          value: 3,
          onChanged: _take,
          enabled: s != 'disabled',
        ),
  'List row': (s) => s == 'error'
      ? null
      : SizedBox(
          width: 300,
          child: RetroDesktopListTile(
            title: const Text('Project notes'),
            subtitle: const Text('Edited today'),
            selected: s == 'selected',
            onPressed: _noop,
            enabled: s != 'disabled',
          ),
        ),
  // The rest of the set.
  'Button group': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopButtonGroup(
          semanticLabel: 'Week',
          items: [
            for (final word in const ['Previous', 'Today', 'Next'])
              RetroDesktopButtonGroupItem(
                label: word,
                onPressed: s == 'disabled' ? null : _noop,
              ),
          ],
        ),
  'Toggle group': (s) => s == 'error'
      ? null
      : RetroDesktopToggleGroup<String>(
          semanticLabel: 'Style',
          values: const ['Bold', 'Italic', 'Underline'],
          selected: s == 'selected' ? const {'Bold'} : const {},
          labelOf: (v) => v,
          multiple: true,
          allowEmpty: true,
          onChanged: s == 'disabled' ? null : _take,
        ),
  'Split button': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopSplitButton(
          label: const Text('Save'),
          onPressed: s == 'disabled' ? null : _noop,
          actions: const [RawSplitAction(label: 'Save as', onPressed: _noop)],
        ),
  'Text area': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 280,
          child: RetroDesktopTextArea(
            labelText: 'Notes',
            initialValue: 'For the next reader',
            enabled: s != 'disabled',
            errorText: s == 'error' ? 'Too long' : null,
          ),
        ),
  'Password field': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 280,
          child: RetroDesktopPasswordField(
            labelText: 'Password',
            enabled: s != 'disabled',
            errorText: s == 'error' ? 'Too short' : null,
          ),
        ),
  'Input group': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 300,
          child: RetroDesktopInputGroup(
            labelText: 'Site',
            prefix: 'https://',
            suffix: '.example.com',
            hintText: 'studio',
            enabled: s != 'disabled',
            errorText: s == 'error' ? 'Taken' : null,
          ),
        ),
  'Form field': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 280,
          child: RetroDesktopFormField(
            labelText: 'Email',
            helperText: 'The receipt goes here',
            required: true,
            enabled: s != 'disabled',
            errorText: s == 'error' ? 'Enter your email' : null,
            child: RetroDesktopTextField(
              hintText: 'name@example.com',
              enabled: s != 'disabled',
            ),
          ),
        ),
  'Combobox': (s) => s == 'selected' || s == 'pressed'
      ? null
      : SizedBox(
          width: 280,
          child: RetroDesktopCombobox<String>(
            labelText: 'Country',
            hintText: 'Type a country',
            options: const ['Austria', 'Belgium'],
            enabled: s != 'disabled',
            errorText: s == 'error' ? 'Pick a country' : null,
            onSelected: _take,
          ),
        ),
  'Range slider': (s) => s == 'selected' || s == 'pressed' || s == 'error'
      ? null
      : SizedBox(
          width: 280,
          child: RetroDesktopRangeSlider(
            label: const Text('Price'),
            values: const RawRangeValues(20, 80),
            max: 100,
            onChanged: s == 'disabled' ? null : _take,
          ),
        ),
  'Calendar': (s) => s == 'disabled' || s == 'error'
      ? null
      : SizedBox(
          width: 320,
          child: RetroDesktopCalendar(
            controller: _owned(
              RawCalendarController(
                firstDate: _june,
                lastDate: _september,
                selectedDate: s == 'selected' ? DateTime(2026, 6, 14) : null,
                currentDate: DateTime(2026, 6, 10),
              ),
            ),
          ),
        ),
  'Date range': (s) => s == 'disabled' || s == 'error'
      ? null
      : SizedBox(
          width: 320,
          child: RetroDesktopDateRangePicker(
            labelText: 'Stay',
            firstDate: _june,
            lastDate: _september,
            initialMonth: _june,
            value: s == 'selected'
                ? RawDateRange(DateTime(2026, 6, 14), DateTime(2026, 6, 18))
                : null,
            onChanged: _take,
          ),
        ),
  'Colour picker': (s) => s == 'idle' || s == 'hovered' || s == 'focused'
      ? SizedBox(
          width: 280,
          child: RetroDesktopColorPicker(
            controller: _owned(RawColorController(const Color(0xff3366cc))),
          ),
        )
      : null,
  'Menu bar': (s) => s == 'selected' || s == 'error'
      ? null
      : RetroDesktopMenuBar(
          menus: [
            for (final word in const ['File', 'Edit'])
              RawMenuEntry(
                label: word,
                // A menu with nothing in it is unavailable.
                children: s == 'disabled'
                    ? const []
                    : [const RawMenuEntry(label: 'New', onPressed: _noop)],
              ),
          ],
        ),
  'Data table': (s) => s == 'disabled' || s == 'error'
      ? null
      : SizedBox(
          width: 420,
          child: RetroDesktopDataTable<_Doc>(
            controller: _table(s == 'selected'),
            cellText: (d, c) => c.id == 'name' ? d.name : '${d.size} KB',
          ),
        ),
  'Tree': (s) => s == 'disabled' || s == 'error'
      ? null
      : SizedBox(
          width: 280,
          child: RetroDesktopTreeView<String>(
            semanticLabel: 'Folders',
            controller: _tree(s == 'selected'),
            labelOf: (n) => n,
          ),
        ),
  'Scroll area': (s) => s == 'idle' || s == 'hovered'
      ? SizedBox(
          width: 280,
          height: 120,
          child: Builder(
            builder: (context) {
              final controller = ScrollController();
              addTearDown(controller.dispose);
              return RetroDesktopScrollArea(
                controller: controller,
                semanticLabel: 'Files',
                child: ListView(
                  controller: controller,
                  children: [
                    for (var i = 1; i <= 12; i++)
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text('Document $i'),
                      ),
                  ],
                ),
              );
            },
          ),
        )
      : null,
  'Resizable': (s) => s == 'idle' || s == 'hovered' || s == 'focused'
      ? const SizedBox(
          width: 320,
          height: 120,
          child: RetroDesktopResizable(
            minFirst: 60,
            minSecond: 60,
            first: Center(child: Text('Folders')),
            second: Center(child: Text('Files')),
          ),
        )
      : null,
  'Reorderable': (s) => s == 'idle' || s == 'hovered' || s == 'focused'
      ? SizedBox(
          width: 280,
          child: RetroDesktopReorderableListView<String>(
            items: const ['Fonts', 'Sounds'],
            labelOf: (i) => i,
            itemBuilder: (context, i) => Text(i),
            onReorder: (from, to) {},
          ),
        )
      : null,
  'Timeline': (s) => s == 'idle'
      ? const RetroDesktopTimeline(
          entries: [
            RetroDesktopTimelineEntry('Ordered', time: '9:02', done: true),
            RetroDesktopTimelineEntry('Packed', current: true),
            RetroDesktopTimelineEntry('Delivered'),
          ],
        )
      : null,
  'Tag': (s) => s == 'idle'
      ? const RetroDesktopTag(Text('Draft'), icon: Icon(RetroDesktopGlyphs.tag))
      : null,
  'Status view': (s) => s == 'idle'
      ? const SizedBox(
          width: 320,
          child: RetroDesktopStatusView(
            status: RetroDesktopStatus.error,
            title: Text('Could not load'),
            onRetry: _noop,
          ),
        )
      : null,
  'Sheet': (s) => s == 'idle' || s == 'hovered' || s == 'focused'
      ? const SizedBox(
          width: 320,
          height: 180,
          child: RetroDesktopSheet(
            title: Text('Filters'),
            onClose: _noop,
            child: Text('Kind and date'),
          ),
        )
      : null,
  'Action sheet': (s) => s == 'selected' || s == 'error' || s == 'disabled'
      ? null
      : const SizedBox(
          width: 320,
          child: RetroDesktopActionSheet(
            title: Text('Budget'),
            actions: [
              RetroDesktopActionSheetAction('Duplicate', onPressed: _noop),
              RetroDesktopActionSheetAction(
                'Delete',
                destructive: true,
                onPressed: _noop,
              ),
            ],
            cancelLabel: Text('Cancel'),
            onCancel: _noop,
          ),
        ),
  'Popover': (s) => s == 'selected' || s == 'error' || s == 'disabled'
      ? null
      : RetroDesktopPopover(
          label: const Text('Share'),
          content: (context) => const Text('Anyone with the link can read it.'),
        ),
  'Line chart': (s) => s == 'idle' ? _chart(RetroDesktopLineChart.new) : null,
  'Bar chart': (s) => s == 'idle' ? _chart(RetroDesktopBarChart.new) : null,
  'Area chart': (s) => s == 'idle' ? _chart(RetroDesktopAreaChart.new) : null,
  'Pie chart': (s) => s == 'idle' ? _chart(RetroDesktopPieChart.new) : null,
};

Widget _chart(
  Widget Function({
    required String semanticLabel,
    required List<RetroDesktopChartSeries> series,
    List<String> labels,
    double height,
  })
  make,
) => SizedBox(
  width: 320,
  child: make(
    semanticLabel: 'Visits',
    labels: const ['Mon', 'Tue', 'Wed', 'Thu'],
    height: 140,
    series: const [
      RetroDesktopChartSeries('Visits', [9, 15, 22, 12]),
    ],
  ),
);

/// A cell on its own, on the window's grey, and its boundary: what the sheets
/// save and the law compares.
Future<GlobalKey> pumpStateHost(
  WidgetTester tester,
  RetroDesktopThemeData theme,
  Widget child,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      debugShowCheckedModeBanner: false,
      builder: (context, app) => RetroDesktopTheme(data: theme, child: app!),
      home: Builder(
        builder: (context) => ColoredBox(
          color: RetroDesktopTheme.of(context).colors.platinum,
          child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: RetroDesktopTheme.of(context).colors.platinum,
                child: Padding(padding: const EdgeInsets.all(12), child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

/// Where the pointer goes on a part whose first control is not where a press
/// shows: the stepper's field takes no press look (its step buttons do), and
/// the rating's stars are ui_core's RawRating, not pressables (a held star
/// darkens).
final Map<String, Finder Function()> statePressTargets = {
  'Stepper': () => find.byIcon(RetroDesktopGlyphs.plus),
  'Rating': () => find
      .descendant(
        of: find.byType(RetroDesktopRating),
        matching: find.byType(RetroDesktopPixelPaint),
      )
      .at(1),
  // A radio group's options are Flutter's RawRadio, not pressables (its
  // disabled cell has one too, unpressed).
  'Radio group': () => find.byWidgetPredicate((w) => w is RawRadio).first,
};

/// Puts what is on screen into [state]: the pointer over or down on the part's
/// first control (or on [on]), or the Tab key's focus. The other states are in
/// the widget. Returns the gesture to lift afterwards, if one is down.
Future<TestGesture?> enterState(
  WidgetTester tester,
  String state,
  TestGesture mouse, {
  Finder? on,
}) async {
  final field = find.byType(EditableText);
  final press = find.byWidgetPredicate(
    (w) =>
        w is RetroDesktopPressable &&
        (w.onPressed != null || w.onLongPress != null),
  );
  final raw = find.byWidgetPredicate(
    (w) =>
        w is RawButton &&
        (w.enabled ?? (w.onPressed != null || w.onLongPress != null)),
  );
  final target =
      on ??
      (field.evaluate().isNotEmpty
          ? field.first
          : press.evaluate().isNotEmpty
          ? press.first
          : raw.evaluate().isNotEmpty
          ? raw.first
          : null);
  if (state == 'focused') {
    // Keyboard focus as a person gets it: the Tab key, which moves to the
    // part's first stop and turns the traditional highlight on.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return null;
  }
  if (target == null) return null;
  final at = tester.getCenter(target);
  switch (state) {
    case 'hovered':
      await mouse.moveTo(at);
      await tester.pump(const Duration(milliseconds: 200));
      return null;
    case 'pressed':
      final down = await tester.startGesture(at);
      await tester.pump(kPressTimeout);
      await tester.pump(const Duration(milliseconds: 100));
      return down;
  }
  return null;
}

/// The boundary at [key], for the sheets and the law.
RenderRepaintBoundary stateBoundary(GlobalKey key) =>
    key.currentContext!.findRenderObject()! as RenderRepaintBoundary;

/// [controller], disposed when the test that built it ends.
C _owned<C extends ChangeNotifier>(C controller) {
  addTearDown(controller.dispose);
  return controller;
}
