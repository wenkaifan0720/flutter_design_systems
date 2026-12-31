// In a browser: a dialog has its title as its name, which Flutter's engine
// makes its description. Run with
// `flutter test --platform chrome test/dialog_name_page_test.dart`; the
// Dart VM has no page and skips it.
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

@JS('document.querySelector')
external _Element? _query(String selector);

@JS('document.getElementById')
external _Element? _byId(String id);

extension type _Element._(JSObject _) implements JSObject {
  external String? getAttribute(String name);

  external String? get textContent;

  external void click();
}

const _dialog = 'flt-semantics[role="dialog"]';
const _alert = 'flt-semantics[role="alertdialog"]';

// The name of the open dialog, as a browser reads it.
String? _name(String dialog) {
  final element = _query(dialog)!;
  final by = element.getAttribute('aria-labelledby');
  if (by == null) return element.getAttribute('aria-label');
  final title = _byId(by)!;
  return title.getAttribute('aria-label') ?? title.textContent;
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pumpAndSettle();
  // The page hears of a change once the script is through.
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
}

Future<void> _open(WidgetTester tester, Route<void> route) async {
  await tester.pumpWidget(harness(const SizedBox()));
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  navigator.push(route).ignore();
  await _rest(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The engine builds its semantics tree once assistive technology asks for
  // it, as a press on its placeholder does; before the test, which would
  // count the engine's hold on semantics as one it left behind.
  setUpAll(() => _query('flt-semantics-placeholder')?.click());

  testWidgets('an alert has its title as its name, also once that changes', (
    tester,
  ) async {
    final title = ValueNotifier('Delete the draft?');
    addTearDown(title.dispose);
    await _open(
      tester,
      RawModalDialogRoute<void>(
        isAlert: true,
        builder: (context, details) => ValueListenableBuilder(
          valueListenable: title,
          builder: (context, title, _) => RawAlertDialog(
            title: title,
            content: const Text('It cannot be brought back.'),
            actions: [RawDialogAction(label: 'Delete', onPressed: () {})],
            actionBuilder: (context, action, details) => Text(action.label),
          ),
        ),
      ),
    );
    expect(_name(_alert), 'Delete the draft?');
    expect(_query(_alert)!.getAttribute('aria-describedby'), isNull);
    title.value = 'Delete both drafts?';
    await _rest(tester);
    expect(_name(_alert), 'Delete both drafts?');
    expect(_query(_alert)!.getAttribute('aria-describedby'), isNull);
  });

  testWidgets("a dialog of a design system's own has its title as its name", (
    tester,
  ) async {
    await _open(
      tester,
      RawModalDialogRoute<void>(
        builder: (context, details) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                namesRoute: true,
                child: const Text('Draft details'),
              ),
              const Text('Written in May.'),
            ],
          ),
        ),
      ),
    );
    expect(_name(_dialog), 'Draft details');
    expect(_query(_dialog)!.getAttribute('aria-describedby'), isNull);
  });

  testWidgets('a semanticLabel stays the name', (tester) async {
    await _open(
      tester,
      RawModalDialogRoute<void>(
        semanticLabel: 'Draft',
        builder: (context, details) => RawAlertDialog(
          title: 'Draft details',
          actionBuilder: (context, action, details) => Text(action.label),
        ),
      ),
    );
    expect(_name(_dialog), 'Draft');
    expect(_query(_dialog)!.getAttribute('aria-labelledby'), isNull);
  });
}
