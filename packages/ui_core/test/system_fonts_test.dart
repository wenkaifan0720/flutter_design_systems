// What reads a theme that mixes in RawRebuildWhenSystemFontsChangeMixin builds
// again when the system's fonts change, so a part that measures its words as it
// builds takes their width in the font that came: once for each change, and
// never in between.
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Theme extends InheritedTheme with RawRebuildWhenSystemFontsChangeMixin {
  const _Theme({required this.style, required super.child});

  final TextStyle style;

  static TextStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Theme>()!.style;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _Theme(style: style, child: child);

  @override
  bool updateShouldNotify(_Theme oldWidget) => style != oldWidget.style;
}

var _builds = 0;

/// A part as a design system writes one: a box as wide as its words measure.
class _Tab extends StatelessWidget {
  const _Tab();

  @override
  Widget build(BuildContext context) {
    _builds++;
    final words = TextPainter(
      text: TextSpan(text: 'World clock', style: _Theme.of(context)),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = words.width;
    words.dispose();
    return SizedBox(width: width, height: 20);
  }
}

/// Reads nothing of the theme.
class _Plain extends StatelessWidget {
  const _Plain();

  static var builds = 0;

  @override
  Widget build(BuildContext context) {
    builds++;
    return const SizedBox();
  }
}

/// A painter that would paint again only for a new one.
class _Words extends CustomPainter {
  var count = 0;

  @override
  void paint(Canvas canvas, Size size) => count++;

  @override
  bool shouldRepaint(_Words oldDelegate) => oldDelegate != this;
}

/// Lays its child out to see how tall it is, then holds it to that.
class _EqualRow extends SingleChildRenderObjectWidget {
  const _EqualRow({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEqualRow();
}

class _RenderEqualRow extends RenderProxyBox {
  @override
  void performLayout() {
    final width = constraints.maxWidth;
    child!.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    size = Size(width, child!.size.height);
    child!.layout(BoxConstraints.tight(size));
  }
}

Widget _host(TextStyle style, {Widget child = const _Tab()}) => Directionality(
  textDirection: TextDirection.ltr,
  child: _Theme(
    style: style,
    child: Align(
      alignment: Alignment.topLeft,
      child: Column(children: [child, const _Plain()]),
    ),
  ),
);

/// Loads Roboto under [family]: a font that arrives after the first layout.
Future<void> _load(String family) async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final bytes = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  ).readAsBytesSync();
  await (FontLoader(
    family,
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

/// What the engine sends once a font has loaded.
Future<void> _fontsChange(WidgetTester tester) =>
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage(<String, Object?>{
        'type': 'fontsChange',
      }),
      (_) {},
    );

void main() {
  setUp(() => _builds = _Plain.builds = 0);

  testWidgets('a part that measures its words measures them again in the font '
      'that arrives, to the width a new one takes', (tester) async {
    const style = TextStyle(fontFamily: 'LateTheme', fontSize: 20);
    await tester.pumpWidget(_host(style));
    final before = tester.getSize(find.byType(_Tab)).width;

    await tester.runAsync(() => _load('LateTheme'));
    await _fontsChange(tester);
    await tester.pump();
    final late = tester.getSize(find.byType(_Tab)).width;
    expect(late, lessThan(before), reason: 'Roboto is narrower');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_host(style));
    expect(late, tester.getSize(find.byType(_Tab)).width);
  });

  testWidgets('a box as wide as the text or the field in it, one as tall and a '
      'table column take the size of the font that arrives', (tester) async {
    const style = TextStyle(fontFamily: 'LateIntrinsic', fontSize: 20);
    final controller = TextEditingController(text: 'World clock');
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    Widget page() => MediaQuery(
      data: const MediaQueryData(),
      child: _host(
        style,
        child: Column(
          children: [
            const IntrinsicWidth(child: Text('World clock', style: style)),
            IntrinsicWidth(
              child: EditableText(
                controller: controller,
                focusNode: focusNode,
                style: style,
                cursorColor: const Color(0xFF000000),
                backgroundCursorColor: const Color(0xFF000000),
              ),
            ),
            const SizedBox(
              width: 120,
              child: IntrinsicHeight(
                child: Text('World clock and alarms', style: style),
              ),
            ),
            Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              children: const [
                TableRow(children: [Text('World clock', style: style)]),
              ],
            ),
          ],
        ),
      ),
    );
    List<Size> sizes() => [
      for (final box in find.byType(IntrinsicWidth).evaluate()) box.size!,
      tester.getSize(find.byType(IntrinsicHeight)),
      tester.getSize(find.byType(Table)),
    ];
    await tester.pumpWidget(page());
    final before = sizes();

    await tester.runAsync(() => _load('LateIntrinsic'));
    await _fontsChange(tester);
    await tester.pump();
    final late = sizes();
    for (final (i, size) in late.indexed) {
      expect(size, isNot(before[i]));
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    expect(late, sizes());
  });

  testWidgets('a row that measures its children and then holds them to the '
      'tallest takes the new height, and a painter paints its words again', (
    tester,
  ) async {
    const style = TextStyle(fontFamily: 'LateRow', fontSize: 20);
    final painter = _Words();
    Widget page() => _host(
      style,
      child: SizedBox(
        width: 120,
        child: Column(
          children: [
            const _EqualRow(
              child: Text('World clock and alarms', style: style),
            ),
            CustomPaint(painter: painter, size: const Size(10, 10)),
          ],
        ),
      ),
    );
    await tester.pumpWidget(page());
    final before = tester.getSize(find.byType(_EqualRow));
    final painted = painter.count;

    await tester.runAsync(() => _load('LateRow'));
    await _fontsChange(tester);
    await tester.pump();
    final late = tester.getSize(find.byType(_EqualRow));
    expect(late, isNot(before));
    expect(painter.count, greaterThan(painted));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    expect(late, tester.getSize(find.byType(_EqualRow)));
  });

  testWidgets('text with a widget in it that has no width to give is left '
      'alone', (tester) async {
    await tester.pumpWidget(
      _host(
        const TextStyle(),
        child: Text.rich(
          WidgetSpan(
            child: LayoutBuilder(
              builder: (context, constraints) => const SizedBox(width: 8),
            ),
          ),
        ),
      ),
    );
    await _fontsChange(tester);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('one build for a change of the fonts, for what reads the theme '
      'alone, and none on other frames', (tester) async {
    await tester.pumpWidget(_host(const TextStyle()));
    expect((_builds, _Plain.builds), (1, 1));

    await _fontsChange(tester);
    await _fontsChange(tester);
    await tester.pump();
    expect((_builds, _Plain.builds), (2, 1), reason: 'two fonts, one frame');

    for (var i = 0; i < 10; i++) {
      tester.binding.scheduleFrame();
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect((_builds, _Plain.builds), (2, 1), reason: 'nothing changed');
  });

  testWidgets('a theme that changes in the frame a font arrives builds its '
      'parts once and lays out its text', (tester) async {
    const child = Column(
      children: [
        _Tab(),
        IntrinsicWidth(
          child: Text('World clock', style: TextStyle(fontFamily: 'LateBoth')),
        ),
      ],
    );
    await tester.pumpWidget(_host(const TextStyle(fontSize: 14), child: child));
    await tester.runAsync(() => _load('LateBoth'));
    await _fontsChange(tester);
    await tester.pumpWidget(_host(const TextStyle(fontSize: 20), child: child));
    expect(_builds, 2);
    final late = tester.getSize(find.byType(IntrinsicWidth));
    await tester.pump();
    expect(_builds, 2);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_host(const TextStyle(fontSize: 20), child: child));
    expect(late, tester.getSize(find.byType(IntrinsicWidth)));
  });

  testWidgets('a part under a captured theme, as a route carries it, builds '
      'again too', (tester) async {
    late CapturedThemes themes;
    await tester.pumpWidget(
      _host(
        const TextStyle(),
        child: Builder(
          builder: (context) {
            themes = InheritedTheme.capture(from: context, to: null);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: themes.wrap(const _Tab())),
      ),
    );
    expect(_builds, 1);
    await _fontsChange(tester);
    await tester.pump();
    expect(_builds, 2);
  });

  testWidgets('a theme that has left the tree no longer listens', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TextStyle()));
    await tester.pumpWidget(const SizedBox());
    await _fontsChange(tester);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(_builds, 1);
  });
}
