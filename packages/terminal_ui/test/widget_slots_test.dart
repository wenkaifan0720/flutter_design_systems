// A part's words given as a widget (an icon and words in a row, say): laid out as given, in the part's words' style
// and with icons a line's size, on whole cells, so the frame and the brackets round it still meet the grid; read out
// from its own semantics. By day and by night at 2x, the slots sheet.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart' show TermCellSnap;
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// A stand-in icon: a triangle in the icon theme's colour and size.
class _Play extends StatelessWidget {
  const _Play();

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    final size = icons.size ?? 16;
    return CustomPaint(
      size: Size.square(size),
      painter: _PlayPainter(icons.color ?? const Color(0xFF000000)),
    );
  }
}

class _PlayPainter extends CustomPainter {
  _PlayPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.25, s * 0.2)
        ..lineTo(s * 0.8, s * 0.5)
        ..lineTo(s * 0.25, s * 0.8)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_PlayPainter old) => old.color != color;
}

Widget _iconWords(String words, {Key? key}) => Row(
  key: key,
  mainAxisSize: MainAxisSize.min,
  children: [const _Play(), const SizedBox(width: 4), Text(words)],
);

class _Scene extends StatelessWidget {
  const _Scene();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: TermPane(
      raised: true,
      title: _iconWords('deploy', key: const Key('title')),
      trailing: const Text('main'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TermButton(
                key: const Key('run'),
                label: _iconWords('run'),
                onPressed: () {},
              ),
              const SizedBox(width: 18),
              TermIconButton(
                glyph: const _Play(),
                semanticLabel: 'play',
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TermChip(
                label: _iconWords('failed'),
                selected: true,
                onSelected: (_) {},
              ),
              const SizedBox(width: 9),
              TermTag(label: _iconWords('live')),
            ],
          ),
          const SizedBox(height: 8),
          TermCheckbox(
            value: true,
            onChanged: (_) {},
            label: _iconWords('dry run'),
          ),
        ],
      ),
    ),
  );
}

class _Fields extends StatelessWidget {
  const _Fields();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TermTabBar(
          tabs: [_iconWords('steps'), const Text('log')],
          selectedIndex: 0,
          onTap: (_) {},
        ),
        const SizedBox(height: 8),
        TermTextField(
          key: const Key('field'),
          label: _iconWords('branch', key: const Key('field-label')),
          prompt: const _Play(),
          hintText: 'main',
          helper: _iconWords('deploys on push'),
        ),
        TermSelect<String>(
          label: _iconWords('env'),
          value: 'staging',
          items: [
            TermSelectItem(
              value: 'staging',
              label: 'staging',
              child: _iconWords('staging'),
            ),
            const TermSelectItem(value: 'production', label: 'production'),
          ],
          onChanged: (_) {},
        ),
        const SizedBox(height: 8),
        TermNavigationBar(
          destinations: [
            TermNavigationDestination(
              label: _iconWords('runs'),
              semanticLabel: 'runs',
            ),
            const TermNavigationDestination(label: Text('config')),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ],
    ),
  );
}

Widget _app(TermThemeData theme, {bool fields = false}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: TermTheme(
    data: theme,
    child: ColoredBox(
      color: theme.background,
      child: Align(
        alignment: Alignment.topLeft,
        child: fields ? const _Fields() : const _Scene(),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadFaces);

  testWidgets('a widget label sits on whole cells and lines', (tester) async {
    await tester.pumpWidget(_app(TermThemeData.dark()));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    final grid = tester.element(find.byType(_Scene)).termGrid;
    final snaps = find.byType(TermCellSnap);
    expect(snaps, findsWidgets);
    for (final e in snaps.evaluate()) {
      final size = (e.renderObject! as RenderBox).size;
      final cells = size.width / grid.cellWidth;
      final lines = size.height / grid.lineHeight;
      expect((cells - cells.round()).abs(), lessThan(1e-6), reason: '$size');
      expect((lines - lines.round()).abs(), lessThan(1e-6), reason: '$size');
    }
  });

  testWidgets("an icon in a label is a line's size, in the words' ink", (
    tester,
  ) async {
    await tester.pumpWidget(_app(TermThemeData.light()));
    await tester.pump(const Duration(milliseconds: 400));
    final theme = TermThemeData.light();
    final grid = tester.element(find.byType(_Scene)).termGrid;
    final play = tester.element(find.byType(_Play).first);
    expect(IconTheme.of(play).size, closeTo(grid.fontSize * 1.2, 1e-9));
    expect(IconTheme.of(play).color, isNotNull);
    expect(
      DefaultTextStyle.of(play).style.fontFamily,
      theme.textStyle.fontFamily,
    );
  });

  testWidgets("a widget label is read from the widget's own semantics", (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(TermThemeData.dark()));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.getSemantics(find.byKey(const Key('run'))),
      matchesSemantics(
        label: 'run',
        isButton: true,
        hasTapAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    expect(find.bySemanticsLabel('play'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a pane cuts its top line round a widget title', (tester) async {
    await tester.pumpWidget(_app(TermThemeData.dark()));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    final grid = tester.element(find.byType(_Scene)).termGrid;
    final pane = tester.getRect(find.byType(TermPane));
    final title = tester.getRect(find.byKey(const Key('title')));
    // On the top line, after the corner and a cell.
    expect(
      title.center.dy,
      closeTo(pane.top + grid.lineHeight / 2, grid.lineHeight / 2),
    );
    expect(
      title.left,
      greaterThanOrEqualTo(pane.left + grid.cellWidth * 2 - 0.5),
    );
  });

  testWidgets(
    "a field's widget label stands in its top line, named for a screen reader",
    (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(420, 420) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(TermThemeData.dark(), fields: true));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final grid = tester.element(find.byType(_Fields)).termGrid;
      final field = tester.getRect(find.byKey(const Key('field')));
      final label = tester.getRect(find.byKey(const Key('field-label')));
      expect(
        label.center.dy,
        closeTo(field.top + grid.lineHeight / 2, grid.lineHeight / 2),
      );
      expect(find.bySemanticsLabel(RegExp('runs')), findsWidgets);
      handle.dispose();
    },
  );

  for (final b in Brightness.values) {
    final mode = b == Brightness.light ? 'day' : 'night';
    testWidgets('widget fields by $mode match their golden', (tester) async {
      tester.view.physicalSize = const Size(420, 420) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          b == Brightness.light ? TermThemeData.light() : TermThemeData.dark(),
          fields: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(tester.takeException(), isNull);
      if (!_recorded) return;
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/options/slots/fields_$mode.png'),
      );
    }, tags: const ['goldens']);
  }

  for (final b in Brightness.values) {
    final mode = b == Brightness.light ? 'day' : 'night';
    testWidgets('widget slots by $mode match their golden', (tester) async {
      tester.view.physicalSize = const Size(420, 260) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          b == Brightness.light ? TermThemeData.light() : TermThemeData.dark(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(tester.takeException(), isNull);
      if (!_recorded) return;
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/options/slots/widgets_$mode.png'),
      );
    }, tags: const ['goldens']);
  }
}
