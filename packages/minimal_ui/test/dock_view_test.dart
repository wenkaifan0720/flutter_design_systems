// MinimalDockView: what a tab shows of itself, a tab dragged to another place, and the
// bar at large text, from right to left and in a narrow window.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_parts.dart';

const _layout = RawDockLayout(
  RawDockSplit(
    children: [
      RawDockGroup(['Tasks'], extent: 240),
      RawDockGroup(['One', 'Two', 'Three'], id: 'middle'),
    ],
  ),
);

class _Page extends StatefulWidget {
  const _Page({this.isFixed = false, this.hasAdd = false});

  final bool isFixed, hasAdd;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  RawDockLayout layout = _layout;
  final words = {
    for (final id in _ids) id: TextEditingController(text: 'About $id'),
  };

  static const _ids = ['Tasks', 'One', 'Two', 'Three'];

  @override
  void dispose() {
    for (final controller in words.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MinimalDockView(
    layout: layout,
    onChanged: widget.isFixed ? null : (next) => setState(() => layout = next),
    panelOf: (id) => RawDockPanel(
      label: id,
      icon: id == 'Tasks' ? const MinimalGlyph(RawGlyph.search) : null,
      closable: true,
      builder: (context) => Align(
        alignment: Alignment.topLeft,
        child: MinimalTextField(controller: words[id], labelText: 'Words'),
      ),
    ),
    trailingBuilder: !widget.hasAdd
        ? null
        : (context, group) => group.id == null
              ? null
              : MinimalIconButton(
                  const MinimalGlyph(RawGlyph.add),
                  semanticLabel: 'New',
                  size: MinimalButtonSize.small,
                  onPressed: () {},
                ),
  );
}

Future<_PageState> _open(
  WidgetTester tester, {
  _Page page = const _Page(),
  Size size = const Size(1000, 600),
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  MinimalThemeData? theme,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final light = theme ?? MinimalThemeData.standard(Brightness.light);
  await tester.pumpWidget(
    MinimalApp(
      light: light,
      brightness: Brightness.light,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(textDirection: direction, child: page),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.state<_PageState>(find.byType(_Page));
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(700, 500));
  addTearDown(mouse.removePointer);
  await tester.pumpAndSettle();
  return mouse;
}

MouseCursor? _cursor() =>
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

Finder _tab(String id) => find.ancestor(
  of: find.text(id).first,
  matching: find.byWidgetPredicate(
    (widget) => widget is SizedBox && (widget.height ?? 0) >= 36,
  ),
);

Finder _in(String id, RawGlyph glyph) => find.descendant(
  of: _tab(id).first,
  matching: find.byWidgetPredicate(
    (widget) => widget is MinimalGlyph && widget.role == glyph,
  ),
);

// How much of a grip or a close button is to be seen.
double _seen(WidgetTester tester, String id, RawGlyph glyph) => tester
    .widget<AnimatedOpacity>(
      find
          .ancestor(of: _in(id, glyph), matching: find.byType(AnimatedOpacity))
          .first,
    )
    .opacity;

void main() {
  testWidgets('under a mouse a tab shows that it can be taken', (tester) async {
    await _open(tester);
    final mouse = await _mouse(tester);
    expect(_seen(tester, 'Two', RawGlyph.dragHandle), 0);
    final width = tester.getSize(_tab('Two').first).width;

    await mouse.moveTo(tester.getCenter(find.text('Two')));
    await tester.pumpAndSettle();
    expect(_seen(tester, 'Two', RawGlyph.dragHandle), 1);
    expect(_seen(tester, 'Two', RawGlyph.close), 1);
    expect(_seen(tester, 'Three', RawGlyph.dragHandle), 0);
    expect(_cursor(), SystemMouseCursors.grab);
    expect(
      tester.getSize(_tab('Two').first).width,
      width,
      reason: 'nothing beside it moves',
    );

    // The one that is shown has its close button at all times.
    expect(_seen(tester, 'One', RawGlyph.close), 1);
    await mouse.moveTo(tester.getCenter(_in('One', RawGlyph.close)));
    await tester.pumpAndSettle();
    expect(_cursor(), SystemMouseCursors.basic);
  });

  testWidgets('without a mouse the tab that is shown has the grip', (
    tester,
  ) async {
    await _open(tester);
    expect(_seen(tester, 'One', RawGlyph.dragHandle), 1);
    expect(_seen(tester, 'Two', RawGlyph.dragHandle), 0);
  });

  testWidgets('no grip where nothing can be moved', (tester) async {
    await _open(tester, page: const _Page(isFixed: true));
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('Two')));
    await tester.pumpAndSettle();
    expect(_seen(tester, 'Two', RawGlyph.dragHandle), 0);
    expect(_cursor(), SystemMouseCursors.basic);
  });

  testWidgets('no grip in a narrow window', (tester) async {
    await _open(tester, size: const Size(300, 600));
    expect(find.text('Tasks'), findsOneWidget);
    expect(_seen(tester, 'One', RawGlyph.dragHandle), 0);
  });

  testWidgets('a press where a hidden close button is selects the tab', (
    tester,
  ) async {
    final page = await _open(tester);
    await tester.tapAt(tester.getCenter(_in('Two', RawGlyph.close)));
    await tester.pumpAndSettle();
    expect(page.layout.panels, {'Tasks', 'One', 'Two', 'Three'});
    expect(page.layout.groupOf('Two')!.selected, 'Two');

    await tester.tapAt(tester.getCenter(_in('Two', RawGlyph.close)));
    await tester.pumpAndSettle();
    expect(page.layout.panels, {'Tasks', 'One', 'Three'});
  });

  testWidgets('a tab goes beside another panel and keeps its words', (
    tester,
  ) async {
    final page = await _open(tester);
    await tester.enterText(find.byType(EditableText).last, 'half a thought');
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('One').first));
    await mouse.down(tester.getCenter(find.text('One').first));
    for (final at in const [Offset(500, 200), Offset(600, 560)]) {
      await mouse.moveTo(at);
      await tester.pumpAndSettle();
    }
    expect(_cursor(), SystemMouseCursors.grabbing);
    final t = MinimalThemeData.standard(Brightness.light);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is RawBoxDecoration &&
            (widget.decoration as RawBoxDecoration).color ==
                t.primary.withValues(alpha: 0.1),
      ),
      findsOneWidget,
      reason: 'the place that it goes to',
    );
    await mouse.up();
    await tester.pumpAndSettle();
    expect(page.layout.groupOf('One')!.panels, ['One']);
    expect(find.text('half a thought'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('what stands after the last tab is in the middle of the bar', (
    tester,
  ) async {
    await _open(tester, page: const _Page(hasAdd: true));
    final add = tester.getRect(find.byType(MinimalIconButton));
    final last = tester.getRect(_tab('Three').first);
    expect(add.center.dy, moreOrLessEquals(last.center.dy, epsilon: 1));
    expect(add.left - last.right, inInclusiveRange(0, 8));
  });

  testWidgets('tabs that are cut off fade, and the button after them stays', (
    tester,
  ) async {
    await _open(
      tester,
      page: const _Page(hasAdd: true),
      size: const Size(480, 600),
    );
    double fade({required bool atStart}) {
      final fades = find.byWidgetPredicate(
        (widget) =>
            widget is AnimatedOpacity &&
            widget.child is SizedBox &&
            (widget.child! as SizedBox).width == MinimalEdgeFade.extent,
      );
      final middle = tester.getCenter(find.byType(MinimalIconButton)).dx;
      final own = tester
          .widgetList<AnimatedOpacity>(fades)
          .toList(growable: false);
      final at =
          [
              for (var i = 0; i < own.length; i++)
                (tester.getCenter(fades.at(i)).dx, own[i].opacity),
            ].where((one) => one.$1 > 242 && one.$1 < middle).toList()
            ..sort((a, b) => a.$1.compareTo(b.$1));
      return atStart ? at.first.$2 : at.last.$2;
    }

    expect(fade(atStart: true), 0);
    expect(fade(atStart: false), 1);
    await tester.drag(find.text('One').first, const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(fade(atStart: true), 1);
    expect(fade(atStart: false), 0);
    expect(
      tester.getRect(find.byType(MinimalIconButton)).right,
      lessThanOrEqualTo(480),
    );
  });

  testWidgets('large text has room', (tester) async {
    await _open(tester, textScale: 2);
    final tab = tester.getRect(_tab('One').first);
    final name = tester.getRect(find.text('One').first);
    expect(tab.height, greaterThan(40));
    expect(name.top, greaterThanOrEqualTo(tab.top));
    expect(name.bottom, lessThanOrEqualTo(tab.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('from right to left the grip is right of the name', (
    tester,
  ) async {
    await _open(tester, direction: TextDirection.rtl);
    final name = tester.getRect(find.text('One').first);
    expect(
      tester.getCenter(_in('One', RawGlyph.dragHandle)).dx,
      greaterThan(name.right),
    );
    expect(
      tester.getCenter(_in('One', RawGlyph.close)).dx,
      lessThan(name.left),
    );
    expect(tester.getRect(find.text('Tasks')).left, greaterThan(700));
  });

  testWidgets('the icon of a closed side stands upright', (tester) async {
    final page = await _open(tester);
    final icon = find.byWidgetPredicate(
      (widget) => widget is MinimalGlyph && widget.role == RawGlyph.search,
    );
    double turned() => MatrixUtils.transformRect(
      tester.renderObject(icon).getTransformTo(null),
      const Rect.fromLTWH(0, 0, 10, 1),
    ).width;
    expect(turned(), moreOrLessEquals(10, epsilon: .01));
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(page.layout.isExpanded('Tasks'), isFalse);
    expect(turned(), moreOrLessEquals(10, epsilon: .01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the style of a tab, from the theme', (tester) async {
    const red = Color(0xFFAA0000);
    await _open(
      tester,
      theme: MinimalThemeData.standard(Brightness.light).copyWith(
        components: const MinimalComponentThemes(
          dockView: MinimalStyle(
            foregroundColor: WidgetStateProperty.fromMap({
              WidgetState.selected: red,
            }),
          ),
        ),
      ),
    );
    Color? ink(String id) => tester
        .renderObject<RenderParagraph>(find.text(id).first)
        .text
        .style
        ?.color;
    expect(ink('One'), red);
    expect(ink('Two'), isNot(red));
  });
}
