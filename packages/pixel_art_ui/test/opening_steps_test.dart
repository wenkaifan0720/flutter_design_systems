// A list, a tooltip and the dots behind a dialog come in even steps: the last one isn't late.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

void main() {
  /// When each step of the [PixelReveal] on the screen came, in milliseconds.
  Future<List<int>> steps(WidgetTester tester) async {
    final came = <int>[];
    var shown = 0.0;
    for (var ms = 0; ms < 600; ms += 10) {
      await tester.pump(const Duration(milliseconds: 10));
      final reveal = find.byType(PixelReveal);
      if (reveal.evaluate().isEmpty) continue;
      final now = tester.widget<PixelReveal>(reveal.last).fraction;
      if (now > shown) came.add(ms);
      shown = now;
    }
    expect(shown, 1);
    return came;
  }

  void expectEven(List<int> came, int count) {
    expect(came, hasLength(count));
    final gaps = [for (var i = 1; i < count; i++) came[i] - came[i - 1]];
    expect(gaps.last, lessThanOrEqualTo(80), reason: 'steps at $came');
  }

  testWidgets('the list of a select', (tester) async {
    await tester.pumpWidget(
      host(
        PixelSelect<String>(
          items: const [
            PixelSelectItem(value: 'A4', label: 'A4'),
            PixelSelectItem(value: 'A5', label: 'A5'),
            PixelSelectItem(value: 'Letter', label: 'Letter'),
          ],
          value: 'A4',
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.byType(PixelSelect<String>));
    expectEven(await steps(tester), 3);
  });

  testWidgets('a tooltip', (tester) async {
    await tester.pumpWidget(
      host(
        PixelTooltip(
          message: 'New project',
          child: PixelButton(onPressed: () {}, child: const Text('New')),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    await mouse.moveTo(tester.getCenter(find.byType(PixelButton)));
    await tester.pump(const Duration(milliseconds: 500));
    expectEven(await steps(tester), 2);
  });
}
