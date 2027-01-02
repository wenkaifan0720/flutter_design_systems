@Tags(['alone'])
library;

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/reader_tree.dart';

/// Leaves out what it is told to, as Flutter does by itself before 3.50.3.
class _Binding extends ReaderTreeBinding {
  String? leavesOut;

  @override
  ui.SemanticsUpdateBuilder createSemanticsUpdateBuilder() =>
      _LeavesOut(super.createSemanticsUpdateBuilder(), leavesOut);
}

class _LeavesOut implements ui.SemanticsUpdateBuilder {
  _LeavesOut(this._builder, this._label);

  final ui.SemanticsUpdateBuilder _builder;
  final String? _label;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final named = invocation.namedArguments;
    if (invocation.memberName != #updateNode) {
      return Function.apply(_builder.updateCustomAction, null, named);
    }
    if (_label != null && named[#label] == _label) return null;
    return Function.apply(_builder.updateNode, null, named);
  }

  @override
  ui.SemanticsUpdate build() => _builder.build();
}

void main() {
  final binding = _Binding();

  // What has opened hangs from one node of the page, from none and then from
  // another.
  Future<void> moves(WidgetTester tester, {String? leavesOut}) async {
    Widget page(String? holder) => Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final label in ['First', 'Second'])
            Semantics(
              container: true,
              label: label,
              traversalParentIdentifier: label == holder ? 'menu' : null,
              child: const SizedBox(width: 40, height: 20),
            ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            traversalChildIdentifier: 'menu',
            child: const Text('In it'),
          ),
        ],
      ),
    );
    await tester.pumpWidget(page('First'));
    binding.leavesOut = leavesOut;
    await tester.pumpWidget(page(null));
    await tester.pumpWidget(page('Second'));
    binding.leavesOut = null;
  }

  for (final platform in [TargetPlatform.macOS, TargetPlatform.windows]) {
    final on = TargetPlatformVariant.only(platform);

    testWidgets('finds what moves and is not sent again', (tester) async {
      await moves(tester, leavesOut: 'In it');
      expect(
        tester.takeException(),
        isFlutterError.having(
          (error) => error.message,
          'message',
          allOf(contains('lose the page'), contains('not sent again')),
        ),
      );
    }, variant: on);

    testWidgets('lets pass what stays in its place', (tester) async {
      await tester.pumpWidget(const Center(child: SizedBox()));
      for (final words in ['Page', 'Changed', 'Page']) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Semantics(container: true, child: Text(words)),
          ),
        );
      }
    }, variant: on);
  }

  testWidgets('asks nothing elsewhere', (tester) async {
    await moves(tester, leavesOut: 'In it');
  }, variant: TargetPlatformVariant.mobile());
}
