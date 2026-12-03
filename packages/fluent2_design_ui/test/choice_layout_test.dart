// A check box, a radio and a switch lay out as Fluent React lays them out: the indicator 8 in from the control's start
// (its margin, spacingHorizontalS), the label 4 past it, and with the label first the words 8 in; the keyboard's focus
// ring wraps the whole control, indicator and words. A row of tabs keeps its first tab's inset: the first word stands
// that far in from the row's start, its indicator under it. Left to right and right to left.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

const _edge = 40.0;

Future<void> _pump(
  WidgetTester t,
  Widget part, {
  TextDirection direction = TextDirection.ltr,
}) async {
  t.view.physicalSize = const Size(800, 600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, route) =>
          Fluent2Host(brightness: Brightness.light, child: route!),
      home: Directionality(
        textDirection: direction,
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.all(_edge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [part],
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

/// How far [inner] starts in from [outer]'s start in [direction].
double _in(Rect outer, Rect inner, TextDirection direction) =>
    direction == TextDirection.ltr
    ? inner.left - outer.left
    : outer.right - inner.right;

void main() {
  for (final direction in TextDirection.values) {
    final d = direction.name;

    testWidgets('$d: a check box stands 8 in, its words 4 past it', (t) async {
      await _pump(
        t,
        Fluent2Checkbox(
          value: false,
          onChanged: (_) {},
          label: const Text('Email me a digest'),
        ),
        direction: direction,
      );
      final control = t.getRect(find.byType(Fluent2Checkbox));
      final words = t.getRect(find.text('Email me a digest'));
      // The 16 box with 8 of room round it, 4 to the words.
      expect(_in(control, words, direction), moreOrLessEquals(36, epsilon: .5));
    });

    testWidgets('$d: a check box with its label first starts its words 8 in', (
      t,
    ) async {
      await _pump(
        t,
        Fluent2Checkbox(
          value: false,
          onChanged: (_) {},
          labelPosition: Fluent2LabelPosition.before,
          label: const Text('Email me a digest'),
        ),
        direction: direction,
      );
      final control = t.getRect(find.byType(Fluent2Checkbox));
      final words = t.getRect(find.text('Email me a digest'));
      expect(_in(control, words, direction), moreOrLessEquals(8, epsilon: .5));
    });

    testWidgets('$d: a radio stands 8 in, its words 4 past it', (t) async {
      await _pump(
        t,
        Fluent2RadioGroup<String>(
          value: 'a',
          onChanged: (_) {},
          options: const [Fluent2Radio('a', Text('Morning'))],
        ),
        direction: direction,
      );
      final control = t.getRect(find.byType(Fluent2Radio<String>));
      final words = t.getRect(find.text('Morning'));
      // The 16 circle with 8 of room round it, 4 to the words.
      expect(_in(control, words, direction), moreOrLessEquals(36, epsilon: .5));
    });

    testWidgets('$d: a switch stands 8 in, its words 4 past it', (t) async {
      await _pump(
        t,
        Fluent2Switch(
          value: false,
          onChanged: (_) {},
          label: const Text('Wi-Fi'),
        ),
        direction: direction,
      );
      final control = t.getRect(find.byType(Fluent2Switch));
      final words = t.getRect(find.text('Wi-Fi'));
      // The 40 track with 8 of room round it, 4 to the words.
      expect(_in(control, words, direction), moreOrLessEquals(60, epsilon: .5));
    });

    testWidgets('$d: the focus ring wraps the whole check box', (t) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await _pump(
        t,
        Fluent2Checkbox(
          value: false,
          focusNode: focus,
          onChanged: (_) {},
          label: const Text('Email me a digest'),
        ),
        direction: direction,
      );
      focus.requestFocus();
      await t.pumpAndSettle();
      final control = t.getRect(find.byType(Fluent2Checkbox));
      final ring = t.getRect(find.byType(Fluent2FocusRing));
      expect(ring.left, moreOrLessEquals(control.left, epsilon: .5));
      expect(ring.right, moreOrLessEquals(control.right, epsilon: .5));
      expect(ring.top, moreOrLessEquals(control.top, epsilon: .5));
      expect(ring.bottom, moreOrLessEquals(control.bottom, epsilon: .5));
    });

    for (final appearance in [
      Fluent2TabAppearance.transparent,
      Fluent2TabAppearance.subtle,
    ]) {
      for (final size in Fluent2TabSize.values) {
        testWidgets(
          '$d: a ${appearance.name} ${size.name} row keeps its first inset',
          (t) async {
            await _pump(
              t,
              Fluent2TabList(
                tabs: const [Text('Recent'), Text('Shared')],
                selectedIndex: 0,
                appearance: appearance,
                size: size,
                onChanged: (_) {},
              ),
              direction: direction,
            );
            final strip = t.getRect(find.byType(Fluent2TabList));
            final words = t.getRect(find.text('Recent').last);
            // The tab's padding (6 small, 10 else) and the words' 2.
            final inset = (size == Fluent2TabSize.small ? 6.0 : 10.0) + 2;
            expect(
              _in(strip, words, direction),
              moreOrLessEquals(inset, epsilon: .5),
            );
            final column = direction == TextDirection.ltr
                ? strip.left
                : 800 - strip.right;
            expect(column, moreOrLessEquals(_edge, epsilon: .01));
          },
        );
      }
    }
  }
}
