import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// The tasks as a list with the open one beside them: the arrow keys open the next, as in a Mac's and an iPad's apps.
void main() {
  setUpAll(loadFaces);
  const w = StintWords();
  const mac = Size(1440, 900);

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=tasks&layout=list'));
    await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
    await wait(tester, 1600);
  }

  // The rows from the top, by their words.
  List<(double, String)> rows() => [
    for (final row in find.byType(GlassListRow).evaluate())
      if ((row.widget as GlassListRow).title case Text(:final data?)) ((row.renderObject! as RenderBox).localToGlobal(Offset.zero).dy, data),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  String? marked() => [
    for (final row in find.byType(GlassListRow).evaluate())
      if (row.widget case GlassListRow(selected: true, title: Text(:final data?))) data,
  ].singleOrNull;

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await wait(tester, 600);
  }

  testWidgets('after a click the arrows open the task above and below, and a letter one that starts with it', (tester) async {
    await open(tester, mac);
    final names = [for (final (_, name) in rows()) name];
    await tester.tapAt(tester.getCenter(find.text(names[1]).first), kind: PointerDeviceKind.mouse);
    await wait(tester, 800);
    expect(marked(), names[1]);
    expect(find.bySemanticsLabel(w.details), findsWidgets);

    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(marked(), names[2]);
    // The page beside it is that task's.
    expect(find.text(names[2]), findsAtLeast(2));
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(marked(), names[0]);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(marked(), names[0], reason: 'it ends there');

    final other = names.skip(1).firstWhere((name) => name[0] != names[0][0]);
    await key(tester, LogicalKeyboardKey(other.toLowerCase().codeUnitAt(0)));
    expect(marked(), startsWith(other[0]));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Tab comes to the rows at the first one, and goes on to what stands on it', (tester) async {
    await open(tester, mac);
    final names = [for (final (_, name) in rows()) name];
    String? at() {
      final box = FocusManager.instance.primaryFocus?.context?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return null;
      final y = box.localToGlobal(box.size.center(Offset.zero)).dy;
      for (final row in find.byType(GlassListRow).evaluate()) {
        final r = row.renderObject! as RenderBox;
        final top = r.localToGlobal(Offset.zero).dy;
        if (y > top && y < top + r.size.height && box.size.width > r.size.width / 2) {
          if ((row.widget as GlassListRow).title case Text(:final data?)) return data;
        }
      }
      return null;
    }

    final stops = <String>[];
    for (var i = 0; i < 60; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 50));
      if (at() case final name?) stops.add(name);
    }
    debugPrint('stops $stops of ${names.length}');
    expect(stops.first, names.first);
    expect(marked(), isNull, reason: 'Tab opens nothing');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
