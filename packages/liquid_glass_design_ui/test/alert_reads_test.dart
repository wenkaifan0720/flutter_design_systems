import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What an alert says can be read, and stands where a Mac's does: in the middle while the title and the message take a line each, from the side
// otherwise, in the ink of its title, with a red wash under an answer that destroys (macOS 27.3).
void main() {
  SceneBinding.instance;
  const size = Size(800, 600);

  Widget page(
    Widget alert, {
    required bool desk,
    bool dark = false,
    bool contrast = false,
    int? colour,
  }) => MediaQuery(
    data: MediaQueryData(
      size: size,
      highContrast: contrast,
      platformBrightness: dark ? Brightness.dark : Brightness.light,
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: ColoredBox(
          color: Color(colour ?? (dark ? 0xFF000000 : 0xFFFFFFFF)),
          child: Overlay.wrap(
            child: desk ? GlassSizes.desktop(child: alert) : alert,
          ),
        ),
      ),
    ),
  );

  GlassAlert ask({
    String title = 'Delete?',
    String? message = 'It goes.',
    ValueChanged<bool>? ticked,
    VoidCallback? onHelp,
    Widget? content,
  }) => GlassAlert(
    title: title,
    message: message,
    content: content,
    onDontAskAgainChanged: ticked,
    onHelp: onHelp,
    actions: [
      GlassAlertAction(label: 'No', cancel: true, onPressed: () {}),
      GlassAlertAction(
        label: 'Go',
        isDestructiveAction: true,
        onPressed: () {},
      ),
    ],
  );

  double light(List<int> c) {
    double linear(int v) => v / 255 <= .04045
        ? v / 255 / 12.92
        : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble();
    return .2126 * linear(c[0]) + .7152 * linear(c[1]) + .0722 * linear(c[2]);
  }

  double contrast(List<int> a, List<int> b) {
    final x = light(a) + .05, y = light(b) + .05;
    return math.max(x, y) / math.min(x, y);
  }

  for (final desk in [false, true]) {
    for (final dark in [false, true]) {
      testWidgets(
        "the message reads on ${dark ? 'dark' : 'light'} glass${desk ? " with a Mac's sizes" : ''}",
        (t) async {
          await ready(t, size: size);
          await t.pumpWidget(page(ask(), desk: desk, dark: dark));
          await t.pumpAndSettle();
          final seen = await see(t),
              words = t.getRect(find.text('It goes.')),
                  // The test's font is a square for each letter.
                  letter =
                  (desk ? words.center : words.centerLeft) + const Offset(4, 0),
              beside = words.centerLeft + Offset(desk ? 4 : -6, 0);
          expect(
            contrast(seen.colour(letter), seen.colour(beside)),
            greaterThan(desk ? 7 : 4.5),
          );
        },
      );
    }
  }

  for (final desk in [false, true]) {
    for (final dark in [false, true]) {
      testWidgets(
        "with more contrast the red of an answer that destroys reads on ${dark ? 'dark' : 'light'} glass over any page${desk ? ", with a Mac's sizes" : ''}",
        (t) async {
          await ready(t, size: size);
          // In the dark an alert dims a white page to the first of these.
          for (final colour
              in dark
                  ? [0xFF828282, 0xFF404040, 0xFF000000]
                  : [0xFFFFFFFF, 0xFF808080, 0xFF000000]) {
            await t.pumpWidget(
              page(
                ask(),
                desk: desk,
                dark: dark,
                contrast: true,
                colour: colour,
              ),
            );
            await t.pumpAndSettle();
            final seen = await see(t),
                word = t.getRect(find.text('Go')).centerLeft,
                ink = seen.colour(word + const Offset(5, 0));
            expect(
              contrast(ink, seen.colour(word - const Offset(8, 0))),
              greaterThanOrEqualTo(4.5),
              reason: 'over ${colour.toRadixString(16)}',
            );
            expect(ink[0] - ink[1], greaterThan(60), reason: 'still red: $ink');
            await t.pumpWidget(const SizedBox());
          }
        },
      );
    }
  }

  for (final dark in [false, true]) {
    testWidgets(
      "with more contrast the red of a choice of actions reads on ${dark ? 'dark' : 'light'} glass over any page",
      (t) async {
        await ready(t, size: size);
        for (final colour in [0xFFFFFFFF, 0xFF808080, 0xFF000000]) {
          await t.pumpWidget(
            page(
              Center(
                child: GlassConfirmationDialog(
                  open: true,
                  title: 'Delete?',
                  actions: [
                    GlassAlertAction(label: 'No', onPressed: () {}),
                    GlassAlertAction(
                      label: 'Go',
                      isDestructiveAction: true,
                      onPressed: () {},
                    ),
                  ],
                  child: const SizedBox.square(dimension: 20),
                ),
              ),
              desk: false,
              dark: dark,
              contrast: true,
              colour: colour,
            ),
          );
          await t.pumpAndSettle();
          final seen = await see(t),
              word = t.getRect(find.text('Go')).centerLeft;
          expect(
            contrast(
              seen.colour(word + const Offset(5, 0)),
              seen.colour(word - const Offset(8, 0)),
            ),
            greaterThanOrEqualTo(4.5),
            reason: 'over ${colour.toRadixString(16)}',
          );
          await t.pumpWidget(const SizedBox());
        }
      },
    );
  }

  testWidgets("where a Mac's words stand", (t) async {
    await ready(t, size: size);
    for (final (why, alert, align) in [
      ('a line each', ask(), TextAlign.center),
      ('a title alone', ask(message: null), TextAlign.center),
      (
        'a title of two lines',
        ask(title: 'Delete all of these lists?', message: null),
        TextAlign.start,
      ),
      (
        'a message of two lines',
        ask(message: 'All its tasks go with it.'),
        TextAlign.start,
      ),
      ('a line break', ask(message: 'One.\nTwo.'), TextAlign.start),
      ('a checkbox', ask(ticked: (_) {}), TextAlign.start),
      ('help', ask(onHelp: () {}), TextAlign.start),
      (
        'something of its own',
        ask(content: const SizedBox(height: 22)),
        TextAlign.start,
      ),
    ]) {
      await t.pumpWidget(page(alert, desk: true));
      await t.pumpAndSettle();
      expect(
        t.widget<Text>(find.text(alert.title)).textAlign,
        align,
        reason: why,
      );
      if (alert.message case final message?) {
        expect(
          t.widget<Text>(find.text(message)).textAlign,
          align,
          reason: why,
        );
      }
      await t.pumpWidget(const SizedBox());
    }
    await t.pumpWidget(page(ask(), desk: false));
    await t.pumpAndSettle();
    expect(
      t.widget<Text>(find.text('Delete?')).textAlign,
      TextAlign.start,
      reason: "a phone's",
    );
  });

  testWidgets(
    'an answer that destroys lies on a red wash on a Mac, and on the grey of the others on a phone',
    (t) async {
      await ready(t, size: size);
      for (final desk in [true, false]) {
        await t.pumpWidget(page(ask(), desk: desk));
        await t.pumpAndSettle();
        final seen = await see(t);
        List<int> by(String label) => seen.colour(
          t.getRect(find.text(label)).centerLeft - const Offset(8, 0),
        );
        final [red, green, blue] = by('Go');
        if (desk) {
          expect(red - green, closeTo(50, 4));
          expect(red - blue, closeTo(49, 4));
        } else {
          expect(by('Go'), by('No'));
        }
        await t.pumpWidget(const SizedBox());
      }
    },
  );
}
