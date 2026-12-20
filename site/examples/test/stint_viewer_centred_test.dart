// A file's viewer on a desk is a dialog centred in the window in every look,
// as Minimal's own rule for its task sheets says (a dialog from 600 px);
// on Minimal's phone it is the sheet at the bottom edge a drag down closes.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

Future<Rect> openViewer(WidgetTester tester, String look, Size window) async {
  tester.view
    ..physicalSize = window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = await tester.runAsync(
    () =>
        studies.openStudy(look, StintLaunch(place: Place.tasks, detail: true)),
  );
  await tester.pumpWidget(app!);
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  final row = find.textContaining('studio-map-v3', findRichText: true).first;
  await tester.ensureVisible(row);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(row);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  return tester.getRect(find.byType(ViewerKeys).last);
}

void main() {
  // Material's and Cupertino's viewers are Flutter's own dialog and sheet.
  for (final look in looks.where((l) => l != 'material' && l != 'cupertino')) {
    testWidgets('$look: the viewer stands centred on a desk', (tester) async {
      final viewer = await openViewer(tester, look, const Size(1440, 900));
      // Its middle within a tenth of the window's height of the window's.
      expect((viewer.center.dy - 450).abs(), lessThan(90), reason: '$viewer');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets("minimal: the viewer is the phone's bottom sheet", (
    tester,
  ) async {
    final viewer = await openViewer(tester, 'minimal', const Size(390, 844));
    expect(viewer.bottom, greaterThan(844 - 80), reason: '$viewer');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
