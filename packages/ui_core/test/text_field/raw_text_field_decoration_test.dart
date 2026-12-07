// A RawTextField's builder lays out the field's whole frame, as a TextField's InputDecorator does: a tap anywhere in it
// reaches the field (its label, the room round the text, its help), the caret going to the nearest place in the text,
// and a RawInputDecorator inside it names the field's own node. A decorator in the builder made a second node round the
// field's (the field's actions on the outer one, its name on the inner), and its label asked for focus on a tap: a
// focused field lost focus as a mouse went down on the label, and on desktop and the web the tap selected all the text.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _field = ValueKey('field');

Widget _app(TextEditingController controller, FocusNode node) => WidgetsApp(
  color: const Color(0xFF000000),
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
      PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
  home: DefaultTextStyle(
    style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
    child: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: SizedBox(
          width: 300,
          child: RawTextField(
            key: _field,
            controller: controller,
            focusNode: node,
            builder: (context, field) => RawInputDecorator(
              labelText: 'Name',
              helperText: 'As on your passport',
              focusNode: node,
              builder: (context, parts) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?parts.label,
                  const SizedBox(height: 8),
                  parts.control,
                  const SizedBox(height: 8),
                  ?parts.helper,
                ],
              ),
              child: Container(
                key: const ValueKey('frame'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(border: Border.all()),
                child: field.editableText,
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a decorator in the builder names the field\'s one node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = TextEditingController();
    final node = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(node.dispose);
    await tester.pumpWidget(_app(controller, node));
    final field = tester.getSemantics(find.byType(EditableText));
    expect(
      field,
      isSemantics(
        isTextField: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        label: 'Name',
        hint: 'As on your passport',
        hasTapAction: true,
        hasFocusAction: true,
        currentValueLength: 0,
        textDirection: TextDirection.ltr,
      ),
    );
    // No node round it carries the field's actions.
    var parent = field.parent;
    while (parent != null) {
      expect(parent.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      parent = parent.parent;
    }
    handle.dispose();
  });

  for (final platform in [TargetPlatform.macOS, TargetPlatform.android]) {
    final kind = platform == TargetPlatform.android
        ? PointerDeviceKind.touch
        : PointerDeviceKind.mouse;
    testWidgets(
      'a tap on the label, the frame\'s edge or the help places the caret '
      '(${platform.name})',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        final controller = TextEditingController(text: 'Ada Lovelace');
        final node = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(node.dispose);
        await tester.pumpWidget(_app(controller, node));
        final whole = tester.getRect(find.byKey(_field));
        final frame = tester.getRect(find.byKey(const ValueKey('frame')));
        final label = tester.getRect(find.text('Name'));
        final help = tester.getRect(find.text('As on your passport'));
        final points = {
          'label': label.center,
          'the frame\'s top edge': Offset(frame.center.dx, frame.top + 1),
          'the frame\'s start edge': Offset(frame.left + 1, frame.center.dy),
          'the help': help.center,
          'the field\'s corner': whole.bottomRight - const Offset(1, 1),
        };
        for (final MapEntry(key: where, value: at) in points.entries) {
          node.unfocus();
          controller.selection = const TextSelection.collapsed(offset: -1);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.tapAt(at, kind: kind);
          await tester.pump(const Duration(milliseconds: 500));
          expect(node.hasFocus, isTrue, reason: where);
          expect(controller.selection.isCollapsed, isTrue, reason: where);
          // A second tap there keeps the focus.
          await tester.tapAt(at, kind: kind);
          await tester.pump(const Duration(milliseconds: 500));
          expect(node.hasFocus, isTrue, reason: '$where, focused');
        }
        debugDefaultTargetPlatformOverride = null;
      },
    );

    testWidgets(
      'a long press on the label focuses the field (${platform.name})',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        final controller = TextEditingController(text: 'Ada Lovelace');
        final node = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(node.dispose);
        await tester.pumpWidget(_app(controller, node));
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Name')),
          kind: kind,
        );
        await tester.pump(const Duration(milliseconds: 800));
        await gesture.up();
        await tester.pump(const Duration(milliseconds: 500));
        expect(node.hasFocus, isTrue);
        debugDefaultTargetPlatformOverride = null;
      },
    );
  }

  // Code that awaits a dialog often disposes the dialog's controller when the
  // dialog's future completes, while the field is still built as the dialog
  // leaves. The frame listens to the focus node and the controller once, not
  // again at each build, so that last build does not touch the controller.
  testWidgets('a frame built again after its controller is disposed, as its '
      'route leaves, does not listen to the controller again', (tester) async {
    final controller = TextEditingController(text: 'Ada Lovelace');
    final node = FocusNode();
    addTearDown(node.dispose);
    late StateSetter rebuild;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return RawTextField(
              controller: controller,
              focusNode: node,
              builder: (context, field) => Padding(
                padding: const EdgeInsets.all(12),
                child: field.editableText,
              ),
            );
          },
        ),
      ),
    );
    controller.dispose();
    rebuild(() {});
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
