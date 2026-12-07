// How a part's look resolves: its own `style:`, then the theme's component
// style, then the theme's knobs (density, typeface), then
// the look. At the look's own settings nothing is cut to a shape of its own;
// a filled segmented strip keeps its height in a taller row.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

/// Pumps [child] on a phone's page under [theme] (opal by default).
Future<void> _pump(
  WidgetTester t,
  Widget child, {
  FrostedThemeData? theme,
  bool clean = true,
}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (BuildContext context, Widget? page) =>
          FrostedHost(brightness: Brightness.light, theme: theme, child: page!),
      home: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [child],
        ),
      ),
    ),
  );
  if (clean) expect(t.takeException(), isNull);
}

/// The outermost face drawn under [of].
FrostedGlass _face(WidgetTester t, Finder of) => t.widget<FrostedGlass>(
  find.descendant(of: of, matching: find.byType(FrostedGlass)).first,
);

const _square = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(4)),
);
const _blue = Color(0xFF1F6FEB);
const _red = Color(0xFFD1242F);

void main() {
  group('at the look', () {
    testWidgets('a button, a chip and a card are drawn at their own corners', (
      t,
    ) async {
      await _pump(
        t,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FrostedButton(onPressed: () {}, child: const Text('Save')),
            FrostedChip(const Text('Vegetarian'), onPressed: () {}),
            const SizedBox(width: 300, child: FrostedCard(child: Text('Card'))),
          ],
        ),
      );
      final button = _face(t, find.byType(FrostedButton));
      expect(button.shape, isNull);
      expect(button.radius, BorderRadius.circular(22));
      expect(button.gradients, isNotEmpty, reason: 'the ink act');
      expect(_face(t, find.byType(FrostedChip)).shape, isNull);
      final card = _face(t, find.byType(FrostedCard));
      expect(card.shape, isNull);
      expect(card.radius, BorderRadius.circular(18));
    });
  });

  group('a widget style', () {
    testWidgets('sets the fill, the shape and the words', (t) async {
      await _pump(
        t,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FrostedButton(
              onPressed: () {},
              style: const FrostedStyle(
                backgroundColor: WidgetStatePropertyAll(_blue),
                textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 2)),
              ),
              child: const Text('Save'),
            ),
            FrostedButton.glass(
              onPressed: () {},
              style: const FrostedStyle(shape: WidgetStatePropertyAll(_square)),
              child: const Text('Share'),
            ),
          ],
        ),
      );
      final face = _face(t, find.widgetWithText(FrostedButton, 'Save'));
      expect(face.color, _blue);
      expect(face.gradients, isEmpty);
      expect(t.widget<Text>(find.text('Save')).style?.letterSpacing, 2);
      expect(
        _face(t, find.widgetWithText(FrostedButton, 'Share')).shape,
        _square,
      );
    });

    testWidgets('resolves per state: a pressed fill while a finger is down', (
      t,
    ) async {
      await _pump(
        t,
        FrostedButton.glass(
          onPressed: () {},
          style: FrostedStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.pressed) ? _red : null,
            ),
          ),
          child: const Text('Save'),
        ),
      );
      // At rest the glass button is pane glass: no flat fill of its own.
      expect(_face(t, find.byType(FrostedButton)).color, isNull);
      final gesture = await t.startGesture(t.getCenter(find.text('Save')));
      await t.pump();
      expect(_face(t, find.byType(FrostedButton)).color, _red);
      await gesture.up();
      // ui_core's pressable holds a press it showed for 100 ms (Flutter's
      // kPressTimeout), so a quick tap still reads.
      await t.pump(const Duration(milliseconds: 100));
      expect(_face(t, find.byType(FrostedButton)).color, isNull);
    });

    testWidgets('wins over the theme\'s component style', (t) async {
      final theme = FrostedThemeData.opal().copyWith(
        components: const FrostedComponentThemes(
          chip: FrostedStyle(backgroundColor: WidgetStatePropertyAll(_red)),
        ),
      );
      await _pump(
        t,
        Row(
          children: [
            FrostedChip(const Text('Theme'), onPressed: () {}),
            FrostedChip(
              const Text('Own'),
              onPressed: () {},
              style: const FrostedStyle(
                backgroundColor: WidgetStatePropertyAll(_blue),
              ),
            ),
          ],
        ),
        theme: theme,
      );
      expect(_face(t, find.widgetWithText(FrostedChip, 'Theme')).color, _red);
      expect(_face(t, find.widgetWithText(FrostedChip, 'Own')).color, _blue);
    });

    testWidgets('a side draws an edge inside the face', (t) async {
      await _pump(
        t,
        const SizedBox(
          width: 300,
          child: FrostedCard(
            style: FrostedStyle(
              side: WidgetStatePropertyAll(BorderSide(color: _blue, width: 2)),
            ),
            child: Text('Card'),
          ),
        ),
      );
      final face = _face(t, find.byType(FrostedCard));
      expect(face.edge, _blue);
      expect(face.edges, const EdgeInsets.all(2));
    });

    testWidgets('a field\'s edge follows its focus', (t) async {
      await _pump(
        t,
        SizedBox(
          width: 300,
          child: FrostedTextField(
            labelText: 'Name',
            value: '',
            onChanged: (_) {},
            style: FrostedStyle(
              sideColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused) ? _blue : null,
              ),
            ),
          ),
        ),
      );
      // At rest by day the well wears the look's lit rim (never a dark line);
      // the style's edge waits for focus.
      expect(
        _face(t, find.byType(FrostedTextField)).ring,
        FrostedChromeMetrics.litEdge,
      );
      await t.tap(find.byType(EditableText));
      await t.pump();
      expect(_face(t, find.byType(FrostedTextField)).ring, _blue);
    });
  });

  group('the ink act is a pill unless a style shapes it', () {
    testWidgets('a shape of its own draws as given', (t) async {
      await _pump(
        t,
        FrostedButton(
          onPressed: () {},
          style: const FrostedStyle(shape: WidgetStatePropertyAll(_square)),
          child: const Text('Save'),
        ),
      );
      expect(_face(t, find.byType(FrostedButton)).shape, _square);
    });

    testWidgets('a rounder shape of its own is still a pill', (t) async {
      const round = RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(40)),
      );
      await _pump(
        t,
        FrostedButton(
          onPressed: () {},
          style: const FrostedStyle(shape: WidgetStatePropertyAll(round)),
          child: const Text('Save'),
        ),
      );
      expect(_face(t, find.byType(FrostedButton)).shape, round);
    });

    testWidgets('the theme\'s button shape squares the act and the glass', (
      t,
    ) async {
      await _pump(
        t,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FrostedButton(onPressed: () {}, child: const Text('Save')),
            FrostedButton.glass(onPressed: () {}, child: const Text('Share')),
          ],
        ),
        theme: FrostedThemeData.opal().copyWith(
          components: const FrostedComponentThemes(
            button: FrostedStyle(shape: WidgetStatePropertyAll(_square)),
          ),
        ),
      );
      final act = _face(t, find.widgetWithText(FrostedButton, 'Save'));
      expect(act.shape, _square);
      expect(
        _face(t, find.widgetWithText(FrostedButton, 'Share')).shape,
        _square,
      );
    });
  });

  group('the knobs', () {
    testWidgets('compact density stands a button 8 shorter, its target kept', (
      t,
    ) async {
      await _pump(
        t,
        FrostedButton(onPressed: () {}, child: const Text('Save')),
        theme: FrostedThemeData.opal().copyWith(
          density: FrostedDensity.compact,
        ),
      );
      final face = find.descendant(
        of: find.byType(FrostedButton),
        matching: find.byType(FrostedGlass),
      );
      expect(t.getSize(face.first).height, 36);
      var pressed = 0;
      await _pump(
        t,
        FrostedButton(onPressed: () => pressed++, child: const Text('Save')),
        theme: FrostedThemeData.opal().copyWith(
          density: FrostedDensity.compact,
        ),
      );
      final rect = t.getRect(face.first);
      // The target (the floor, 40) stands 2 over and under the 36 face.
      await t.tapAt(Offset(rect.center.dx, rect.top - 1));
      expect(pressed, 1, reason: 'the slop answers round the shorter face');
    });
  });

  group('a filled segmented strip in a taller row', () {
    testWidgets('keeps its height, the chosen plate filling it edge to edge', (
      t,
    ) async {
      await _pump(
        t,
        SizedBox(
          width: 340,
          height: 80,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FrostedSegmentedButton<String>(
                  segments: const [
                    FrostedButtonSegment('day', Text('Day')),
                    FrostedButtonSegment('night', Text('Night')),
                  ],
                  value: 'day',
                  onChanged: (_) {},
                  label: 'Appearance',
                  fill: true,
                ),
              ),
            ],
          ),
        ),
      );
      final faces = find.descendant(
        of: find.byType(FrostedSegmentedButton<String>),
        matching: find.byType(FrostedGlass),
      );
      final strip = t.getRect(faces.first);
      final plate = t.getRect(
        find
            .ancestor(of: find.text('Day'), matching: find.byType(FrostedGlass))
            .first,
      );
      const inset = 2.0;
      expect(strip.height, 38 + inset * 2);
      expect(plate.top - strip.top, inset);
      expect(strip.bottom - plate.bottom, inset);
      final row = t.getRect(find.byType(Expanded));
      expect(row.height, 80);
      expect(strip.center.dy, row.center.dy, reason: 'centred in the row');
    });
  });
}
