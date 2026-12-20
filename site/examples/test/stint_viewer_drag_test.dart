// A phone's file viewer is a sheet at the bottom edge that follows a finger
// dragged down: let go a little way down it settles back; flicked down it
// closes, as iOS's sheets do and Minimal's does.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  for (final look in ['cupertino', 'minimal']) {
    testWidgets('$look: the phone viewer follows a drag down', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(
          look,
          StintLaunch(place: Place.tasks, detail: true),
        ),
      );
      await tester.pumpWidget(app!);
      await _frames(tester);
      final row = find
          .textContaining('studio-map-v3', findRichText: true)
          .first;
      await tester.ensureVisible(row);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(row);
      await _frames(tester);
      final remove = find.text('Remove file');
      expect(remove, findsOneWidget, reason: 'the viewer is open');
      final rest = tester.getRect(remove);
      // From the line over the keys: the words under the picture.
      final from = rest.topCenter - const Offset(0, 40);

      // A little way down, let go slowly: it settles back.
      final gesture = await tester.startGesture(from);
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.getRect(remove).top, greaterThan(rest.top + 30));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await _frames(tester);
      expect(remove, findsOneWidget, reason: 'a short drag closed it');
      expect(tester.getRect(remove), rest);

      // Flicked down: it closes.
      await tester.flingFrom(from, const Offset(0, 300), 3000);
      await _frames(tester);
      expect(remove, findsNothing, reason: 'a flick left it open');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
