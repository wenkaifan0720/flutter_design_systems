import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A toast goes as it is told to, and is not simply gone from one frame to the next.
void main() {
  SceneBinding.instance;
  const size = Size(440, 480);
  late RawToastController shown;

  // A page that shows a toast for half a second, out of its button where [from] is the button's tag.
  Widget page(RawToast toast, String? from) => stage(
    SizedBox.expand(
      child: GlassToaster(
        child: Builder(
          builder: (context) => Align(
            alignment: const Alignment(0, -.6),
            child: GlassToastAnchor(
              tag: 'save',
              child: GlassButton(
                onPressed: () =>
                    shown = GlassToaster.show(context, toast, from: from),
                child: const Text('Save'),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  for (final (name, from) in [
    ('out of a button', 'save'),
    ('by itself', null),
  ]) {
    for (final (how, last) in [
      ('its time is up', const Duration(milliseconds: 1500)),
      ('it is told to go', null),
    ]) {
      testWidgets('one that came $name fades as $how', (t) async {
        await ready(t, size: size);
        final toast = RawToast(message: 'Saved', duration: last);
        await t.pumpWidget(page(toast, from));
        await pass(t);
        final empty = await see(t);
        await t.tap(find.text('Save'));
        final rest = await seeLast(t, 80), box = rest.changed(empty, by: 40);
        expect(box.height, greaterThan(30));

        // How much of it there is, 0 to 1, along a line through it.
        final line = [
          for (var x = box.left + 4; x < box.right - 4; x += 1)
            Offset(x, box.center.dy),
        ];
        double apart(Seen seen) =>
            line.fold(0, (sum, p) => sum + (seen.at(p) - empty.at(p)).abs());
        final whole = apart(rest);
        double there(Seen seen) => apart(seen) / whole;

        if (last == null) shown.dismiss();
        final seen = <double>[];
        for (var i = 0; i < 90 && (seen.isEmpty || seen.last > .01); i++) {
          seen.add(there(await see(t)));
        }
        expect(seen.last, lessThan(.02), reason: 'it goes');
        expect(
          seen.where((s) => s > .05 && s < .95).length,
          greaterThanOrEqualTo(5),
          reason: '$seen',
        );
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
      });
    }
  }

  testWidgets(
    'one told to go while it still grows out of its button goes back into it',
    (t) async {
      await ready(t, size: size);
      await t.pumpWidget(page(const RawToast(message: 'Saved'), 'save'));
      await pass(t);
      final empty = await see(t);
      for (final frames in [6, 10, 16]) {
        await t.tap(find.text('Save'));
        await seeLast(t, frames);
        shown.dismiss();
        final film = [for (var i = 0; i < 60; i++) await see(t)];
        double apart(Seen seen) {
          var sum = 0.0;
          for (var y = 2.0; y < size.height; y += 4) {
            for (var x = 2.0; x < size.width; x += 4) {
              sum += (seen.at(Offset(x, y)) - empty.at(Offset(x, y))).abs();
            }
          }
          return sum;
        }

        final there = [for (final seen in film) apart(seen)];
        final most = there.reduce((a, b) => a > b ? a : b);
        expect(there.last, lessThan(.02 * most), reason: 'it goes');
        // No step from one frame to the next takes most of it away.
        for (var i = 1; i < there.length; i++) {
          expect(
            there[i - 1] - there[i],
            lessThan(.4 * most),
            reason:
                'told after $frames frames, in frame $i of '
                '${[for (final a in there) (a / most).toStringAsFixed(2)]}',
          );
        }
        await seeLast(t, 60);
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    },
  );
}
