import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// Beside an open popover or sheet Apple's screen readers have one thing more, after all that lies on it: what closes it.
void main() {
  const words = Text('Words on it');
  final page = Center(
    child: GlassButton(onPressed: () {}, child: const Text('Page')),
  );

  for (final (what, open) in <(String, Widget Function(ValueChanged<bool>))>[
    (
      'a popover',
      (ask) => Center(
        child: GlassPopover(
          open: true,
          onOpenChanged: ask,
          content: (_) => const SizedBox(width: 200, height: 100, child: words),
          child: GlassButton(onPressed: () {}, child: const Text('Page')),
        ),
      ),
    ),
    (
      'a confirmation dialog',
      (ask) => Center(
        child: GlassConfirmationDialog(
          open: true,
          onOpenChanged: ask,
          title: 'Words on it',
          actions: [GlassAlertAction(label: 'Discard', onPressed: () {})],
          child: GlassButton(onPressed: () {}, child: const Text('Page')),
        ),
      ),
    ),
    (
      'a sheet',
      (ask) => GlassSheet(
        open: true,
        onOpenChanged: ask,
        content: (_) => const SizedBox(height: 300, child: words),
        child: page,
      ),
    ),
  ]) {
    testWidgets(
      '$what is closed by the last thing a screen reader comes to',
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
      (t) async {
        final reader = t.ensureSemantics();
        final asked = <bool>[];
        await t.pumpWidget(GlassApp(home: open(asked.add)));
        await t.pumpAndSettle();
        final heard = [
          for (final it in t.semantics.simulatedAccessibilityTraversal())
            it.label,
        ];
        expect(heard, contains('Words on it'));
        if (defaultTargetPlatform == TargetPlatform.android) {
          expect(heard, isNot(contains('Dismiss')));
        } else {
          expect(heard.last, 'Dismiss');
          expect(heard.where((it) => it == 'Dismiss'), hasLength(1));
          t.semantics.tap(find.semantics.byLabel('Dismiss'));
          await t.pump();
          expect(asked, [false]);
        }
        reader.dispose();
      },
    );
  }

  testWidgets(
    'a sheet that stays has no such thing',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async {
      final reader = t.ensureSemantics();
      await t.pumpWidget(
        GlassApp(
          home: GlassSheet(
            open: true,
            dismissible: false,
            onOpenChanged: (_) {},
            content: (_) => const SizedBox(height: 300, child: words),
            child: page,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.semantics.byLabel('Dismiss'), findsNothing);
      reader.dispose();
    },
  );
}
