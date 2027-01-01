// Each part that takes presses takes a mouseCursor: given, it shows over
// the part (a WidgetStateMouseCursor resolved per state); null, the part's
// cursor is 1.x's, but for a number field's step buttons: a click since 3.7.0.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _help = SystemMouseCursors.help;

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF2563EB),
  textStyle: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Center(child: SizedBox(width: 600, height: 400, child: child)),
);

Widget _editable(TextEditingController controller, FocusNode focusNode) =>
    EditableText(
      controller: controller,
      focusNode: focusNode,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    );

// A part built with [cursor], where the pointer hovers ([at]), and the
// cursor it shows there with none given.
typedef _Case = ({
  Widget Function(MouseCursor? cursor) build,
  Finder Function() at,
  MouseCursor fallback,
  Future<void> Function(WidgetTester tester)? before,
});

Map<String, _Case> _cases(void Function(ChangeNotifier) own) {
  const vsync = TestVSync();
  return {
    'RawTabBar': (
      build: (cursor) {
        final controller = RawTabController(length: 2, vsync: vsync);
        own(controller);
        return RawTabBar(
          controller: controller,
          mouseCursor: cursor,
          tabs: const [
            RawTab(label: 'Inbox'),
            RawTab(label: 'Sent'),
          ],
          tabBuilder: (context, tab, details) => Text(tab.label),
        );
      },
      at: () => find.text('Sent'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawTabGroupTab': (
      build: (cursor) => RawTabGroup<String>(
        groupValue: 'a',
        onChanged: (_) {},
        child: Row(
          children: [
            RawTabGroupTab<String>(
              value: 'b',
              mouseCursor: cursor,
              builder: (context, states, _) => const Text('B'),
            ),
          ],
        ),
      ),
      at: () => find.text('B'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawSegmentedButton': (
      build: (cursor) => RawSegmentedButton<String>(
        options: const ['day', 'week'],
        selected: const {'day'},
        onSelectionChanged: (_) {},
        mouseCursor: cursor,
        itemBuilder: (context, value, states) => Text(value),
      ),
      at: () => find.text('week'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawCalendarDatePicker': (
      build: (cursor) {
        final controller = RawCalendarController(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          initialMonth: DateTime(2026, 6),
        );
        own(controller);
        return RawCalendarDatePicker(
          controller: controller,
          mouseCursor: cursor,
          dayBuilder: (context, day, states) => Text(day.label),
        );
      },
      at: () => find.text('15').first,
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawDataTable': (
      build: (cursor) {
        final controller = RawDataTableController<String>(
          rows: const ['a', 'b'],
          columns: [
            RawDataColumn<String>(id: 'n', label: 'Name', sortKey: (r) => r),
          ],
        );
        own(controller);
        return RawDataTable<String>(
          controller: controller,
          mouseCursor: cursor,
          headerBuilder: (context, column, sort, states) => Text(column.label),
          cellBuilder: (context, row, column) => Text(row),
          rowBuilder: (context, row, cells) => Row(children: cells),
        );
      },
      at: () => find.text('b'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawTree': (
      build: (cursor) {
        final controller = RawTreeController<String>(
          roots: const ['src'],
          childrenOf: (node) => const [],
        );
        own(controller);
        return RawTree<String>(
          controller: controller,
          mouseCursor: cursor,
          labelOf: (node) => node,
          rowBuilder: (context, item) => Text(item.row.node),
        );
      },
      at: () => find.text('src'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawMenuBar': (
      build: (cursor) => RawMenuBar(
        mouseCursor: cursor,
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [RawMenuEntry(label: 'New', onPressed: () {})],
          ),
        ],
        itemBuilder: (context, entry, level, states) => Text(entry.label),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
      at: () => find.text('File'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawMenuBar (a menu row)': (
      build: (cursor) => RawMenuBar(
        mouseCursor: cursor,
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [RawMenuEntry(label: 'New', onPressed: () {})],
          ),
        ],
        itemBuilder: (context, entry, level, states) => Text(entry.label),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
      at: () => find.text('New'),
      fallback: SystemMouseCursors.click,
      before: (tester) async {
        await tester.tap(find.text('File'));
        await tester.pumpAndSettle();
      },
    ),
    'RawContextMenu': (
      build: (cursor) => RawContextMenu(
        mouseCursor: cursor,
        menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
        itemBuilder: (context, entry, level, states) => Text(entry.label),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
        child: const SizedBox(width: 200, height: 100, child: Text('Report')),
      ),
      at: () => find.text('Copy'),
      fallback: SystemMouseCursors.click,
      before: (tester) async {
        await tester.tap(find.text('Report'), buttons: kSecondaryButton);
        await tester.pumpAndSettle();
      },
    ),
    'RawSelect': (
      build: (cursor) => RawSelect<String>(
        mouseCursor: cursor,
        options: const ['Small', 'Large'],
        value: 'Small',
        onChanged: (size) {},
        fieldBuilder: (context, field) => RawButton(
          onPressed: field.toggle,
          focusNode: field.focusNode,
          builder: (context, states, _) => Text(field.label ?? 'Size'),
        ),
        optionBuilder: (context, option, states) => Text(option),
      ),
      at: () => find.text('Large'),
      fallback: SystemMouseCursors.click,
      before: (tester) async {
        await tester.tap(find.text('Small'));
        await tester.pumpAndSettle();
      },
    ),
    'RawCommandPalette': (
      build: (cursor) => RawCommandPalette(
        mouseCursor: cursor,
        autofocus: false,
        commands: const [RawCommand(label: 'New file')],
        fieldBuilder: (context, field) =>
            _editable(field.controller, field.focusNode),
        itemBuilder: (context, command, states) => Text(command.label),
      ),
      at: () => find.text('New file'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawSwipeActions (an action)': (
      build: (cursor) => RawSwipeActions(
        mouseCursor: cursor,
        initiallyOpen: true,
        endActions: [RawSwipeAction(label: 'Archive', onPressed: () {})],
        actionBuilder: (context, action, details) => Text(action.label),
        child: const SizedBox(height: 48, child: Text('Message')),
      ),
      at: () => find.text('Archive'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawSwipeActions (the open row)': (
      build: (cursor) => RawSwipeActions(
        mouseCursor: cursor,
        initiallyOpen: true,
        endActions: [RawSwipeAction(label: 'Archive', onPressed: () {})],
        actionBuilder: (context, action, details) => Text(action.label),
        child: const SizedBox(height: 48, child: Text('Message')),
      ),
      at: () => find.text('Message'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawMenuRow': (
      build: (cursor) => RawMenuRow(
        onPressed: () {},
        semanticLabel: 'Rename',
        mouseCursor: cursor,
        builder: (context, states) => const Text('Rename'),
      ),
      at: () => find.text('Rename'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawSubmenuRow': (
      build: (cursor) => RawSubmenuRow(
        entry: RawMenuEntry(
          label: 'Move to',
          children: [RawMenuEntry(label: 'Archive', onPressed: () {})],
        ),
        mouseCursor: cursor,
        itemBuilder: (context, entry, level, states) => Text(entry.label),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
      at: () => find.text('Move to'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawSplitButton': (
      build: (cursor) => RawSplitButton(
        label: 'Save',
        onPressed: () {},
        mouseCursor: cursor,
        actions: [RawSplitAction(label: 'Save as', onPressed: () {})],
        buttonBuilder: (context, details) => Text(details.part.name),
        itemBuilder: (context, action, states) => Text(action.label),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
      at: () => find.text('main'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawReorderableList': (
      build: (cursor) => RawReorderableList<String>(
        items: const ['a', 'b'],
        onReorder: (from, to) {},
        mouseCursor: cursor,
        labelOf: (item) => item,
        itemBuilder: (context, item, reorder) => Row(
          children: [
            Text(item),
            reorder.buildHandle((context, states, _) => const Text('=')),
          ],
        ),
      ),
      at: () => find.text('=').first,
      fallback: SystemMouseCursors.grab,
      before: null,
    ),
    'RawCarousel': (
      build: (cursor) => RawCarousel(
        itemCount: 3,
        mouseCursor: cursor,
        itemBuilder: (context, index) => Text('Slide $index'),
      ),
      at: () => find.text('Slide 0'),
      fallback: SystemMouseCursors.basic,
      before: null,
    ),
    'RawNumberField': (
      build: (cursor) => RawNumberField(
        value: 2,
        onChanged: (value) {},
        mouseCursor: cursor,
        fieldBuilder: (context, field) => SizedBox(
          width: 80,
          child: _editable(field.controller, field.focusNode),
        ),
        buttonBuilder: (context, button) =>
            Text(button.isIncrement ? '+' : '-'),
      ),
      at: () => find.text('+'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawOtpField': (
      build: (cursor) => RawOtpField(
        length: 4,
        mouseCursor: cursor,
        slotBuilder: (context, slot) =>
            SizedBox(width: 30, height: 30, child: Text(slot.character)),
      ),
      at: () => find.byType(RawOtpField),
      fallback: SystemMouseCursors.text,
      before: null,
    ),
    'RawDateField': (
      build: (cursor) => RawDateField(
        value: DateTime(2026, 11, 16),
        onChanged: (day) {},
        mouseCursor: cursor,
        segmentBuilder: (context, details) => Text(details.text),
      ),
      at: () => find.byType(RawDateField),
      fallback: SystemMouseCursors.text,
      before: null,
    ),
    'RawTimeField': (
      build: (cursor) => RawTimeField(
        value: const RawTimeOfDay(hour: 9, minute: 30),
        onChanged: (time) {},
        mouseCursor: cursor,
        segmentBuilder: (context, details) => Text(details.text),
      ),
      at: () => find.byType(RawTimeField),
      fallback: SystemMouseCursors.text,
      before: null,
    ),
    'RawPicker': (
      build: (cursor) => RawPicker(
        mouseCursor: cursor,
        columns: (selection) => [
          RawPickerColumn(
            itemCount: 24,
            itemLabel: (index) => '$index',
            semanticLabel: 'Hour',
          ),
        ],
        selection: const [9],
        onChanged: (selection) {},
        itemExtent: 40,
        itemBuilder: (context, details) => Center(child: Text(details.label)),
      ),
      at: () => find.byType(RawPicker),
      fallback: SystemMouseCursors.grab,
      before: null,
    ),
    'RawRangeSlider': (
      build: (cursor) => RawRangeSlider(
        values: const RawRangeValues(20, 80),
        max: 100,
        onChanged: (values) {},
        mouseCursor: cursor,
        trackBuilder: (context, track) => const SizedBox(height: 4),
        thumbBuilder: (context, index, states) =>
            const SizedBox(width: 20, height: 20),
      ),
      at: () => find.byType(RawRangeSlider),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawPagination': (
      // Three keys: the middle one, page 1, under the pointer.
      build: (cursor) => Center(
        child: RawPagination(
          page: 0,
          count: 3,
          onChanged: (page) {},
          mouseCursor: cursor,
          itemBuilder: (context, details) =>
              const SizedBox(width: 32, height: 32),
        ),
      ),
      at: () => find.byType(RawPagination),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawSlider': (
      // At 0.1 the slider's middle is track, not thumb.
      build: (cursor) => RawSlider(
        value: 0.1,
        onChanged: (value) {},
        mouseCursor: cursor,
        trackBuilder: (context, details) => const SizedBox(height: 4),
        thumbBuilder: (context, details) =>
            const SizedBox(width: 20, height: 20),
      ),
      at: () => find.byType(RawSlider),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
    'RawBottomSheetDragHandle': (
      build: (cursor) => RawBottomSheetDragHandle(
        mouseCursor: cursor,
        builder: (context, states) => const SizedBox(width: 32, height: 4),
      ),
      at: () => find.byType(RawBottomSheetDragHandle),
      fallback: SystemMouseCursors.basic,
      before: null,
    ),
    'RawAdaptiveShell': (
      build: (cursor) => RawAdaptiveShell(
        mouseCursor: cursor,
        destinations: const [
          RawNavigationDestination(label: 'Home', icon: SizedBox()),
          RawNavigationDestination(label: 'Mail', icon: SizedBox()),
        ],
        selectedIndex: 0,
        onDestinationSelected: (index) {},
        destinationBuilder: (context, destination, details) =>
            Text(destination.label),
        navigationBuilder: (context, details) =>
            Row(children: details.destinations),
        body: const SizedBox(),
      ),
      at: () => find.text('Mail'),
      fallback: SystemMouseCursors.click,
      before: null,
    ),
  };
}

Future<MouseCursor?> _cursorOver(
  WidgetTester tester,
  _Case c,
  MouseCursor? given,
  List<ChangeNotifier> owned,
) async {
  await tester.pumpWidget(_host(c.build(given)));
  await tester.pumpAndSettle();
  await c.before?.call(tester);
  final gesture = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await gesture.addPointer(location: tester.getCenter(c.at()));
  await tester.pump();
  final shown = RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
    1,
  );
  await gesture.removePointer();
  await tester.pumpWidget(const SizedBox());
  for (final o in owned) {
    o.dispose();
  }
  owned.clear();
  return shown;
}

void main() {
  final owned = <ChangeNotifier>[];
  for (final MapEntry(key: name, value: c) in _cases(owned.add).entries) {
    testWidgets('$name: a given cursor shows; none, 1.x\'s', (tester) async {
      expect(await _cursorOver(tester, c, _help, owned), _help, reason: name);
      expect(
        await _cursorOver(tester, c, null, owned),
        c.fallback,
        reason: name,
      );
    });
  }

  testWidgets('a number field\'s step buttons show a click cursor, but not at '
      'their limit or turned off', (tester) async {
    Future<MouseCursor?> over(String sign, {bool enabled = true}) =>
        _cursorOver(
          tester,
          (
            build: (cursor) => RawNumberField(
              value: 5,
              min: 0,
              max: 5,
              onChanged: enabled ? (value) {} : null,
              fieldBuilder: (context, field) => SizedBox(
                width: 80,
                child: _editable(field.controller, field.focusNode),
              ),
              buttonBuilder: (context, button) =>
                  Text(button.isIncrement ? '+' : '-'),
            ),
            at: () => find.text(sign),
            fallback: SystemMouseCursors.click,
            before: null,
          ),
          null,
          owned,
        );
    expect(await over('-'), SystemMouseCursors.click);
    expect(await over('+'), SystemMouseCursors.basic);
    expect(await over('-', enabled: false), SystemMouseCursors.basic);
  });

  testWidgets('a WidgetStateMouseCursor resolves per state', (tester) async {
    final c = _cases(owned.add)['RawSegmentedButton']!;
    final byState = WidgetStateMouseCursor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? SystemMouseCursors.forbidden
          : _help,
    );
    expect(await _cursorOver(tester, c, byState, owned), _help);
    final day = (
      build: c.build,
      at: () => find.text('day'),
      fallback: c.fallback,
      before: null,
    );
    expect(
      await _cursorOver(tester, day, byState, owned),
      SystemMouseCursors.forbidden,
    );
  });
}
