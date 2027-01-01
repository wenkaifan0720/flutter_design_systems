// A MinimalMultiSelect that finds its options as people type, and one with a
// long option.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  Widget app(Widget child) => MinimalApp(
    home: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(width: 240, child: child),
      ),
    ),
  );

  testWidgets('finds its options as people type, and says when it cannot', (
    tester,
  ) async {
    var values = <String>[];
    final asked = <String>[];
    var answer = Completer<Iterable<String>>();
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => MinimalMultiSelect<String>(
            semanticLabel: 'People',
            values: values,
            search: (text) {
              asked.add(text);
              return answer.future;
            },
            onChanged: (chosen) => setState(() => values = chosen),
          ),
        ),
      ),
    );
    final words = MinimalLocalizations.of(
      tester.element(find.byType(MinimalMultiSelect<String>)),
    );
    await tester.tap(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'an');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(asked.last, 'an');
    expect(find.text('Ana'), findsNothing);
    answer.complete(['Ana', 'Anders']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    expect(values, ['Ana']);

    answer = Completer();
    await tester.enterText(find.byType(EditableText), 'be');
    await tester.pump();
    answer.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text(words.tryAgain), findsOneWidget);
  });

  testWidgets('without a label it has a name for a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        MinimalMultiSelect<String>(
          semanticLabel: 'People',
          values: const [],
          options: const ['Ana'],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('People'), findsNothing);
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(label: 'People', isTextField: true),
    );
    handle.dispose();
  });

  testWidgets('a long choice is shortened, and can still be removed', (
    tester,
  ) async {
    const long = 'The long field guide to mosses, ferns and lichens';
    var values = [long];
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => MinimalMultiSelect<String>(
            labelText: 'Projects',
            values: values,
            options: const [long],
            onChanged: (chosen) => setState(() => values = chosen),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final field = tester.getRect(find.byType(MinimalMultiSelect<String>));
    final cross = find.bySemanticsLabel(
      MinimalLocalizations.of(tester.element(find.text(long))).removeItem(long),
    );
    expect(tester.getRect(cross).right, lessThanOrEqualTo(field.right));
    await tester.tap(cross);
    await tester.pumpAndSettle();
    expect(values, isEmpty);
  });
}
