// The numbers of a picker stay whole when it is pulled past its end. Run it
// with `flutter test --platform chrome test/picker_past_its_end_page_test.dart`.
@TestOn('browser')
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _black = Color(0xFF000000);

Widget _faded(Widget wheel) => ShaderMask(
  blendMode: BlendMode.dstIn,
  shaderCallback: (box) =>
      const LinearGradient(colors: [_black, _black]).createShader(box),
  child: wheel,
);

void main() {
  // How many points of the last numbers are drawn.
  Future<int> drawn(WidgetTester tester, {required bool faded}) async {
    await tester.pumpWidget(
      Directionality(
        key: UniqueKey(),
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            child: SizedBox(
              width: 200,
              child: RawPicker(
                columns: (_) => [
                  RawPickerColumn(itemCount: 14, itemLabel: (i) => '${i + 1}'),
                ],
                selection: const [13],
                onChanged: (_) {},
                itemExtent: 40,
                itemBuilder: (_, item) => Center(
                  child: Text(
                    item.label,
                    style: const TextStyle(color: _black, fontSize: 20),
                  ),
                ),
                columnBuilder: (_, _, wheel) => faded ? _faded(wheel) : wheel,
              ),
            ),
          ),
        ),
      ),
    );
    final last = find.text('14');
    final rest = tester.getCenter(last).dy;
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(RawPicker)),
    );
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, -9));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.getCenter(last).dy, lessThan(rest - 20));
    final box = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(RawPicker),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    final points = (await tester.runAsync(() async {
      final image = await box.toImage();
      final data = (await image.toByteData())!;
      image.dispose();
      var count = 0;
      for (var i = 3; i < data.lengthInBytes; i += 4) {
        if (data.getUint8(i) > 127) count++;
      }
      return count;
    }))!;
    await finger.up();
    await tester.pumpAndSettle();
    return points;
  }

  testWidgets('a fade cuts nothing off a picker past its end', (tester) async {
    final whole = await drawn(tester, faded: false);
    expect(whole, greaterThan(0));
    expect(await drawn(tester, faded: true), closeTo(whole, whole * .02));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
