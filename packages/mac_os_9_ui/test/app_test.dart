// What an app of its own, its text and its fields do.

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'app.dart';

const Key _sheet = Key('sheet');

// How many dark pixels each row of what stands in [_sheet] has.
Future<List<int>> _inkByRow(WidgetTester tester) async {
  final rows = await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_sheet),
    );
    final image = await boundary.toImage();
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final rows = [
      for (var y = 0; y < image.height; y++)
        [
          for (var x = 0; x < image.width; x++)
            if (data.getUint8((y * image.width + x) * 4) < 0x40) 1,
        ].length,
    ];
    image.dispose();
    return rows;
  });
  return rows!;
}

void main() {
  useWholePixels();

  testWidgets('Tab scrolls back to what is above the window', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MacOs9App(
        home: SingleChildScrollView(
          controller: scroll,
          child: Column(
            spacing: 2000,
            children: [
              for (final name in const ['One', 'Two', 'Three', 'Four'])
                MacOs9Button(onPressed: () {}, child: Text(name)),
            ],
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Two').hitTestable(), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Two').hitTestable(), findsOneWidget);
  }, variant: both);

  for (final (name, styleOf) in <(String, TextStyle Function(MacOs9TextTheme))>[
    ('caption', (text) => text.caption),
    ('list', (text) => text.list),
    ('body', (text) => text.body),
  ]) {
    testWidgets('a line through or under words of $name is one row', (
      tester,
    ) async {
      for (final line in const [
        TextDecoration.lineThrough,
        TextDecoration.underline,
      ]) {
        Future<List<int>> rowsOf(TextDecoration decoration) async {
          await tester.pumpWidget(
            app(
              RepaintBoundary(
                key: _sheet,
                child: ColoredBox(
                  color: const Color(0xFFFFFFFF),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Builder(
                      builder: (context) {
                        final style = styleOf(
                          MacOs9Theme.of(context).textTheme,
                        );
                        return Text(
                          'nnnnnnnnnnnn',
                          style: style.copyWith(
                            color: const Color(0xFF000000),
                            decoration: decoration,
                            decorationColor: const Color(0xFF000000),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
          return _inkByRow(tester);
        }

        final plain = await rowsOf(TextDecoration.none);
        final lined = await rowsOf(line);
        final most = lined.reduce((a, b) => a > b ? a : b);
        final full = [
          for (final (y, ink) in lined.indexed)
            if (ink > plain[y] && ink > most * .9) y,
        ];
        expect(full, hasLength(1), reason: '$line: $lined');
      }
    }, variant: both);
  }

  testWidgets('leaning words have as many rows as upright ones', (
    tester,
  ) async {
    Future<List<int>> rowsOf(FontStyle lean) async {
      await tester.pumpWidget(
        app(
          RepaintBoundary(
            key: _sheet,
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Builder(
                  builder: (context) => Text(
                    'Ranunculus',
                    style: MacOs9Theme.of(context).textTheme.list.copyWith(
                      color: const Color(0xFF000000),
                      fontStyle: lean,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return _inkByRow(tester);
    }

    final upright = await rowsOf(FontStyle.normal);
    expect(await rowsOf(FontStyle.italic), upright);
  }, variant: desktop);

  for (final (name, field) in <(String, Widget)>[
    ('a text field', const MacOs9TextField(semanticLabel: 'Notes')),
    ('a search field', const MacOs9SearchField(semanticLabel: 'Notes')),
  ]) {
    testWidgets('$name without a label has its name on what is edited', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(SizedBox(width: 200, child: field)));
      final named = find.semantics.byPredicate((node) {
        if (node.isMergedIntoParent) return false;
        final data = node.getSemanticsData();
        return data.label == 'Notes' && data.flagsCollection.isTextField;
      });
      expect(named, findsOne);
      handle.dispose();
    }, variant: both);
  }

  for (final name in [null, 'Find']) {
    testWidgets(
      'a field ${name == null ? 'with' : 'without'} a label stays the '
      'same one for a screen reader as something comes beside its text',
      (tester) async {
        final handle = tester.ensureSemantics();
        final text = TextEditingController();
        addTearDown(text.dispose);
        await tester.pumpWidget(
          app(
            SizedBox(
              width: 200,
              child: ListenableBuilder(
                listenable: text,
                builder: (context, _) => MacOs9TextField(
                  controller: text,
                  labelText: name == null ? 'Find' : null,
                  semanticLabel: name,
                  trailing: text.text.isEmpty ? null : const Text('3 found'),
                ),
              ),
            ),
          ),
        );
        int node() => find.semantics
            .byPredicate(
              (node) =>
                  !node.isMergedIntoParent &&
                  node.getSemanticsData().flagsCollection.isTextField,
            )
            .evaluate()
            .single
            .id;
        final first = node();
        await tester.enterText(find.byType(MacOs9TextField), 'map');
        await tester.pump();
        expect(find.text('3 found'), findsOneWidget);
        expect(node(), first);
        handle.dispose();
      },
      variant: both,
    );
  }

  testWidgets('pages have a scroll bar on the platform that is shown', (
    tester,
  ) async {
    for (final shown in [TargetPlatform.macOS, TargetPlatform.iOS]) {
      await tester.pumpWidget(
        RawPlatformScope(
          platform: shown,
          child: app(
            const ScrollConfiguration(
              behavior: MacOs9ScrollBehavior(),
              child: SizedBox(
                height: 200,
                child: SingleChildScrollView(child: SizedBox(height: 900)),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byType(MacOs9Scrollbar),
        shown == TargetPlatform.macOS ? findsOneWidget : findsNothing,
      );
    }
  }, variant: both);

  testWidgets('a menu bar stands below the status bar and beside the notch', (
    tester,
  ) async {
    Future<Rect> nameAt(EdgeInsets padding) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(padding: padding),
              child: MacOs9MenuBar(
                menus: [
                  MacOs9MenuEntry(
                    label: 'File',
                    children: [
                      MacOs9MenuEntry(label: 'Open', onPressed: () {}),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      return tester
          .getRect(find.text('File'))
          .shift(-tester.getTopLeft(find.byType(MacOs9MenuBar)));
    }

    final plain = await nameAt(EdgeInsets.zero);
    expect(
      await nameAt(const EdgeInsets.fromLTRB(62, 24, 62, 0)),
      plain.shift(const Offset(62, 24)),
    );
  }, variant: both);

  testWidgets('a menu closes after its command has run', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      app(
        MacOs9Menu(
          onOpenChanged: (open) => log.add(open ? 'open' : 'closed'),
          entries: [
            MacOs9MenuEntry(label: 'Rename', onPressed: () => log.add('runs')),
          ],
          builder: (context, anchor) => MacOs9BevelButton(
            onPressed: anchor.toggle,
            child: const Text('More'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(log, ['open', 'runs', 'closed']);
    expect(find.text('Rename'), findsNothing);
  }, variant: both);

  testWidgets('a window shows nothing beyond its frame', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 160,
          height: 120,
          child: MacOs9Window(
            title: Text('Notes'),
            child: OverflowBox(
              alignment: Alignment.topLeft,
              maxWidth: 400,
              maxHeight: 400,
              child: SizedBox(key: _sheet, width: 400, height: 400),
            ),
          ),
        ),
      ),
    );
    expect(
      find.ancestor(of: find.byKey(_sheet), matching: find.byType(ClipRect)),
      findsWidgets,
    );
  }, variant: desktop);

  testWidgets('a slider of many steps has no marks, and its keys take a step', (
    tester,
  ) async {
    for (final (steps, height) in const [(20, 24.0), (40, 16.0)]) {
      await tester.pumpWidget(
        app(
          Kept<double>(
            20,
            (value, change) => MacOs9Slider(
              value: value,
              max: 40,
              divisions: steps,
              onChanged: change,
              semanticLabel: 'Hours',
            ),
          ),
        ),
      );
      final track = find.descendant(
        of: find.byType(MacOs9Slider),
        matching: find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == 'MacOs9Paint',
        ),
      );
      expect(tester.getSize(track.first).height, height);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(
        tester.widget<MacOs9Slider>(find.byType(MacOs9Slider)).value,
        20 + 40 / steps,
      );
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: desktop);
}
