// A resting mouse loads the plastic under it: on every sheet of the gallery,
// the mouse rests on each control a tap or a drag works, and the plastic
// under the pointer must hold a load there (a key, a segment's track, a
// row, a day), or, where the control hears the mouse and its plastic does
// not (a checkbox's label, a thumb or a drum over the plastic), the
// control's own plastic must. A dial is a ring: it is probed on its bezel,
// not over the hole. A colour pad is printed colour, no plastic: its handle
// takes the load, and the pad is left out. Names one picks between (segments,
// tabs, the places of a bar or a rail) must stay still under a mouse, and leave
// the plastic behind them still: a light under each name it passed read as a
// choice. When the mouse leaves, every load relaxes.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui_example/sheets/feedback.dart';
import 'package:polariscope_ui_example/sheets/forms.dart';
import 'package:polariscope_ui_example/sheets/lists.dart';
import 'package:polariscope_ui_example/sheets/navigation.dart';
import 'package:polariscope_ui_example/sheets/parts.dart';
import 'package:polariscope_ui_example/sheets/pickers.dart';

const _view = Size(1280, 3200);

/// The controls a tap or a drag works, as the platform gets them (a node
/// merged into its parent is part of that control, not one of its own),
/// with their boxes on the screen.
List<(String, Rect)> _controls(SemanticsNode root) {
  final out = <(String, Rect)>[];
  void visit(SemanticsNode n, Matrix4 m) {
    final t = n.transform == null ? m : (m.clone()..multiply(n.transform!));
    final d = n.getSemanticsData();
    final r = MatrixUtils.transformRect(t, n.rect);
    final off =
        // ignore: deprecated_member_use, the flags API both SDKs share
        (d.hasFlag(SemanticsFlag.hasEnabledState) &&
            // ignore: deprecated_member_use
            !d.hasFlag(SemanticsFlag.isEnabled)) ||
        n.isInvisible;
    if (!off &&
        !n.isMergedIntoParent &&
        (d.hasAction(SemanticsAction.tap) ||
            d.hasAction(SemanticsAction.increase)) &&
        r.width >= 4 &&
        r.height >= 4 &&
        (Offset.zero & _view).contains(r.bottomRight)) {
      out.add((d.label.isEmpty ? d.tooltip : d.label, r));
    }
    n.visitChildren((c) {
      visit(c, t);
      return true;
    });
  }

  visit(root, Matrix4.identity());
  return out;
}

/// The boxes of the moulded surfaces holding a load now.
List<Rect> _loaded(WidgetTester tester) => [
  for (final r in tester.allRenderObjects)
    if (r is RenderBox &&
        r.attached &&
        r.hasSize &&
        r.runtimeType.toString() == 'RenderPolariscopeSurface' &&
        r.toDiagnosticsNode().getProperties().any(
          (p) =>
              p.name == 'loads' &&
              ((p.value as Iterable<Object?>?)?.isNotEmpty ?? false),
        ))
      r.localToGlobal(Offset.zero) & r.size,
];

final Finder _names = find.byWidgetPredicate(
  (widget) =>
      widget is PolariscopeSegmentedButton ||
      widget is PolariscopeTabBar ||
      widget is PolariscopeNavigationBar ||
      widget is PolariscopeNavigationRail && !widget.extended,
);

List<Rect> _rects(WidgetTester tester, Finder parts) => [
  for (var i = 0; i < parts.evaluate().length; i++) tester.getRect(parts.at(i)),
];

void main() {
  // Each sheet with the number of controls it holds: a control the platform
  // hears twice, or one the walk misses, changes the count.
  const sheets = {
    'parts': (PartsSheet(), 42),
    'forms': (FormsSheet(), 51),
    'pickers': (PickersSheet(), 81),
    'lists': (ListsSheet(), 32),
    'navigation': (NavigationSheet(), 30),
    'feedback': (FeedbackSheet(), 5),
  };
  for (final MapEntry(key: name, value: (sheet, count)) in sheets.entries) {
    testWidgets('the plastic under every control on the $name sheet takes '
        'a resting mouse', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = _view
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(PolariscopeApp(home: sheet));
      await tester.pump(const Duration(milliseconds: 400));
      final controls = _controls(
        tester
            .binding
            .renderViews
            .first
            .owner!
            .semanticsOwner!
            .rootSemanticsNode!,
      );
      expect(controls, hasLength(count));
      final away = _view.bottomRight(Offset.zero) - const Offset(1, 1);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: away);
      final missed = <String>[], lit = <String>[];
      final still = _rects(tester, _names);
      // A rail's action is a key as any other.
      final keys = _rects(
        tester,
        find.descendant(
          of: _names,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is PolariscopeButton || widget is PolariscopeIconButton,
          ),
        ),
      );
      var names = 0;
      for (final (label, box) in controls) {
        if (label == 'Saturation and brightness') continue;
        var took = false;
        // The centre, and for a ring its bezel.
        for (final at in [box.center, box.centerLeft + const Offset(8, 0)]) {
          await mouse.moveTo(at);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          took = _loaded(tester).any(
            (c) =>
                c.contains(at) ||
                (c.overlaps(box) &&
                    c.width * c.height <= 1.5 * box.width * box.height),
          );
          if (took) break;
        }
        bool within(Rect part) => part.contains(box.center);
        if (still.any(within) && !keys.any(within)) {
          names++;
          if (took) lit.add('"$label" at $box');
        } else if (!took) {
          missed.add('"$label" at $box');
        }
      }
      expect(missed, isEmpty, reason: 'no load under a resting mouse');
      expect(lit, isEmpty, reason: 'a load under a name one picks');
      if (still.isNotEmpty) expect(names, greaterThan(1));
      await mouse.removePointer();
      // A second: the sheets hold spinners that never settle.
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(_loaded(tester), isEmpty, reason: 'a load left after the mouse');
      semantics.dispose();
    });
  }
}
