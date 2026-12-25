import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/mac_bezel.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  final it = find.byType(GlassNumberField);
  late double? value;
  late List<double?> told;
  setUp(() {
    value = 2;
    told = [];
  });

  Widget field({
    bool enabled = true,
    double? min = 1,
    double? max = 5,
    double step = 1,
    GlassTextFieldStyle? style,
  }) => Overlay(
    initialEntries: [
      OverlayEntry(
        builder: (context) => Center(
          child: SizedBox(
            width: 240,
            child: StatefulBuilder(
              builder: (context, set) => GlassNumberField(
                value: value,
                min: min,
                max: max,
                step: step,
                fieldStyle: style,
                semanticLabel: 'Guests',
                onChanged: !enabled
                    ? null
                    : (v) {
                        told.add(v);
                        set(() => value = v);
                      },
              ),
            ),
          ),
        ),
      ),
    ],
  );
  // The stepper's halves: a finger's grey boxes side by side, the one that steps down first; a Mac's AppKit arrows one over the other,
  // the one that steps up first.
  Finder halves(bool desk) => find.descendant(
    of: it,
    matching: find.byType(desk ? MacArrow : ColoredBox),
  );
  Rect up(WidgetTester t, {bool desk = false}) =>
      t.getRect(halves(desk).at(desk ? 0 : 1));
  Rect down(WidgetTester t, {bool desk = false}) =>
      t.getRect(halves(desk).at(desk ? 1 : 0));
  Rect box(WidgetTester t) => t.getRect(find.byType(GlassTextField));

  testWidgets('the stepper steps it, and stops at the ends', (t) async {
    await t.pumpWidget(stage(field()));
    await t.tapAt(up(t).center);
    await t.pumpAndSettle();
    expect(value, 3);
    await t.tapAt(down(t).center);
    await t.tapAt(down(t).center);
    await t.tapAt(down(t).center);
    await t.pumpAndSettle();
    expect(value, 1);
    expect(told, [3, 2, 1]);
  });

  testWidgets('held, a half steps after half a second and then every tenth', (
    t,
  ) async {
    value = 0;
    await t.pumpWidget(stage(field(min: 0, max: 100)));
    final finger = await t.startGesture(up(t).center);
    await t.pump(const Duration(milliseconds: 150));
    expect(value, 1, reason: 'a press steps at once');
    await t.pump(const Duration(milliseconds: 300));
    expect(value, 1);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    expect(value, greaterThanOrEqualTo(3));
    await finger.up();
    final held = value;
    await t.pump(const Duration(seconds: 1));
    expect(value, held, reason: 'let go, it stops');
  });

  testWidgets('a number typed is taken with Enter, within its ends', (t) async {
    await t.pumpWidget(stage(field()));
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.enterText(find.byType(EditableText), '4');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(value, 4);
    await t.enterText(find.byType(EditableText), '40');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(value, 5);
  });

  testWidgets('Up and Down step it in the field', (t) async {
    await t.pumpWidget(stage(field()));
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pumpAndSettle();
    expect(value, 3);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(value, 1);
  });

  testWidgets('the stepper is no stop for the keyboard', (t) async {
    Widget one() => SizedBox(
      width: 240,
      child: GlassNumberField(value: 2, onChanged: (_) {}),
    );
    await t.pumpWidget(
      stage(
        Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (context) => Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [one(), one()],
              ),
            ),
          ],
        ),
      ),
    );
    final fields = find.byType(EditableText);
    bool focused(int i) =>
        t.widget<EditableText>(fields.at(i)).focusNode.hasFocus;
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect([focused(0), focused(1)], [true, false]);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect([focused(0), focused(1)], [false, true]);
  });

  testWidgets('a screen reader hears one field that it can raise and lower', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await t.pumpWidget(stage(field()));
    final node = t.getSemantics(find.bySemanticsLabel('Guests'));
    final data = node.getSemanticsData();
    expect(data.value, '2');
    expect(data.increasedValue, '3');
    expect(data.decreasedValue, '1');
    expect(data.hasAction(SemanticsAction.increase), isTrue);
    expect(data.hasAction(SemanticsAction.decrease), isTrue);
    node.owner!.performAction(node.id, SemanticsAction.increase);
    await t.pumpAndSettle();
    expect(value, 3);
    reader.dispose();
  });

  testWidgets(
    'a screen reader outlines the capsule, and the room beside it takes no tap',
    (t) async {
      final reader = t.ensureSemantics();
      await t.pumpWidget(stage(field()));
      final node = t.getSemantics(find.bySemanticsLabel('Guests'));
      final outlined = MatrixUtils.transformRect(
        node.transform ?? Matrix4.identity(),
        node.rect,
      );
      expect(outlined.width, closeTo(box(t).width, .5));
      await t.tapAt(Offset(box(t).right + 4, box(t).center.dy));
      await t.pumpAndSettle();
      expect(value, 2, reason: 'the room before the minus takes no tap');
      reader.dispose();
    },
  );

  testWidgets('a finger has a field of 48 and a stepper of 93 by 32', (
    t,
  ) async {
    await t.pumpWidget(stage(field()));
    expect(box(t).height, 48);
    expect(up(t).height, 32);
    expect(up(t).width + down(t).width, closeTo(93, .01));
    expect(up(t).center.dy, closeTo(box(t).center.dy, .01));
    expect(up(t).left, greaterThan(down(t).left), reason: 'plus at the end');
    expect(down(t).left - box(t).right, 8);
  });

  testWidgets(
    "a Mac has AppKit's box of 24 and its upright stepper of 20 by 24, 4 apart; asked, the grey capsule of 28",
    (t) async {
      await t.pumpWidget(
        stage(
          GlassSizes.desktop(child: field(style: GlassTextFieldStyle.filled)),
        ),
      );
      expect(box(t).height, 28);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(stage(GlassSizes.desktop(child: field())));
      expect(
        t.widget<GlassTextField>(find.byType(GlassTextField)).fieldStyle,
        GlassTextFieldStyle.bordered,
      );
      expect(box(t).height, 24);
      expect(
        up(t, desk: true).bottom,
        down(t, desk: true).top,
        reason: 'up over down',
      );
      expect(up(t, desk: true).width, 20);
      expect(up(t, desk: true).height + down(t, desk: true).height, 24);
      expect(up(t, desk: true).left - box(t).right, 4);
      await t.tapAt(up(t, desk: true).center);
      await t.pumpAndSettle();
      expect(value, 3);
    },
  );

  testWidgets('right to left, the stepper is on the left, its plus too', (
    t,
  ) async {
    await t.pumpWidget(stage(field(), way: TextDirection.rtl));
    expect(down(t).right, lessThanOrEqualTo(box(t).left - 8));
    expect(up(t).right, lessThanOrEqualTo(down(t).left));
    await t.tapAt(up(t).center);
    await t.pumpAndSettle();
    expect(value, 3);
  });

  testWidgets('the number lies at the end of the field', (t) async {
    await t.pumpWidget(stage(field()));
    final words = t.getRect(find.text('2')).right;
    expect(box(t).right - words, lessThan(20));
    await t.pumpWidget(stage(field(), way: TextDirection.rtl));
    final back = t.getRect(find.text('2')).left;
    expect(back - box(t).left, lessThan(20));
  });

  testWidgets(
    'at twice the text the field grows and the stepper keeps its size',
    (t) async {
      await t.pumpWidget(stage(field(), text: 2));
      expect(box(t).height, greaterThan(48));
      expect(up(t).height, 32);
    },
  );

  testWidgets('off, it doesn\'t answer', (t) async {
    await t.pumpWidget(stage(field(enabled: false)));
    await t.tapAt(up(t).center);
    await t.pumpAndSettle();
    expect(value, 2);
  });

  testWidgets(
    'a pointer over the stepper changes nothing, and shows the hand',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(field()));
      final before = await see(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(up(t).center);
      await t.pumpAndSettle();
      expect((await see(t)).changed(before), Rect.zero);
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      value = 5;
      await t.pumpWidget(stage(field()));
      await mouse.moveTo(up(t).center + const Offset(1, 0));
      await t.pumpAndSettle();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        isNot(SystemMouseCursors.click),
        reason: 'a half at its end is not for clicking',
      );
    },
  );

  Widget labelled({
    Widget? label = const Text('Guests'),
    double? width,
    double? max = 12,
    bool enabled = true,
  }) => Overlay(
    // An overlay takes its first entries only: a new one each time.
    key: UniqueKey(),
    initialEntries: [
      OverlayEntry(
        builder: (context) => Center(
          child: SizedBox(
            width: 360,
            child: GlassNumberField(
              label: label,
              width: width,
              value: 2,
              min: 1,
              max: max,
              onChanged: enabled ? (_) {} : null,
            ),
          ),
        ),
      ),
    ],
  );

  testWidgets(
    'with a label it is a row: the label first, the field and the stepper at the end',
    (t) async {
      final reader = t.ensureSemantics();
      await t.pumpWidget(stage(labelled()));
      final row = t.getRect(it), words = t.getRect(find.text('Guests'));
      expect(words.left, row.left);
      expect(up(t).right, row.right);
      expect(words.center.dy, closeTo(box(t).center.dy, .5));
      expect(box(t).left - words.right, greaterThanOrEqualTo(16));
      expect(
        find.bySemanticsLabel('Guests'),
        findsOneWidget,
        reason: 'the label names the field, once',
      );
      expect(
        t
            .getSemantics(find.bySemanticsLabel('Guests'))
            .getSemanticsData()
            .value,
        '2',
      );
      reader.dispose();
    },
  );

  testWidgets(
    'the field is as wide as its widest number, or as an app sets it',
    (t) async {
      double wide(Widget w) => t.getRect(find.byType(GlassTextField)).width;
      await t.pumpWidget(stage(labelled()));
      expect(wide(labelled()), 80, reason: 'two digits: the least, 80');
      await t.pumpWidget(stage(labelled(max: 99999)));
      final five = wide(labelled());
      expect(five, greaterThan(80));
      await t.pumpWidget(stage(labelled(max: 99999), text: 2));
      expect(
        wide(labelled()),
        greaterThan(five),
        reason: 'wider with larger text',
      );
      await t.pumpWidget(stage(GlassSizes.desktop(child: labelled())));
      expect(wide(labelled()), 64, reason: "a Mac's least");
      await t.pumpWidget(stage(labelled(width: 120)));
      expect(wide(labelled()), 120);
    },
  );

  testWidgets(
    'without a label it is only as wide as the field and the stepper',
    (t) async {
      await t.pumpWidget(stage(labelled(label: null)));
      expect(box(t).left, t.getRect(it).left);
      expect(up(t).right - box(t).left, 80 + 8 + 93);
    },
  );

  testWidgets('off, its label is a faint grey', (t) async {
    Color? ink() => t
        .widget<RichText>(
          find.descendant(
            of: find.text('Guests'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style
        ?.color;
    await t.pumpWidget(stage(labelled()));
    expect(ink(), const Color(0xFF000000));
    await t.pumpWidget(stage(labelled(enabled: false)));
    expect(ink()!.a, lessThan(.5));
  });

  testWidgets(
    'where they don\'t fit beside the label, the field and the stepper go under it',
    (t) async {
      await t.pumpWidget(stage(labelled(max: 9999), text: 2));
      final words = t.getRect(find.text('Guests'));
      expect(box(t).top, greaterThanOrEqualTo(words.bottom));
      expect(
        t.getSize(find.text('Guests')).height,
        lessThan(2 * 17 * 1.6),
        reason: 'the label on one line',
      );
    },
  );

  testWidgets("a screen reader's box is the field's, the label outside it", (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(stage(labelled()));
    final node = t.getSemantics(find.byType(EditableText));
    expect(node.label, 'Guests');
    expect(node.rect.width, t.getSize(find.byType(GlassTextField)).width);
    semantics.dispose();
  });
}
