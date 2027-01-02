// The checks that every design system shares: pages, sheets, tables, and what
// opens over them.
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:mac_os_9_ui/src/parts/field_button.dart';
import 'package:ui_core_test/avatar_group.dart';
import 'package:ui_core_test/contents.dart';
import 'package:ui_core_test/enter_in_field.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/figures.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/hint.dart';
import 'package:ui_core_test/key_signs.dart';
import 'package:ui_core_test/message_in_view.dart';
import 'package:ui_core_test/named_date_ranges.dart';
import 'package:ui_core_test/page_keyboard.dart';
import 'package:ui_core_test/page_time.dart';
import 'package:ui_core_test/panel_theme.dart';
import 'package:ui_core_test/reading_order.dart';
import 'package:ui_core_test/sheet.dart';
import 'package:ui_core_test/swipe_back.dart';
import 'package:ui_core_test/tooltip.dart';

Widget _app(Widget home) => MacOs9App(home: home);

const _places = [
  MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.home), label: 'Home'),
  MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.file), label: 'Files'),
];

MacOs9Scaffold _frame(Widget body, {required bool bar}) => MacOs9Scaffold(
  navigationBar: bar
      ? MacOs9NavigationBar(
          destinations: _places,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        )
      : null,
  body: SafeArea(child: body),
);

MacOs9ThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? MacOs9ThemeData.dark()
    : MacOs9ThemeData.light();

MacOs9DateRange? _own(RawDateRange? range) => range == null
    ? null
    : MacOs9DateRange(start: range.start, end: range.end ?? range.start);

const _series = [
  MacOs9ChartSeries(
    label: 'Photos',
    points: [
      MacOs9ChartPoint(0, 1),
      MacOs9ChartPoint(1, 3),
      MacOs9ChartPoint(2, 2),
    ],
  ),
];

Future<void> _actions(BuildContext context, List<String> rows) =>
    showMacOs9ActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) MacOs9SheetAction(row, onPressed: () {}),
      ],
    );

Future<void> _sheet(BuildContext context, WidgetBuilder builder) =>
    showMacOs9BottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    );

void main() {
  setUpAll(macOs9LoadFonts);

  testAvatarGroup(
    app: _app,
    group: (people, size) => MacOs9AvatarGroup(
      max: people.length - 2,
      children: [
        for (final person in people)
          MacOs9Avatar(initials: person.initials, size: size),
      ],
    ),
  );

  testContents(
    app: _app,
    contents: (page) => MacOs9Contents(child: page),
    heading: (title) => MacOs9SectionHeader(title: Text(title)),
    pagePadding: 16,
  );

  testEnterKeepsField(
    app: _app,
    fields: {
      'a combobox': () => MacOs9Combobox<String>(
        options: const ['Hall', 'Garden'],
        onSelected: (_) {},
      ),
      'a tag input': () => MacOs9TagInput<String>(
        options: const ['Hall', 'Garden'],
        values: const [],
        onChanged: (_) {},
      ),
    },
  );

  testFieldMenu(
    app: _app,
    field: (controller) => MacOs9TextField(controller: controller),
  );

  testHeldKeys(
    app: _app,
    once: {
      'button': (act) =>
          MacOs9Button(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => MacOs9Checkbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => MacOs9Switch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) =>
          MacOs9ListTile(title: const Text('Letters'), onPressed: act),
    },
    again: {
      'number field': (act) => MacOs9NumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );

  testHint(
    app: _app,
    field: (hint, minLines, maxLines) =>
        MacOs9TextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );

  testKeySigns(
    app: _app,
    ownTypeface: (home) => MacOs9App(
      theme: MacOs9ThemeData.light().copyWith(
        textTheme: MacOs9TextTheme.standard().copyWith(
          body: MacOs9TextTheme.standard().body.copyWith(fontFamily: 'Mine'),
        ),
      ),
      home: home,
    ),
    parts: () => [const MacOs9Kbd('⌘')],
  );

  testMessageInView(
    app: _app,
    messageFields: {
      'a text field': (words) => MacOs9TextField(
        controller: words,
        hintText: 'Message',
        minLines: 1,
        maxLines: 6,
      ),
    },
  );

  testNamedDateRanges(
    app: (child, direction) => MacOs9App(
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: child,
    ),
    calendar: (tested) => MacOs9Calendar.range(
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      selectedRange: _own(tested.value),
      onRangeChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
      namedRanges: tested.namedRanges,
    ),
    field: (tested) => MacOs9DateRangePicker(
      labelText: 'Period',
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      value: _own(tested.value),
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
      namedRanges: tested.namedRanges,
    ),
    opener: find.byType(MacOs9FieldButton),
  );

  testPageKeyboard(
    app: _app,
    page: (body) => _frame(body, bar: false),
    overTabBar: (body) => _frame(body, bar: true),
    field: const MacOs9TextField(labelText: 'Comment'),
  );
  testSheetKeyboard(
    app: _app,
    open: _sheet,
    field: const MacOs9TextField(labelText: 'Comment'),
  );

  testPageTime(
    app: MacOs9App.new,
    route: (builder) => MacOs9PageRoute<void>(builder: builder),
  );
  testSwipeBack(
    app: MacOs9App.new,
    route: (builder) => MacOs9PageRoute<void>(builder: builder),
  );

  testPanelTheme(
    app: (brightness, home) => MacOs9App(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        MacOs9Theme(data: _theme(brightness), child: child),
    card: (child) => MacOs9Card(title: const Text('Card'), child: child),
    panels: {
      'a dialog': (context, words) => showMacOs9Dialog<void>(
        context: context,
        builder: (context) =>
            MacOs9Dialog(title: const Text('Title'), child: Text(words)),
      ),
      'a sheet': (context, words) => showMacOs9BottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showMacOs9SideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showMacOs9ActionSheet(
        context: context,
        actions: [MacOs9SheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showMacOs9CommandPalette(
        context,
        commands: [
          MacOs9Command(label: 'Rename', onPressed: () {}),
          MacOs9Command(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showMacOs9ImageViewer(
        context,
        images: [
          RawViewerImage.builder(
            (context) => const SizedBox.expand(),
            size: const Size(100, 80),
            title: words,
          ),
        ],
      ),
    },
    controls: {
      'a menu': (words) => MacOs9Menu(
        entries: [MacOs9MenuEntry(label: words, onPressed: () {})],
        builder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );

  testBarReadFirst(
    app: _app,
    page: (title, actions, body) => MacOs9Scaffold(
      appBar: MacOs9AppBar(title: Text(title), actions: actions),
      body: SingleChildScrollView(child: body),
    ),
  );

  testSheetPlace(
    app: _app,
    open: _sheet,
    field: (controller, focus) => MacOs9TextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );
  testActionSheetPlace(app: _app, open: _actions);
  testSheetOverBar(
    app: _app,
    overBar: (body) => _frame(body, bar: true),
    open: _sheet,
    openActions: _actions,
  );

  testTooltip(
    app: _app,
    tooltip: (message, child) => MacOs9Tooltip(message: message, child: child),
    iconButton: (name) => MacOs9Tooltip(
      message: name,
      child: MacOs9IconButton(
        icon: const MacOs9Icon(MacOs9Icons.edit),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );

  testFigures(
    app: (child, {required brightness, required locale}) => MacOs9App(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: macOs9LoadFonts,
    parts: {
      'one-time code': () => const MacOs9OtpField(labelText: 'Code'),
      'avatar group': () => const MacOs9AvatarGroup(
        max: 3,
        children: [
          MacOs9Avatar(initials: 'AD'),
          MacOs9Avatar(initials: 'BL'),
          MacOs9Avatar(initials: 'CM'),
          MacOs9Avatar(initials: 'DR'),
          MacOs9Avatar(initials: 'EY'),
          MacOs9Avatar(initials: 'FB'),
        ],
      ),
      'line chart': () => const MacOs9LineChart(
        series: _series,
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const MacOs9AreaChart(
        series: _series,
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const MacOs9BarChart(
        values: [1, 3, 2],
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'scatter chart': () =>
          const MacOs9ScatterChart(series: _series, semanticLabel: 'Storage'),
      'pie chart': () => const MacOs9PieChart(
        slices: [
          MacOs9PieSlice(label: 'Photos', value: 40),
          MacOs9PieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'counter': () => const MacOs9Counter(value: 1284),
      'gauge': () => const MacOs9Gauge(value: .4),
      'heatmap': () => const MacOs9Heatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'meter': () => const MacOs9Meter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const MacOs9Meter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () => MacOs9NumberField(value: 12, onChanged: (_) {}),
      'pagination': () =>
          MacOs9Pagination(page: 2, pageCount: 12, onChanged: (_) {}),
      'range slider': () => MacOs9RangeSlider(
        values: const MacOs9RangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => MacOs9Rating(value: 3, onChanged: (_) {}),
      'slider': () =>
          MacOs9Slider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'calendar': () => MacOs9Calendar(
        selectedDate: DateTime(2026, 6, 18),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onDateChanged: (_) {},
      ),
      'date field': () =>
          MacOs9DateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => MacOs9DatePicker(
        value: DateTime(2026, 6, 18, 9, 15),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        showTime: true,
        onChanged: (_) {},
      ),
      'schedule': () {
        final controller = RawScheduleController(date: DateTime(2026, 6, 18));
        addTearDown(controller.dispose);
        return MacOs9Schedule<RawScheduleSlot>(
          events: [
            RawScheduleSlot(
              DateTime(2026, 6, 18, 9),
              DateTime(2026, 6, 18, 11),
            ),
          ],
          controller: controller,
          slotOf: (slot) => slot,
          labelOf: (_) => 'Visit',
        );
      },
      'step progress': () => const MacOs9StepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
    },
  );
}
