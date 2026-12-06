/// Focus shows for the keyboard alone: a part a mouse pressed lies as it lay
/// before, with no glaze of focus, until a key moves the focus.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:keycap_ui/keycap_ui.dart';

final _desktop = TargetPlatformVariant.only(TargetPlatform.macOS);

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, route) =>
          KeycapTheme(data: KeycapThemeData.of(brightness), child: route!),
      home: Material(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: RepaintBoundary(
              key: _frame,
              child: SizedBox(width: 320, child: child),
            ),
          ),
        ),
      ),
    );

final _frame = GlobalKey();

// The part as drawn: its pixels, so a focus shown by a glaze, a glow or a
// ring all count.
Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

void main() {
  final parts = <String, Widget>{
    'KeycapButton': KeycapButton(onPressed: () {}, child: const Text('Plan')),
    'KeycapCheckbox': KeycapCheckbox(
      value: true,
      onChanged: (_) {},
      semanticLabel: 'Done',
    ),
    'KeycapSwitch': KeycapSwitch(
      value: true,
      onChanged: (_) {},
      semanticLabel: 'Alerts',
    ),
    'KeycapSegmentedButton': KeycapSegmentedButton<String>(
      segments: const [
        KeycapSegment(value: 'd', label: Text('Day')),
        KeycapSegment(value: 'w', label: Text('Week')),
      ],
      selected: const {'d'},
      onSelectionChanged: (_) {},
    ),
    'KeycapToggleGroup': KeycapToggleGroup<String>(
      options: const [
        KeycapToggleOption(value: 'd', label: Text('Day')),
        KeycapToggleOption(value: 'w', label: Text('Week')),
      ],
      selected: const {'d'},
      onSelectionChanged: (_) {},
    ),
    'KeycapChip': KeycapChip(
      const Text('Vegan'),
      selected: true,
      onSelected: (_) {},
    ),
    'KeycapRadioGroup': KeycapRadioGroup<String>(
      options: const ['d', 'w'],
      groupValue: 'd',
      labelOf: (v) => v == 'd' ? 'Day' : 'Week',
      onChanged: (_) {},
    ),
    'KeycapListTile': KeycapListTile(title: const Text('Pantry'), onTap: () {}),
    'KeycapCard': KeycapCard(onTap: () {}, child: const Text('Miso aubergine')),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name a mouse pressed shows no focus until a Tab', (
      tester,
    ) async {
      await tester.pumpWidget(_app(part));
      await tester.pumpAndSettle();
      final before = await _pixels(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(1, 1));
      addTearDown(mouse.removePointer);
      final target = tester.getCenter(find.byWidget(part));
      await mouse.moveTo(target);
      await mouse.down(target);
      await mouse.up();
      await tester.pumpAndSettle();
      // The pointer leaves, so nothing it hovers stays lit.
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(
        listEquals(await _pixels(tester), before),
        isTrue,
        reason: 'the part lies as it did before the click',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        listEquals(await _pixels(tester), before),
        isFalse,
        reason: 'a Tab shows the focus',
      );
    }, variant: _desktop);
  }
}
