// The open documents of an app as tabs: closing, adding and moving them, what a
// screen reader hears, and the sizes of WinUI's TabView.
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawDraggable;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/windows.dart'
    show Fluent2WinColors;

import 'gallery_support.dart' show loadDesktopStandInFonts;

class _Editor extends StatefulWidget {
  const _Editor({
    this.files = const ['Plan', 'Route', 'Costs'],
    this.selected = 'Plan',
    this.others,
    this.hasPage = true,
    this.equalWidths = true,
    this.isEnabled = true,
    this.style,
  });

  final List<String> files;
  final String? selected;
  // The tabs of a second row in the same area.
  final List<String>? others;
  final bool hasPage, equalWidths, isEnabled;
  final Fluent2Style? style;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final List<String> files = [...widget.files];
  late final List<String> others = [...?widget.others];
  late String? selected = widget.selected;
  final did = <String>[];

  Widget row(List<String> names, {bool isOther = false}) =>
      Fluent2TabView<String>(
        semanticLabel: isOther ? 'Other files' : 'Files',
        style: widget.style,
        equalWidths: widget.equalWidths,
        tabs: [
          for (final name in names)
            Fluent2TabViewItem(
              name,
              name,
              icon: const Fluent2Icon(Fluent2Icons.document),
              canClose: name != 'Home',
              canMove: name != 'Home',
            ),
        ],
        selected: isOther ? null : selected,
        onChanged: !widget.isEnabled
            ? null
            : (name) => setState(() => selected = name),
        onClose: (name, next) => setState(() {
          did.add('close $name');
          names.remove(name);
          selected = next;
        }),
        onReorder: (from, to) => setState(() {
          did.add('$from to $to');
          names.insert(to, names.removeAt(from));
        }),
        onAccept: widget.others == null
            ? null
            : (name, index) => setState(() {
                did.add('$name at $index');
                files.remove(name);
                others.remove(name);
                names.insert(index, name);
              }),
        onAdd: isOther
            ? null
            : () => setState(() {
                files.add('New');
                selected = 'New';
              }),
        child: widget.hasPage && !isOther
            ? Text('The page of $selected')
            : null,
      );

  // Two rows have one area, and one has its own.
  Widget _area(Widget child) =>
      widget.others == null ? child : RawDragArea(child: child);

  @override
  Widget build(BuildContext context) => _area(
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.hasPage)
          SizedBox(height: 200, child: row(files))
        else
          row(files),
        if (widget.others != null) ...[
          const SizedBox(height: 40),
          row(others, isOther: true),
        ],
      ],
    ),
  );
}

Future<_EditorState> _pump(
  WidgetTester tester,
  Widget child, {
  Fluent2Device device = Fluent2Device.windows,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  Size window = const Size(1000, 600),
  double scale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    Fluent2App(
      key: UniqueKey(),
      device: device,
      brightness: brightness,
      home: Directionality(
        textDirection: direction,
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.state(find.byType(_Editor));
}

/// The tab with [name], and the sign that closes it.
Finder _tab(String name) => find.ancestor(
  of: find.text(name).last,
  matching: find.byType(RawDraggable<String>),
);

Finder _close(String name) => find.descendant(
  of: _tab(name),
  matching: find.byIcon(Fluent2Icons.dismiss12),
);

final _add = find.byIcon(Fluent2Icons.add16);

Future<void> _click(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

Future<void> _keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
  for (final key in keys) {
    await tester.sendKeyDownEvent(key);
  }
  for (final key in keys.reversed) {
    await tester.sendKeyUpEvent(key);
  }
  await tester.pumpAndSettle();
}

/// The tooltips that are open.
List<String> _tips(WidgetTester tester) => [
  for (final tip in tester.widgetList<Fluent2TooltipBubble>(
    find.byType(Fluent2TooltipBubble),
  ))
    tip.message,
];

Fluent2WinColors _colors(WidgetTester tester) => Fluent2WinColors.of(
  Fluent2Theme.of(tester.element(find.byType(Fluent2TabView<String>).first)),
);

Color? _inkOf(WidgetTester tester, String name) => tester
    .renderObject<RenderParagraph>(find.text(name).last)
    .text
    .style
    ?.color;

void main() {
  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.windows);
  void test(String name, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(name, (tester) async {
        try {
          await body(tester);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

  for (final device in Fluent2Device.values) {
    group('${device.name}:', () {
      test('a tab shows its page, closes and opens', (tester) async {
        final page = await _pump(tester, const _Editor(), device: device);
        expect(find.text('The page of Plan'), findsOne);
        await _click(tester, find.text('Route'));
        expect(find.text('The page of Route'), findsOne);

        await _click(tester, _close('Route'));
        expect(page.files, ['Plan', 'Costs']);
        expect(find.text('The page of Costs'), findsOne);

        // Another tab closes, and the page stays.
        await _click(tester, _close('Plan'));
        expect(page.files, ['Costs']);
        expect(find.text('The page of Costs'), findsOne);

        await _click(tester, _add);
        expect(page.files, ['Costs', 'New']);
        expect(find.text('The page of New'), findsOne);
      });

      test('a mouse moves a tab, and a finger that rests on it', (
        tester,
      ) async {
        for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
          final page = await _pump(
            tester,
            const _Editor(),
            device: device,
            window: const Size(402, 600),
          );
          final drag = await tester.startGesture(
            tester.getCenter(find.text('Plan')),
            kind: kind,
          );
          if (kind == PointerDeviceKind.touch) {
            await tester.pump(const Duration(milliseconds: 600));
          }
          await drag.moveBy(const Offset(20, 0));
          await tester.pump();
          // Its copy goes along, and its place stays.
          expect(find.text('Plan'), findsNWidgets(2), reason: kind.name);
          expect(_tips(tester), isEmpty, reason: kind.name);
          await drag.moveTo(tester.getCenter(find.text('Costs')));
          await tester.pumpAndSettle();
          await drag.up();
          await drag.removePointer();
          await tester.pumpAndSettle();
          expect(page.files, ['Route', 'Costs', 'Plan'], reason: kind.name);
          expect(page.did, ['0 to 2'], reason: kind.name);
        }
      });

      test('there is room for large text and for many tabs', (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            _Editor(files: [for (var i = 0; i < 20; i++) 'File $i']),
            device: device,
            direction: direction,
            window: const Size(402, 600),
            scale: 2,
          );
          final text = tester.getRect(find.text('File 0'));
          final tab = tester.getRect(_tab('File 0'));
          expect(text.top, greaterThanOrEqualTo(tab.top));
          expect(text.bottom, lessThanOrEqualTo(tab.bottom));
          // The button for a new one stays in sight.
          expect(_add.hitTestable(), findsOne);
        }
      });
    });
  }

  test('on a phone the tabs scroll before their names are cut', (tester) async {
    await _pump(
      tester,
      const _Editor(files: ['Plan', 'Food', 'Maps', 'Huts']),
      device: Fluent2Device.mobile,
      window: const Size(402, 600),
    );
    final name = tester.renderObject<RenderParagraph>(find.text('Plan'));
    expect(name.didExceedMaxLines, isFalse);
    expect(
      name.size.width,
      greaterThanOrEqualTo(name.getMaxIntrinsicWidth(900)),
    );
    await tester.drag(find.text('Plan'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Huts').hitTestable(), findsOne);
  });

  test('the keys close, open and change tabs', (tester) async {
    final page = await _pump(tester, const _Editor());
    await _click(tester, find.text('Plan'));
    const ctrl = LogicalKeyboardKey.controlLeft;
    await _keys(tester, [ctrl, LogicalKeyboardKey.tab]);
    expect(page.selected, 'Route');
    await _keys(tester, [ctrl, LogicalKeyboardKey.keyW]);
    expect(page.files, ['Plan', 'Costs']);
    await _keys(tester, [ctrl, LogicalKeyboardKey.keyT]);
    expect(page.files, ['Plan', 'Costs', 'New']);
    expect(page.selected, 'New');
  });

  test('a tab that stays is neither closed nor moved', (tester) async {
    final page = await _pump(
      tester,
      const _Editor(files: ['Home', 'Plan', 'Route'], selected: 'Home'),
    );
    expect(_close('Home'), findsNothing);
    final middle = await tester.startGesture(
      tester.getCenter(find.text('Home')),
      kind: PointerDeviceKind.mouse,
      buttons: kMiddleMouseButton,
    );
    await middle.up();
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getCenter(find.text('Home')),
      const Offset(400, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(page.did, isEmpty);
    expect(page.files, ['Home', 'Plan', 'Route']);
  });

  test('a tab goes over to another row', (tester) async {
    final page = await _pump(tester, const _Editor(others: ['Notes']));
    final drag = await tester.startGesture(
      tester.getCenter(find.text('Route')),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveBy(const Offset(0, 20));
    await tester.pump();
    await drag.moveTo(
      tester.getCenter(find.text('Notes')) + const Offset(200, 0),
    );
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();
    expect(page.did, ['Route at 1']);
    expect(page.files, ['Plan', 'Costs']);
    expect(page.others, ['Notes', 'Route']);
  });

  test('tooltips say the whole name and the keys, one at a time', (
    tester,
  ) async {
    await _pump(tester, const _Editor());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(900, 590));
    for (final (finder, tip) in [
      (find.text('Route'), 'Route'),
      (_close('Route'), 'Close tab (Ctrl+W)'),
      (_add, 'Add new tab'),
    ]) {
      await mouse.moveTo(tester.getCenter(finder));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_tips(tester), [tip]);
    }
    await mouse.moveTo(const Offset(900, 590));
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await _pump(tester, const _Editor());
    await mouse.moveTo(tester.getCenter(_close('Route')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_tips(tester), ['Close tab (⌘ W)']);
    await mouse.removePointer();
    await tester.pumpAndSettle();
  });

  test('a screen reader hears tabs, their page and the button', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const _Editor());
    final tab = find.semantics.byLabel(RegExp('^Plan\n')).evaluate().single;
    final data = tab.getSemanticsData();
    expect(data.role, SemanticsRole.tab);
    expect(data.label, 'Plan\nTab 1 of 3');
    expect(tab, isSemantics(isSelected: true, hasTapAction: true));
    final page = find.semantics
        .byPredicate((node) => node.role == SemanticsRole.tabPanel)
        .evaluate()
        .single
        .getSemanticsData();
    expect(find.semantics.byLabel('The page of Plan'), findsOne);
    expect(data.controlsNodes, {page.identifier});
    expect(
      find.semantics.byLabel('Add new tab').evaluate().single,
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  test('without a selected tab the page belongs to none', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const _Editor(selected: null));
    expect(find.text('The page of null'), findsOne);
    expect(
      find.semantics.byPredicate((n) => n.role == SemanticsRole.tabPanel),
      findsNothing,
    );
    handle.dispose();
  });

  test('out of use the tabs are pale and keep still', (tester) async {
    final page = await _pump(tester, const _Editor(isEnabled: false));
    await _click(tester, find.text('Route'));
    expect(page.selected, 'Plan');
    for (final name in ['Plan', 'Route']) {
      expect(_inkOf(tester, name), _colors(tester).textFillColorDisabled);
    }
  });

  test('a style changes its text', (tester) async {
    await _pump(
      tester,
      const _Editor(
        style: Fluent2Style(
          textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 20)),
        ),
      ),
    );
    final text = tester.renderObject<RenderParagraph>(
      find.text('The page of Plan'),
    );
    expect(text.text.style?.fontSize, 20);
  });

  group('on Windows', () {
    test('it has the sizes of WinUI', (tester) async {
      await _pump(tester, const _Editor());
      for (final (i, name) in ['Plan', 'Route', 'Costs'].indexed) {
        expect(
          tester.getRect(_tab(name)),
          Rect.fromLTWH(4 + i * 240, 8, 240, 32),
        );
      }
      final icon = tester.getRect(
        find.descendant(
          of: _tab('Plan'),
          matching: find.byIcon(Fluent2Icons.document),
        ),
      );
      expect(icon, const Rect.fromLTWH(13, 16, 16, 16));
      expect(tester.getTopLeft(find.text('Plan')).dx, 39);
      final text = tester.renderObject<RenderParagraph>(find.text('Plan'));
      expect(text.text.style?.fontSize, 12);
      final sign = find.ancestor(
        of: _close('Plan'),
        matching: find.byType(Container),
      );
      expect(tester.getRect(sign.first), const Rect.fromLTWH(207, 12, 32, 24));
      expect(tester.getSize(_close('Plan')), const Size(12, 12));
      final add = find.ancestor(of: _add, matching: find.byType(Container));
      expect(tester.getRect(add.first), const Rect.fromLTWH(731, 12, 32, 24));

      // Less room, and they get narrower; no room, and they scroll.
      await _pump(tester, const _Editor(), window: const Size(523, 600));
      expect(tester.getSize(_tab('Plan')).width, 160);
      await _pump(tester, const _Editor(), window: const Size(300, 600));
      expect(tester.getSize(_tab('Plan')).width, 100);
      expect(find.byIcon(Fluent2Icons.chevronRight16), findsOne);
    });

    test('the selected tab and its page have one colour', (tester) async {
      for (final brightness in Brightness.values) {
        await _pump(tester, const _Editor(), brightness: brightness);
        final colors = _colors(tester);
        expect(
          _tab('Plan'),
          paints
            ..path(color: colors.solidBackgroundFillColorTertiary)
            ..path(color: colors.cardStrokeColorDefault, strokeWidth: 2),
        );
        expect(
          find
              .ancestor(
                of: find.text('The page of Plan'),
                matching: find.byType(ColoredBox),
              )
              .first,
          paints..rect(color: colors.solidBackgroundFillColorTertiary),
        );
        final text = tester.renderObject<RenderParagraph>(find.text('Plan'));
        expect(text.text.style?.fontWeight, FontWeight.w600);
        expect(_inkOf(tester, 'Plan'), colors.textFillColorPrimary);
        expect(_inkOf(tester, 'Route'), colors.textFillColorSecondary);
        expect(_tab('Route'), isNot(paints..path()));
      }
    });

    test('hover and press show on the other tabs', (tester) async {
      await _pump(tester, const _Editor());
      final colors = _colors(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(900, 590));
      await mouse.moveTo(tester.getCenter(find.text('Route')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        _tab('Route'),
        paints..rrect(color: colors.layerOnMicaBaseAltFillColorSecondary),
      );
      await mouse.down(tester.getCenter(_tab('Route')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        _tab('Route'),
        paints..rrect(color: colors.layerOnMicaBaseAltFillColorDefault),
      );
      expect(_inkOf(tester, 'Route'), colors.textFillColorTertiary);
      await mouse.cancel();
      await mouse.removePointer();
      await tester.pumpAndSettle();
    });

    test('a line parts two tabs while neither is selected or hovered', (
      tester,
    ) async {
      await _pump(
        tester,
        const _Editor(files: ['Plan', 'Route', 'Costs', 'Maps']),
        window: const Size(1100, 600),
      );
      List<double> lines() {
        final divider = _colors(tester).dividerStrokeColorDefault;
        return [
          for (final line
              in find
                  .byWidgetPredicate(
                    (w) => w is ColoredBox && w.color == divider,
                  )
                  .evaluate())
            (line.renderObject! as RenderBox).localToGlobal(Offset.zero).dx + 1,
        ];
      }

      // Each has one at its end.
      expect(lines(), [484, 724, 964]);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(900, 590));
      await mouse.moveTo(tester.getCenter(find.text('Costs')));
      await tester.pumpAndSettle();
      expect(lines(), [964]);
      await mouse.moveTo(const Offset(900, 590));
      await tester.pumpAndSettle();
      expect(lines(), [484, 724, 964]);
      await mouse.removePointer();
    });

    test('the buttons that scroll point outwards in both directions', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await _pump(
          tester,
          const _Editor(),
          direction: direction,
          window: const Size(300, 600),
        );
        final left = tester.getCenter(find.byIcon(Fluent2Icons.chevronLeft16));
        final right = tester.getCenter(
          find.byIcon(Fluent2Icons.chevronRight16),
        );
        expect(left.dx, lessThan(right.dx), reason: direction.name);
      }
    });

    test('in high contrast a lifted tab has an edge', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      await _pump(tester, const _Editor());
      final drag = await tester.startGesture(
        tester.getCenter(find.text('Route')),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(20, 20));
      await tester.pump();
      final copy = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.text('Route').last,
              matching: find.byWidgetPredicate(
                (w) =>
                    w is DecoratedBox &&
                    (w.decoration as BoxDecoration).border != null,
              ),
            )
            .first,
      );
      final edge = (copy.decoration as BoxDecoration).border! as Border;
      expect((edge.top.color.a, edge.top.width), (1, 1));
      await drag.cancel();
      await tester.pumpAndSettle();
    });
  });

  test('on a phone the tabs are 44 tall, and a finger scrolls them', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final page = await _pump(
      tester,
      _Editor(files: [for (var i = 0; i < 9; i++) 'File $i']),
      device: Fluent2Device.mobile,
      window: const Size(402, 874),
    );
    expect(tester.getSize(_tab('File 0')).height, 44);
    expect(find.byIcon(Fluent2Icons.chevronRight16), findsNothing);
    final before = tester.getTopLeft(find.text('File 1')).dx;
    await tester.drag(find.text('File 1'), const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('File 1')).dx, lessThan(before - 100));
    expect(page.did, isEmpty);
  });

  group('in a title bar', () {
    Widget bar({VoidCallback? onMove}) => Fluent2TitleBar(
      icon: const Fluent2Icon(Fluent2Icons.document),
      tabs: const _Editor(hasPage: false),
      onMove: onMove,
      onMinimize: () {},
      onMaximize: () {},
      onClose: () {},
    );

    test('the tabs stand at its foot, beside the window buttons', (
      tester,
    ) async {
      await _pump(tester, bar());
      expect(
        tester.getSize(find.byType(Fluent2TitleBar)),
        const Size(1000, 40),
      );
      final tab = tester.getRect(_tab('Plan'));
      expect((tab.top, tab.bottom), (8, 40));
      expect(tab.left, greaterThanOrEqualTo(48));
      expect(
        tester.getRect(
          find.byWidgetPredicate(
            (w) => w is Fluent2Pressable && w.semanticLabel == 'Close',
          ),
        ),
        const Rect.fromLTRB(954, 0, 1000, 40),
      );

      await _pump(tester, bar(), window: const Size(500, 600));
      expect(tester.getRect(_add).right, lessThanOrEqualTo(500 - 3 * 46));

      await _pump(tester, bar(), scale: 2);
      final height = tester.getSize(find.byType(Fluent2TitleBar)).height;
      expect(height, 52);
      expect(tester.getRect(_tab('Plan')).bottom, height);

      // Lower ones, as with a compact density.
      await tester.pumpWidget(
        const Fluent2App(
          device: Fluent2Device.windows,
          home: Align(
            alignment: Alignment.topCenter,
            child: Fluent2TitleBar(
              tabs: SizedBox(key: ValueKey('tabs'), height: 24),
            ),
          ),
        ),
      );
      expect(tester.getRect(find.byKey(const ValueKey('tabs'))).bottom, height);
    });

    test('the window moves where there is no tab', (tester) async {
      var moved = 0;
      final page = await _pump(tester, bar(onMove: () => moved++));
      Future<void> drag(Offset from) async {
        await tester.dragFrom(
          from,
          const Offset(60, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
      }

      await drag(Offset(tester.getRect(_add).right + 30, 30));
      expect(moved, 1);
      // Over a tab, and on the icon.
      await drag(const Offset(300, 3));
      expect(moved, 2);
      await drag(const Offset(24, 20));
      expect(moved, 3);
      await drag(tester.getCenter(find.text('Plan')));
      expect(moved, 3);
      expect(page.files, hasLength(3));
    });

    test('there is no title beside them', (tester) async {
      expect(
        () => Fluent2TitleBar(title: const Text('Notes'), tabs: bar()),
        throwsAssertionError,
      );
    });
  });

  test('tabs as wide as their text stay in place when one is selected', (
    tester,
  ) async {
    // In the tests' own font a bold text is as wide as another.
    await tester.runAsync(loadDesktopStandInFonts);
    await _pump(
      tester,
      const _Editor(equalWidths: false, files: ['Plan', 'A longer name', 'C']),
    );
    List<Rect> places() => [
      for (final name in ['Plan', 'A longer name', 'C'])
        tester.getRect(_tab(name)),
    ];
    final before = places();
    expect(before[1].width, greaterThan(before[0].width));
    await _click(tester, find.text('A longer name').last);
    expect(places(), before);
  });

  test('the corners are those of the theme', (tester) async {
    for (final scale in [1.0, 0.0, 3.0]) {
      await _pump(
        tester,
        Builder(
          builder: (context) {
            final theme = context.fluent2Theme, shapes = theme.shapeScheme;
            return Fluent2Theme(
              data: theme.copyWith(
                shapeScheme: shapes.copyWith(
                  corners: shapes.corners.scaled(scale),
                ),
              ),
              child: const _Editor(),
            );
          },
        ),
      );
      // The selected tab is filled up to here from its corner.
      final selected = find.descendant(
        of: _tab('Plan'),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter != null,
        ),
      );
      const corner = Offset(-1 + 8 * .15, 8 * .15), foot = Offset(-1.5, 31.5);
      expect(
        selected.first,
        paints..path(
          includes: [if (scale == 0) corner else foot, const Offset(40, 16)],
          excludes: [if (scale == 0) foot else corner],
        ),
        reason: '$scale',
      );
      List<BorderRadiusGeometry?> round(Finder of) => [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(of: of, matching: find.byType(DecoratedBox)),
        ))
          (box.decoration as BoxDecoration).borderRadius,
      ];
      expect(
        round(_tab('Route')),
        containsAll([
          BorderRadius.vertical(top: Radius.circular(8 * scale)),
          BorderRadius.circular(4 * scale),
        ]),
        reason: '$scale',
      );
      expect(
        find.ancestor(
          of: _add,
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                (w.decoration as BoxDecoration).borderRadius ==
                    BorderRadius.circular(4 * scale),
          ),
        ),
        findsOne,
      );
    }
  });
}
