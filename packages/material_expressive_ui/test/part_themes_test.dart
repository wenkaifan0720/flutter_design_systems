/// The parts given a theme of their own in 2.0 (sections, records,
/// wayfinding, panes, pickers, groups): each draws its theme's slots, and an
/// instance `style` sits over the theme.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

const Color _red = Color(0xFFB3261E);
const Color _blue = Color(0xFF00658E);

final ExpressiveThemeData _base = ExpressiveThemeData.baseline(
  Brightness.light,
);

ExpressiveComponentThemeData _ink(Color color) => ExpressiveComponentThemeData(
  foregroundColor: WidgetStatePropertyAll<Color?>(color),
);

ExpressiveComponentThemeData _ground(Color color) =>
    ExpressiveComponentThemeData(
      backgroundColor: WidgetStatePropertyAll<Color?>(color),
    );

ExpressiveComponentThemeData _edge(Color color) => ExpressiveComponentThemeData(
  side: WidgetStatePropertyAll<BorderSide?>(BorderSide(color: color)),
);

Widget _host(Widget part, ExpressiveThemeData theme) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, app) =>
      ExpressiveHost(theme: theme, brightness: Brightness.light, child: app!),
  home: Center(child: SizedBox(width: 400, child: part)),
);

Color? _textInk(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(find.text(text).first)
    .text
    .style
    ?.color;

/// Whether a box under [part] paints [color] (as its fill or its edge).
bool _paints(WidgetTester tester, Type part, Color color) {
  final under = find.descendant(
    of: find.byType(part),
    matching: find.byWidgetPredicate((_) => true),
  );
  for (final element in under.evaluate()) {
    final widget = element.widget;
    if (widget is ColoredBox && widget.color == color) return true;
    if (widget is ExpressiveSurface &&
        (widget.color == color || widget.side.color == color)) {
      return true;
    }
    if (widget is DecoratedBox) {
      final decoration = widget.decoration;
      if (decoration is ShapeDecoration) {
        if (decoration.color == color) return true;
        final shape = decoration.shape;
        if (shape is OutlinedBorder && shape.side.color == color) return true;
      }
      if (decoration is BoxDecoration && decoration.color == color) return true;
    }
  }
  return false;
}

/// Pumps [part] with its theme set to [slots] in red, then with an
/// instance style in blue over it, and reads each with [reads].
Future<void> _themeThenStyle(
  WidgetTester tester, {
  required ExpressiveThemeData Function(ExpressiveComponentThemeData) theme,
  required ExpressiveComponentThemeData Function(Color) slots,
  required Widget Function(ExpressiveComponentThemeData? style) part,
  required bool Function(WidgetTester tester, Color color) reads,
}) async {
  await tester.pumpWidget(_host(part(null), theme(slots(_red))));
  await tester.pumpAndSettle();
  expect(reads(tester, _red), isTrue, reason: 'the theme reaches the part');
  await tester.pumpWidget(_host(part(slots(_blue)), theme(slots(_red))));
  await tester.pumpAndSettle();
  expect(reads(tester, _blue), isTrue, reason: 'the style sits over it');
  expect(reads(tester, _red), isFalse, reason: 'and the theme gives way');
}

bool Function(WidgetTester, Color) _inkOf(String text) =>
    (tester, color) => _textInk(tester, text) == color;

void main() {
  test('every new part theme is empty by default', () {
    for (final slots in <ExpressiveComponentThemeData>[
      _base.sectionHeaderTheme,
      _base.dividerTheme,
      _base.listSectionTheme,
      _base.statTheme,
      _base.timelineTheme,
      _base.descriptionListTheme,
      _base.buttonGroupTheme,
      _base.toggleGroupTheme,
      _base.breadcrumbTheme,
      _base.paginationTheme,
      _base.scrollAreaTheme,
      _base.sheetTheme,
      _base.dataTableTheme,
      _base.fileUploadTheme,
      _base.colorPickerTheme,
      _base.menuBarTheme,
      _base.multiSelectTheme,
      _base.calendarTheme,
    ]) {
      expect(slots.isEmpty, isTrue);
    }
  });

  test('the theme carries, compares and lerps a part theme', () {
    final themed = _base.copyWith(timelineTheme: _ink(_red));
    expect(themed.timelineTheme.foregroundColor!.resolve({}), _red);
    expect(themed, isNot(_base));
    expect(themed, _base.copyWith(timelineTheme: _ink(_red)));
    final half = ExpressiveThemeData.lerp(
      _base.copyWith(timelineTheme: _ink(_red)),
      _base.copyWith(timelineTheme: _ink(_blue)),
      1,
    );
    expect(half.timelineTheme.foregroundColor!.resolve({}), _blue);
  });

  testWidgets(
    'section header',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(sectionHeaderTheme: slots),
      slots: _ink,
      part: (style) =>
          ExpressiveSectionHeader(const Text('Head'), style: style),
      reads: _inkOf('Head'),
    ),
  );

  testWidgets(
    'divider',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(dividerTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveDivider(style: style),
      reads: (tester, color) => _paints(tester, ExpressiveDivider, color),
    ),
  );

  testWidgets(
    'list section footer',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(listSectionTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveListSection(
        footer: const Text('Foot'),
        style: style,
        children: const <Widget>[Text('Row')],
      ),
      reads: _inkOf('Foot'),
    ),
  );

  testWidgets(
    'stat ground',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(statTheme: slots),
      slots: _ground,
      part: (style) =>
          ExpressiveStat(label: const Text('Sales'), value: 42, style: style),
      reads: (tester, color) => _paints(tester, ExpressiveStat, color),
    ),
  );

  testWidgets(
    'timeline title',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(timelineTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveTimeline(
        style: style,
        entries: const <ExpressiveTimelineEntry>[
          ExpressiveTimelineEntry(title: Text('Placed')),
        ],
      ),
      reads: _inkOf('Placed'),
    ),
  );

  testWidgets(
    'description list value',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(descriptionListTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveDescriptionList(
        style: style,
        items: const <ExpressiveDescriptionItem>[
          ExpressiveDescriptionItem(Text('Order'), Text('#4821')),
        ],
      ),
      reads: _inkOf('#4821'),
    ),
  );

  testWidgets(
    'button group: its buttons take its style',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(buttonGroupTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveButtonGroup(
        style: style,
        children: <Widget>[
          ExpressiveTextButton(onPressed: () {}, child: const Text('Day')),
        ],
      ),
      reads: _inkOf('Day'),
    ),
  );

  testWidgets(
    'toggle group segments',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(toggleGroupTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveToggleGroup<int>(
        style: style,
        value: 1,
        onChanged: (_) {},
        segments: const <ExpressiveButtonSegment<int>>[
          ExpressiveButtonSegment<int>(1, Text('One')),
          ExpressiveButtonSegment<int>(2, Text('Two')),
        ],
      ),
      reads: _inkOf('Two'),
    ),
  );

  testWidgets(
    'breadcrumb: the current step and its ancestors',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(breadcrumbTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveBreadcrumb(
        style: style,
        items: <ExpressiveBreadcrumbItem>[
          ExpressiveBreadcrumbItem(const Text('Home'), onPressed: () {}),
          const ExpressiveBreadcrumbItem(Text('Here')),
        ],
      ),
      reads: (tester, color) =>
          _textInk(tester, 'Here') == color &&
          _textInk(tester, 'Home') == color,
    ),
  );

  testWidgets(
    'pagination pages',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(paginationTheme: slots),
      slots: _ink,
      part: (style) => ExpressivePagination(
        page: 1,
        pageCount: 3,
        onChanged: (_) {},
        style: style,
      ),
      reads: (tester, color) =>
          _textInk(tester, '1') == color && _textInk(tester, '2') == color,
    ),
  );

  testWidgets(
    'sheet title',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(sheetTheme: slots),
      slots: _ink,
      part: (style) => SizedBox(
        height: 400,
        child: ExpressiveSheet(
          title: const Text('Filters'),
          style: style,
          child: const Text('Body'),
        ),
      ),
      reads: _inkOf('Filters'),
    ),
  );

  testWidgets(
    'file upload area',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(fileUploadTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveFileUpload(
        labelText: 'Drop files',
        onBrowse: () {},
        style: style,
      ),
      reads: _inkOf('Drop files'),
    ),
  );

  testWidgets(
    'color picker swatch edge',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(colorPickerTheme: slots),
      slots: _edge,
      part: (style) => ExpressiveColorPicker(
        value: const Color(0xFF6750A4),
        onChanged: (_) {},
        showHex: false,
        style: style,
      ),
      reads: (tester, color) => _paints(tester, ExpressiveColorPicker, color),
    ),
  );

  testWidgets(
    'menu bar titles',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(menuBarTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveMenuBar(
        style: style,
        menus: <ExpressiveMenuBarEntry>[
          ExpressiveMenuBarEntry(
            'File',
            children: <ExpressiveMenuBarEntry>[
              ExpressiveMenuBarEntry('New', onPressed: () {}),
            ],
          ),
        ],
      ),
      reads: _inkOf('File'),
    ),
  );

  testWidgets(
    'multi-select field edge',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(multiSelectTheme: slots),
      slots: _edge,
      part: (style) => ExpressiveMultiSelect<String>(
        options: const <ExpressiveSelectOption<String>>[
          ExpressiveSelectOption<String>('a', 'Apple'),
        ],
        values: const <String>[],
        onChanged: (_) {},
        style: style,
      ),
      reads: (tester, color) =>
          _paints(tester, ExpressiveMultiSelect<String>, color),
    ),
  );

  testWidgets(
    'calendar days',
    (tester) => _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(calendarTheme: slots),
      slots: _ink,
      part: (style) => ExpressiveCalendar(
        firstDate: DateTime(2026),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 3, 2),
        value: DateTime(2026, 3, 10),
        onChanged: (_) {},
        style: style,
      ),
      reads: _inkOf('17'),
    ),
  );

  testWidgets('scroll area thumb', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _themeThenStyle(
      tester,
      theme: (slots) => _base.copyWith(scrollAreaTheme: slots),
      slots: _ink,
      part: (style) => SizedBox(
        height: 200,
        child: ExpressiveScrollArea(
          controller: controller,
          alwaysShown: true,
          style: style,
          child: ListView(
            controller: controller,
            children: <Widget>[
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('$i')),
            ],
          ),
        ),
      ),
      reads: (tester, color) => _paints(tester, ExpressiveScrollArea, color),
    );
  });
}
