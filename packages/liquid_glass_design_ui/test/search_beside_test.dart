import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// All of a search field's glass begins to write, the lens and both ends, as on an iPhone (iOS 27.2) and on a Mac (macOS 27.3), where a click
// beside the words marks them too.
void main() {
  late TextEditingController text;
  late FocusNode focus;

  Future<Rect> show(WidgetTester t, {bool mac = false}) async {
    text = TextEditingController();
    focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    await ready(t, size: const Size(600, 400));
    final field = Center(
      child: SizedBox(
        width: 300,
        child: GlassSearchField(controller: text, focusNode: focus),
      ),
    );
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: mac ? GlassSizes.desktop(child: field) : field,
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
    return t.getRect(find.byType(GlassSearchField));
  }

  Future<void> press(WidgetTester t, Offset at, PointerDeviceKind kind) async {
    await t.tapAt(at, kind: kind);
    await t.pump(const Duration(milliseconds: 400));
  }

  Map<String, Offset> beside(Rect r) => {
    'start': Offset(r.left + 2, r.center.dy),
    'lens': Offset(r.left + 20, r.center.dy),
    'end': Offset(r.right - 2, r.center.dy),
  };

  for (final (name, mac, kind, platform) in [
    ('a finger', false, PointerDeviceKind.touch, TargetPlatform.iOS),
    (
      'the trackpad of an iPad',
      false,
      PointerDeviceKind.mouse,
      TargetPlatform.iOS,
    ),
    ('the mouse of a Mac', true, PointerDeviceKind.mouse, TargetPlatform.macOS),
  ]) {
    testWidgets('$name beside the words begins to write', (t) async {
      final r = await show(t, mac: mac);
      for (final MapEntry(key: place, value: at) in beside(r).entries) {
        await press(t, at, kind);
        expect(focus.hasFocus, isTrue, reason: place);
        focus.unfocus();
        await t.pump(const Duration(milliseconds: 400));
        expect(focus.hasFocus, isFalse);
      }
      for (final y in [r.top - 3, r.bottom + 3]) {
        await press(t, Offset(r.center.dx, y), kind);
        expect(focus.hasFocus, isFalse);
      }
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('a Mac marks the words with it', (t) async {
    final r = await show(t, mac: true);
    text.text = 'maple';
    await t.pump();
    await press(t, beside(r)['lens']!, PointerDeviceKind.mouse);
    expect(text.selection, const TextSelection(baseOffset: 0, extentOffset: 5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the button that clears still clears', (t) async {
    final r = await show(t);
    text.text = 'maple';
    await t.pump(const Duration(milliseconds: 400));
    await press(
      t,
      r.centerRight - const Offset(22, 0),
      PointerDeviceKind.touch,
    );
    expect(text.text, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
