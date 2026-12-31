// A bare app for the behaviour tests: no Material, no Cupertino. WidgetsApp
// gives MediaQuery, focus, the default shortcuts (Enter, Space, Escape, Tab)
// and a Navigator with an Overlay; [harness] sets the reader's settings.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// [home] in a bare app, as a reader with [textDirection], [textScale],
/// Reduce Motion ([reduceMotion]) and a screen reader
/// ([accessibleNavigation]) sees it. [wrap] goes around the navigator
/// (a toaster). [shortcuts] replaces those of the platform.
Widget harness(
  Widget home, {
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
  bool reduceMotion = false,
  bool accessibleNavigation = false,
  TransitionBuilder? wrap,
  Map<ShortcutActivator, Intent>? shortcuts,
}) {
  return WidgetsApp(
    shortcuts: shortcuts,
    color: const Color(0xFF000000),
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
    home: home,
    builder: (context, navigator) {
      final data = MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
        accessibleNavigation: accessibleNavigation,
      );
      return MediaQuery(
        data: data,
        child: Directionality(
          textDirection: textDirection,
          child: DefaultTextStyle(
            style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
            child: wrap?.call(context, navigator) ?? navigator!,
          ),
        ),
      );
    },
  );
}

/// iOS's Reduce Motion, [on] for the rest of the test: the platform's
/// `reduceMotion` alone, which MediaQuery does not carry. (Android's Remove
/// animations sets `disableAnimations` alone, and the web's
/// prefers-reduced-motion both; [harness]'s `reduceMotion` sets
/// `disableAnimations`.)
void iosReduceMotion(WidgetTester tester, {bool on = true}) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(reduceMotion: on);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// A plain face for a pressable in the reference painters: [label] in a box.
Widget plainFace(String label, {Key? key}) => Container(
  key: key,
  color: const Color(0xFFE0E0E0),
  padding: const EdgeInsets.all(8),
  child: Text(label),
);

/// A plain text input for the reference painters.
Widget plainField({
  required TextEditingController controller,
  required FocusNode focusNode,
  VoidCallback? onSubmitted,
  ValueChanged<String>? onChanged,
  bool obscureText = false,
  Key? key,
  double width = 200,
}) => SizedBox(
  key: key,
  width: width,
  child: EditableText(
    controller: controller,
    focusNode: focusNode,
    obscureText: obscureText,
    style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
    cursorColor: const Color(0xFF000000),
    backgroundCursorColor: const Color(0xFF808080),
    onChanged: onChanged,
    onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
  ),
);

/// The semantics tree's owner, for performing a screen reader's action:
/// the one view's.
SemanticsOwner semanticsOwner() =>
    WidgetsBinding.instance.renderViews.first.owner!.semanticsOwner!;

/// The first node in the semantics tree that is a text field.
SemanticsNode textFieldNode() {
  SemanticsNode? found;
  bool visit(SemanticsNode node) {
    if (node.flagsCollection.isTextField) {
      found = node;
      return false;
    }
    node.visitChildren(visit);
    return found == null;
  }

  semanticsOwner().rootSemanticsNode!.visitChildren(visit);
  return found!;
}

/// [node]'s box in the view, in logical pixels: the root's transform
/// scales by [ratio].
Rect globalRect(SemanticsNode node, double ratio) {
  var rect = node.rect;
  for (SemanticsNode? n = node; n != null; n = n.parent) {
    if (n.transform != null) {
      rect = MatrixUtils.transformRect(n.transform!, rect);
    }
  }
  return Rect.fromLTRB(
    rect.left / ratio,
    rect.top / ratio,
    rect.right / ratio,
    rect.bottom / ratio,
  );
}

/// A heading and the text under it, as a page shows them: two nodes, the
/// heading a header.
Widget headingAndText() => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    Semantics(header: true, child: const Text('Tide tables')),
    const Text('Low water at 7:10'),
  ],
);

/// That [headingAndText]'s heading and text are two nodes, as with nothing
/// round them: a wrapper's own node would merge them into one header.
void expectHeadingAndTextApart(WidgetTester tester) {
  final heading = tester.getSemantics(find.text('Tide tables'));
  final text = tester.getSemantics(find.text('Low water at 7:10'));
  expect(heading.label, 'Tide tables');
  expect(heading.flagsCollection.isHeader, isTrue);
  expect(text.label, 'Low water at 7:10');
  expect(text.flagsCollection.isHeader, isFalse);
}

var _fingerDevice = 900;

/// What a touch web build sends as a finger lifts at [at]: the browser's
/// pointerleave, which Flutter's web engine passes on as a hover of kind
/// touch (the events' default kind) from a new device. No exit ever follows
/// it.
Future<void> fingerLifts(WidgetTester tester, Offset at) async {
  final device = _fingerDevice++;
  tester.binding.handlePointerEvent(
    PointerAddedEvent(device: device, position: at),
  );
  tester.binding.handlePointerEvent(
    PointerHoverEvent(device: device, position: at),
  );
  await tester.pump();
}
