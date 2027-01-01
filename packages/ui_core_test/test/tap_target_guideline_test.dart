// DesignTapTargetGuideline: a typed date or time is one target, its parts none.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/guidelines.dart';

import 'behaviour_harness.dart';

const _floor = DesignTapTargetGuideline(size: Size.square(40));

Widget _button(String label, Size size) => Semantics(
  container: true,
  button: true,
  label: label,
  onTap: () {},
  child: SizedBox.fromSize(size: size),
);

// A time in a frame of [height], with a button of [button] at its end.
Widget _time({
  double height = 40,
  Size button = const Size.square(40),
  bool enabled = true,
}) => Center(
  child: RawTimeField(
    value: const RawTimeOfDay(hour: 9, minute: 30),
    onChanged: enabled ? (_) {} : null,
    segmentBuilder: (context, part) => SizedBox(
      width: 18,
      height: height,
      child: Center(
        child: Text(part.text, style: const TextStyle(fontSize: 8)),
      ),
    ),
    frameBuilder: (context, states, parts) => SizedBox(
      width: 200,
      height: height,
      child: Row(children: [parts, const Spacer(), _button('Clock', button)]),
    ),
  ),
);

void main() {
  Future<Evaluation> read(
    WidgetTester tester,
    Widget child, [
    AccessibilityGuideline guideline = _floor,
  ]) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness(child));
    final read = await guideline.evaluate(tester);
    semantics.dispose();
    return read;
  }

  testWidgets('a part as narrow as its figures belongs to its field', (
    tester,
  ) async {
    const plain = MinimumTapTargetGuideline(size: Size.square(40), link: '');
    expect((await read(tester, _time(), plain)).reason, contains('Hour'));
    final all = await read(tester, _time());
    expect(all.passed, isTrue, reason: all.reason);
  });

  testWidgets('the field is held to the size', (tester) async {
    final low = await read(
      tester,
      _time(height: 30, button: const Size(40, 30)),
    );
    expect(low.passed, isFalse);
    expect(low.reason, contains('typed field of at least Size(40.0, 40.0)'));
    expect(low.reason, contains('Size(200.0, 30.0)'));
    expect(low.reason, isNot(contains('Hour')));
    // One that is off takes no tap.
    final off = await read(tester, _time(enabled: false));
    expect(off.passed, isTrue, reason: off.reason);
  });

  testWidgets('a day and a time in one frame are one field', (tester) async {
    Widget both(double height) => Center(
      child: RawDateTimeField(
        value: DateTime(2026, 12, 10, 9, 30),
        onChanged: (_) {},
        segmentBuilder: (context, part) => Text(part.text),
        frameBuilder: (context, states, parts) => SizedBox(
          height: height,
          child: Center(child: parts),
        ),
      ),
    );
    final high = await read(tester, both(40));
    expect(high.passed, isTrue, reason: high.reason);
    final low = await read(tester, both(32));
    expect(low.passed, isFalse);
    expect('typed field'.allMatches(low.reason!), hasLength(1));
  });

  testWidgets('two times in one frame are one field', (tester) async {
    Widget both(double height) => Center(
      child: RawTimeRangeField(
        value: const RawTimeRange(
          RawTimeOfDay(hour: 9, minute: 0),
          RawTimeOfDay(hour: 17, minute: 30),
        ),
        onChanged: (_) {},
        segmentBuilder: (context, part) => Text(part.text),
        frameBuilder: (context, states, parts) => SizedBox(
          height: height,
          child: Center(child: parts),
        ),
      ),
    );
    final high = await read(tester, both(40));
    expect(high.passed, isTrue, reason: high.reason);
    final low = await read(tester, both(32));
    expect(low.passed, isFalse);
    expect('typed field'.allMatches(low.reason!), hasLength(1));
  });

  testWidgets('so is a button in it, and one beside it', (tester) async {
    final inIt = await read(tester, _time(button: const Size(24, 40)));
    expect(inIt.passed, isFalse);
    expect(inIt.reason, contains('Clock'));
    final beside = await read(
      tester,
      Column(children: [_time(), _button('Save', const Size(40, 24))]),
    );
    expect(beside.passed, isFalse);
    expect(beside.reason, contains('Save'));
  });
}
