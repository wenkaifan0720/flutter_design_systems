// Every piece a pointer works shows the hover cue under a resting mouse: on
// every sheet of the gallery, the mouse rests on each control a tap or a drag
// works, and a moulded surface in that control's box must show the cue (its
// fine rim). A piece of a one-piece part (a segment, a tab, a bar's place)
// shows it on its own box, not the whole part's. Charts are plates: a mouse
// resting on one shows nothing, and they are left out.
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

/// The controls a tap or a drag works, with their boxes on the screen.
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

/// The boxes of the moulded surfaces showing the cue now.
List<Rect> _cued(WidgetTester tester) => [
  for (final r in tester.allRenderObjects)
    if (r is RenderBox &&
        r.attached &&
        r.hasSize &&
        r.runtimeType.toString() == 'RenderPolariscopeSurface' &&
        r.toDiagnosticsNode().getProperties().any(
          (p) => p.name == 'cue' && ((p.value as double?) ?? 0) > 0,
        ))
      r.localToGlobal(Offset.zero) & r.size,
];

void main() {
  const sheets = {
    'parts': PartsSheet(),
    'forms': FormsSheet(),
    'pickers': PickersSheet(),
    'lists': ListsSheet(),
    'navigation': NavigationSheet(),
    'feedback': FeedbackSheet(),
  };
  for (final MapEntry(key: name, value: sheet) in sheets.entries) {
    testWidgets('every control on the $name sheet shows the cue under a '
        'resting mouse, on its own box', (tester) async {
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
      expect(controls.length, greaterThan(9));
      final away = _view.bottomRight(Offset.zero) - const Offset(1, 1);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: away);
      final missed = <String>[];
      for (final (label, box) in controls) {
        await mouse.moveTo(box.center);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final cued = _cued(tester).where((c) => c.overlaps(box));
        if (cued.isEmpty) missed.add('"$label" at $box');
        await mouse.moveTo(away);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(missed, isEmpty, reason: 'no cue under a resting mouse');
      expect(_cued(tester), isEmpty, reason: 'a cue left after the mouse');
      await mouse.removePointer();
      semantics.dispose();
    });
  }
}
