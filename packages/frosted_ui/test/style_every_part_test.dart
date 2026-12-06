import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

// Every part takes a style: the parts 2.0's first pass left without one (the
// fields that wrap a text field or a well of their own, the pickers, the
// sheets and the range slider) draw it, and draw as before without it.
const _style = FrostedStyle(
  backgroundColor: WidgetStatePropertyAll(Color(0xFFE0457B)),
  foregroundColor: WidgetStatePropertyAll(Color(0xFF1B5E20)),
  sideColor: WidgetStatePropertyAll(Color(0xFF0D47A1)),
);

const _shot = Key('shot');

Future<Uint8List> _pixels(WidgetTester t, Widget part) async {
  t.view.physicalSize = const Size(420, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, page) => FrostedHost(child: page!),
      home: Align(
        alignment: Alignment.topCenter,
        child: RepaintBoundary(
          key: _shot,
          child: Padding(padding: const EdgeInsets.all(16), child: part),
        ),
      ),
    ),
  );
  await t.pump(const Duration(seconds: 1));
  final bytes = await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

final _parts = <String, Widget Function(FrostedStyle? style)>{
  'FrostedPasswordField': (s) =>
      FrostedPasswordField(style: s, labelText: 'Password', onChanged: (_) {}),
  'FrostedTextArea': (s) =>
      FrostedTextArea(style: s, labelText: 'Notes', onChanged: (_) {}),
  'FrostedAmountField': (s) =>
      FrostedAmountField(style: s, labelText: 'Amount', onChanged: (_) {}),
  'FrostedNumberField': (s) => FrostedNumberField(
    style: s,
    labelText: 'Guests',
    value: 2,
    onChanged: (_) {},
  ),
  'FrostedDateField': (s) => FrostedDateField(
    style: s,
    labelText: 'Day',
    value: DateTime(2026, 3, 12),
    onChanged: (_) {},
  ),
  'FrostedSearchField': (s) =>
      FrostedSearchField(style: s, hintText: 'Search', onChanged: (_) {}),
  'FrostedInputOtp': (s) =>
      FrostedInputOtp(style: s, labelText: 'Code', onChanged: (_) {}),
  'FrostedDatePicker': (s) => FrostedDatePicker(
    style: s,
    value: DateTime(2026, 3, 12),
    currentDate: DateTime(2026, 3, 10),
    onChanged: (_) {},
  ),
  'FrostedTimePicker': (s) => FrostedTimePicker(
    style: s,
    value: const FrostedTime(hour: 9, minute: 30),
    onChanged: (_) {},
  ),
  'FrostedRangeSlider': (s) => FrostedRangeSlider(
    style: s,
    values: const RawRangeValues(.2, .7),
    onChanged: (_) {},
  ),
  'FrostedSheetHead': (s) =>
      FrostedSheetHead(style: s, title: const Text('Share')),
  'FrostedSheetCard': (s) =>
      FrostedSheetCard(style: s, child: const SizedBox(height: 120)),
  'FrostedSheetShell': (s) => FrostedSheetShell(
    style: s,
    title: const Text('Share'),
    children: const [SizedBox(height: 60)],
  ),
  'FrostedBottomSheet': (s) => FrostedBottomSheet(
    style: s,
    title: const Text('Share'),
    child: const SizedBox(height: 60),
  ),
  'FrostedSheet': (s) => FrostedSheet(
    style: s,
    title: const Text('Filters'),
    children: const [SizedBox(height: 60)],
  ),
};

void main() {
  for (final MapEntry(key: name, value: build) in _parts.entries) {
    testWidgets('$name draws its style, and as before without one', (t) async {
      final plain = await _pixels(t, build(null));
      final unset = await _pixels(t, build(const FrostedStyle()));
      final styled = await _pixels(t, build(_style));
      expect(unset, plain, reason: 'an empty style moves nothing');
      expect(styled, isNot(plain), reason: 'the style reaches the part');
    });
  }
}
