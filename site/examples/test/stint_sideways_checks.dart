// A phone held sideways is low, and its notch lies at the side: on every page
// nothing runs over, with the text at 200 % too, nothing one presses lies under the
// notch, and the page is painted there too. That the last place can be reached is testNavigationKeys' affair, in
// each package.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

const _pages = {
  'Today': StintLaunch(),
  'Tasks': StintLaunch(place: Place.tasks),
  'Projects': StintLaunch(place: Place.projects),
  'Time': StintLaunch(place: Place.time),
  'Chats': StintLaunch(place: Place.chats),
  'Settings': StintLaunch(place: Place.settings),
  'a task': StintLaunch(place: Place.tasks, detail: true),
  'a project': StintLaunch(place: Place.projects, project: 'guide'),
};

/// What one can press, and where it is, cut by what it scrolls in.
Iterable<(SemanticsNode, String, Rect)> _pressed(WidgetTester tester) {
  final found = <(SemanticsNode, String, Rect)>[];
  void visit(SemanticsNode node, Matrix4 above) {
    final to = switch (node.transform) {
      final own? => above.multiplied(own),
      null => above,
    };
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent &&
        !data.flagsCollection.isHidden &&
        data.hasAction(SemanticsAction.tap)) {
      final said = data.label.isEmpty ? data.tooltip : data.label;
      found.add((
        node,
        said.split('\n').first,
        MatrixUtils.transformRect(to, node.rect),
      ));
    }
    node.visitChildren((child) {
      visit(child, to);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    if (view.owner?.semanticsOwner?.rootSemanticsNode case final root?) {
      visit(root, Matrix4.identity());
    }
  }
  return found;
}

/// How many pixels beside the page, [notch] wide at either side, show nothing: in an
/// app they are black.
Future<int> _bare(WidgetTester tester, double notch) async {
  final view = tester.binding.renderViews.single;
  final image = await (view.debugLayer! as OffsetLayer).toImage(
    Offset.zero & view.size,
  );
  final bytes = (await image.toByteData())!;
  final wide = image.width, side = notch.round();
  image.dispose();
  var bare = 0;
  for (var at = 0; at < bytes.lengthInBytes; at += 4) {
    final x = (at ~/ 4) % wide;
    if ((x < side || x >= wide - side) && bytes.getUint8(at + 3) < 255) bare++;
  }
  return bare;
}

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  for (final look in looks) {
    for (final (window, notch) in [
      (const Size(874, 402), 62.0),
      (const Size(667, 375), 0.0),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '$look: ${window.width.round()} x ${window.height.round()}, text '
          '${scale.round()}x: nothing runs over or lies under the notch',
          (tester) async {
            final semantics = tester.ensureSemantics();
            final padding = FakeViewPadding(
              left: notch,
              right: notch,
              bottom: notch / 3,
            );
            tester.view
              ..physicalSize = window
              ..devicePixelRatio = 1
              ..padding = padding
              ..viewPadding = padding;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            final under = <String>{};
            for (final MapEntry(key: page, value: launch) in _pages.entries) {
              final app = await tester.runAsync(
                () => studies.openStudy(look, launch),
              );
              await tester.pumpWidget(app!);
              await _rest(tester);
              expect(tester.takeException(), isNull, reason: page);
              if (notch > 0 && scale == 1) {
                final bare = await tester.runAsync(() => _bare(tester, notch));
                expect(bare, 0, reason: '$page has nothing beside the notch');
              }
              for (final (_, said, at) in _pressed(tester)) {
                // A row may run to the window's edge, under its words.
                if (at.center.dx < notch ||
                    at.center.dx > window.width - notch) {
                  under.add('$page: $said $at');
                }
              }
              await tester.pumpWidget(const SizedBox.shrink());
              await tester.pump(const Duration(seconds: 1));
            }
            // Liquid Glass's tab bar is as wide as the window, as on a phone held
            // upright: its keys lie over and under the notch, not behind it.
            if (look != 'liquid_glass') {
              expect(under, isEmpty, reason: 'These lie under the notch.');
            }
            semantics.dispose();
          },
          variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        );
      }
    }
  }
}
