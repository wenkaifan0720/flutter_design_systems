import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'support/english.dart';

// The tour finds an English word wherever a design system can leave one.
void main() {
  Future<List<String>> found(
    WidgetTester tester,
    Widget child, [
    StintLanguage language = StintLanguage.ar,
  ]) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.rtl, child: child),
    );
    final all = saidInEnglish(tester, language).toList();
    semantics.dispose();
    return all;
  }

  testWidgets('drawn, heard, in a tip and among the actions', (tester) async {
    final places = {
      'drawn alone': const ExcludeSemantics(child: Text('Not started')),
      'a name': Semantics(label: 'Not started', child: const SizedBox()),
      'a value': Semantics(
        label: 'المهمة',
        value: 'Not started',
        child: const SizedBox(),
      ),
      'a hint': Semantics(
        label: 'المهمة',
        hint: 'Not started',
        child: const SizedBox(),
      ),
      'a tip': Semantics(tooltip: 'Not started', child: const SizedBox()),
      'an action': Semantics(
        label: 'المهمة',
        customSemanticsActions: {
          const CustomSemanticsAction(label: 'Not started'): () {},
        },
        child: const SizedBox(),
      ),
    };
    for (final MapEntry(key: place, value: part) in places.entries) {
      expect(await found(tester, part), [
        'in English: Not started',
      ], reason: place);
    }
  });

  testWidgets('a name stays, and in English all may be', (tester) async {
    expect(await found(tester, const Text('Quill · ST-12.pdf')), isEmpty);
    expect(
      await found(tester, const Text('Not started'), StintLanguage.en),
      isEmpty,
    );
  });

  testWidgets('Spanish is told from English', (tester) async {
    expect(
      await found(tester, const Text('Enviar mensaje'), StintLanguage.es),
      isEmpty,
    );
    expect(
      await found(tester, const Text('Send message'), StintLanguage.es),
      isNotEmpty,
    );
  });
}
