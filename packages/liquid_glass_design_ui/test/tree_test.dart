import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/float.dart' show MenuChevron;
import 'package:liquid_glass_design_ui/src/tones.dart'
    show AccentTones, macBlue;

import 'scene.dart';

// Nodes that hold other nodes, opened and closed in place.
void main() {
  SceneBinding.instance;
  const folders = {
    'Walks': ['Coast', 'Hills'],
    'Coast': ['Nazaré'],
    'Photos': ['Summer'],
  };
  const phone = Size(402, 800), mac = Size(900, 600);
  late RawTreeController<String> files;
  String? opened;
  final pictures = <String, Color?>{};

  Future<void> show(
    WidgetTester t, {
    bool desk = false,
    Size size = phone,
    Brightness brightness = Brightness.light,
    TextDirection way = TextDirection.ltr,
    double text = 1,
    List<String> expanded = const ['Walks'],
    bool still = false,
  }) async {
    await ready(t, size: size);
    await t.pumpWidget(const SizedBox());
    files = RawTreeController<String>(
      roots: const ['Walks', 'Photos', 'Notes'],
      childrenOf: (name) => folders[name] ?? const [],
      expanded: expanded,
    );
    addTearDown(files.dispose);
    opened = null;
    Widget sized(Widget child) => desk
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    final tree = GlassListSection(
      children: [
        GlassTree<String>(
          controller: files,
          labelOf: (name) => name,
          iconOf: (name) => Builder(
            builder: (context) {
              pictures[name] = IconTheme.of(context).color;
              return const SizedBox.square(dimension: 20);
            },
          ),
          onActivate: (name) => opened = name,
          semanticLabel: 'Files',
        ),
      ],
    );
    await t.pumpWidget(
      stage(
        sized(
          RawMotionScope(
            mode: still ? RawMotionMode.off : RawMotionMode.full,
            child: Align(
              alignment: Alignment.topCenter,
              child: desk ? SizedBox(width: 280, child: tree) : tree,
            ),
          ),
        ),
        brightness: brightness,
        way: way,
        text: text,
        size: size,
      ),
    );
    await t.pumpAndSettle();
  }

  Finder words(String name) =>
      find.byWidgetPredicate((w) => w is Text && w.data == name);
  // The row takes a pointer round the region that its words have of their own.
  Finder row(String name) =>
      find.ancestor(of: words(name), matching: find.byType(MouseRegion)).at(1);
  // How far in from the tree's start a node's words begin.
  double wordsIn(WidgetTester t, String name, {bool rtl = false}) {
    final tree = t.getRect(find.byType(GlassTree<String>)),
        at = t.getRect(words(name));
    return rtl ? tree.right - at.right : at.left - tree.left;
  }

  testWidgets(
    'on a phone each node is a row of the list, 52 high, a level 20 further in',
    (t) async {
      for (final way in TextDirection.values) {
        final rtl = way == TextDirection.rtl;
        await show(t, way: way);
        for (final name in ['Walks', 'Coast', 'Hills', 'Photos', 'Notes']) {
          expect(t.getSize(row(name)).height, 52, reason: name);
        }
        final top = wordsIn(t, 'Walks', rtl: rtl);
        expect(wordsIn(t, 'Coast', rtl: rtl), closeTo(top + 20, .01));
        expect(wordsIn(t, 'Photos', rtl: rtl), closeTo(top, .01));
        await t.tap(words('Coast'));
        await t.pumpAndSettle();
        expect(wordsIn(t, 'Nazaré', rtl: rtl), closeTo(top + 40, .01));
      }
    },
  );

  testWidgets(
    'a tap opens and closes a node, its rows fading in and out as those under them move',
    (t) async {
      await show(t);
      final notes = t.getRect(words('Notes')).top;
      await t.tap(words('Photos'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      expect(words('Summer'), findsOneWidget);
      final halfway = t.getRect(words('Notes')).top;
      expect(halfway, greaterThan(notes));
      expect(halfway, lessThan(notes + 52));
      await t.pumpAndSettle();
      expect(t.getRect(words('Notes')).top, closeTo(notes + 52, .01));
      expect(files.isExpanded('Photos'), isTrue);

      await t.tap(words('Photos'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      // Still there while it fades, as the rows under it move up.
      expect(words('Summer'), findsOneWidget);
      final going = t.getRect(words('Notes')).top;
      expect(going, lessThan(notes + 52));
      expect(going, greaterThan(notes));
      await t.pumpAndSettle();
      expect(words('Summer'), findsNothing);
      expect(t.getRect(words('Notes')).top, closeTo(notes, .01));
    },
  );

  testWidgets('with motion off a node opens and closes at once', (t) async {
    await show(t, still: true);
    final notes = t.getRect(words('Notes')).top;
    await t.tap(words('Photos'));
    await t.pump();
    expect(t.getRect(words('Notes')).top, notes + 52);
    await t.tap(words('Photos'));
    await t.pump();
    expect(words('Summer'), findsNothing);
    expect(t.getRect(words('Notes')).top, notes);
  });

  testWidgets('the pictures are in the accent on a phone, as a list\'s', (
    t,
  ) async {
    await show(t);
    final picture = pictures['Walks']!;
    expect(picture.b, greaterThan(picture.r + .3));
  });

  testWidgets(
    'the chosen node is grey on a phone; on an iPad it lies on the accent with white words',
    (t) async {
      for (final (size, lit) in [
        (phone, false),
        (const Size(1024, 768), true),
      ]) {
        await show(t, size: size);
        await t.tap(words('Hills'));
        await t.pumpAndSettle();
        final ink = t
            .widget<RichText>(
              find.descendant(
                of: words('Hills'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color!;
        expect(ink == const Color(0xFFFFFFFF), lit, reason: '$size');
        final seen = await see(t);
        final c = seen.colour(
          t.getRect(row('Hills')).centerRight - const Offset(60, 0),
        );
        final band = Color.fromARGB(255, c[0], c[1], c[2]);
        if (lit) {
          expect(band, GlassAccent.blue.light, reason: '$size');
        } else {
          // Grey across the card.
          expect(c[0], lessThan(235), reason: '$size');
          expect(band.computeLuminance(), greaterThan(.5), reason: '$size');
        }
      }
    },
  );

  testWidgets(
    'a node with nothing under it is chosen and handed on; the hand shows over a row',
    (t) async {
      await show(t);
      await t.tap(words('Notes'));
      await t.pumpAndSettle();
      expect(opened, 'Notes');
      expect(files.isSelected('Notes'), isTrue);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(t.getCenter(words('Hills')));
      await t.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
    },
  );

  testWidgets(
    'the keys go through the rows, open with Right and close with Left, mirrored right to left',
    (t) async {
      for (final way in TextDirection.values) {
        final rtl = way == TextDirection.rtl;
        await show(t, desk: true, size: mac, way: way, expanded: const []);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        final into = rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight,
            out = rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft;
        await t.sendKeyEvent(into);
        await t.pumpAndSettle();
        expect(files.isExpanded('Walks'), isTrue, reason: way.name);
        await t.sendKeyEvent(into);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pump();
        expect(files.isSelected('Coast'), isTrue, reason: way.name);
        await t.sendKeyEvent(out);
        await t.pump();
        await t.sendKeyEvent(out);
        await t.pumpAndSettle();
        expect(files.isExpanded('Walks'), isFalse, reason: way.name);
        expect(words('Coast'), findsNothing);
      }
    },
  );

  testWidgets(
    'a screen reader hears each row with its level, its place and whether it is open',
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t);
      expect(
        t.getSemantics(row('Walks')),
        isSemantics(
          label: 'Walks',
          hint: 'level 1, 1 of 3',
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(
        t.getSemantics(row('Hills')),
        isSemantics(
          label: 'Hills',
          hint: 'level 2, 2 of 2',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      semantics.dispose();
    },
  );

  testWidgets(
    'with a Mac\'s sizes the rows are 24 high, a level 12 further in, the chevron before the picture',
    (t) async {
      await show(t, desk: true, size: mac);
      for (final name in ['Walks', 'Coast', 'Hills', 'Photos', 'Notes']) {
        expect(t.getSize(row(name)).height, 24, reason: name);
      }
      expect(wordsIn(t, 'Coast') - wordsIn(t, 'Walks'), closeTo(12, .01));
      expect(wordsIn(t, 'Notes'), closeTo(wordsIn(t, 'Walks'), .01));
      final chevron = find.descendant(
        of: row('Walks'),
        matching: find.byType(MenuChevron),
      );
      expect(chevron, findsOneWidget);
      expect(
        t.getRect(chevron).right,
        lessThan(t.getRect(words('Walks')).left),
      );
      expect(
        find.descendant(of: row('Notes'), matching: find.byType(MenuChevron)),
        findsNothing,
      );
    },
  );

  testWidgets(
    'with a Mac\'s sizes the chosen node lies on a chosen row\'s accent with white words while the tree has the keys, grey without',
    (t) async {
      for (final brightness in Brightness.values) {
        await show(t, desk: true, size: mac, brightness: brightness);
        await t.tap(words('Hills'));
        await t.pumpAndSettle();
        ShapeDecoration capsule() => t
            .widgetList<DecoratedBox>(
              find.descendant(
                of: row('Hills'),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((b) => b.decoration)
            .whereType<ShapeDecoration>()
            .firstWhere((d) => d.color != null);
        final ink = t.widget<RichText>(
          find.descendant(of: words('Hills'), matching: find.byType(RichText)),
        );
        final lit = capsule().color!;
        expect(ink.text.style!.color, const Color(0xFFFFFFFF));
        // As AppKit's outline in a window's content: regular words, the other nodes' pictures grey.
        expect(ink.text.style!.fontWeight, FontWeight.w400);
        final chosen = macBlue.chosenRow;
        expect(lit, brightness == Brightness.dark ? chosen.dark : chosen.light);
        expect(pictures['Hills'], const Color(0xFFFFFFFF));
        final grey = pictures['Walks']!;
        expect((grey.r - grey.b).abs(), lessThan(.01), reason: brightness.name);
        FocusManager.instance.primaryFocus!.unfocus();
        await t.pumpAndSettle();
        expect(capsule().color!.a, lessThan(.2), reason: brightness.name);
      }
    },
  );

  testWidgets(
    'with a Mac\'s sizes a click chooses a row as it goes down, and only the chevron opens it',
    (t) async {
      await show(t, desk: true, size: mac, expanded: const []);
      final mouse = await t.startGesture(
        t.getCenter(words('Walks')),
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await t.pump();
      expect(files.isSelected('Walks'), isTrue);
      await mouse.up();
      await t.pumpAndSettle();
      expect(files.isExpanded('Walks'), isFalse);
      await t.tap(
        find.descendant(of: row('Walks'), matching: find.byType(MenuChevron)),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(files.isExpanded('Walks'), isTrue);
      await t.tap(words('Hills'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(files.isSelected('Hills'), isTrue);
      expect(opened, 'Hills');
    },
  );

  testWidgets(
    'on a Mac a click on the chevron with Option opens and closes all that is under it',
    (t) async {
      await show(t, desk: true, size: mac, expanded: const []);
      for (final open in [true, false]) {
        await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await t.tap(
          find.descendant(of: row('Walks'), matching: find.byType(MenuChevron)),
          kind: PointerDeviceKind.mouse,
        );
        await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        await t.pumpAndSettle();
        expect(files.isExpanded('Walks'), open);
        expect(files.isExpanded('Coast'), open);
        expect(words('Nazaré'), open ? findsOneWidget : findsNothing);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('at 200 % every name is whole and the rows grow', (t) async {
    await show(t, text: 2);
    for (final name in ['Walks', 'Coast', 'Hills', 'Photos', 'Notes']) {
      expectWordsWhole(t, row(name), reason: name);
      expect(t.getSize(row(name)).height, greaterThan(52), reason: name);
    }
  });
}
