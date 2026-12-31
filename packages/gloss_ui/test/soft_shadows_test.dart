// No part casts a shadow the web's engine blurs in passes of its own. It did so for
// every key, pill and recess, again in every frame of a scroll: up to 48 passes on a
// phone, where a page has time for a dozen.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Gloss', mostOnWeb: 0);

// The check paints a field that has the focus on a canvas that keeps no layers:
// those the field makes for its selection stay behind.
final _leaks = LeakTesting.settings.withIgnored(classes: ['LeaderLayer']);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the everyday parts, ${brightness.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(1206, 3600)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      // Each part shows the keys' focus, too.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final field = FocusNode();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        GlossApp(
          theme: GlossThemeData.light(),
          darkTheme: GlossThemeData.dark(),
          brightness: brightness,
          home: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 16,
              children: [
                GlossTextField(focusNode: field, labelText: 'Name'),
                GlossButton(onPressed: () {}, child: const Text('Save')),
                GlossButton(
                  onPressed: () {},
                  autofocus: true,
                  child: const Text('Send'),
                ),
                const GlossButton(onPressed: null, child: Text('Later')),
                for (final on in [true, false]) ...[
                  GlossSwitch(
                    value: on,
                    semanticLabel: 'Alerts',
                    onChanged: (_) {},
                  ),
                  GlossCheckbox(
                    value: on,
                    semanticLabel: 'Done',
                    onChanged: (_) {},
                  ),
                  GlossChip(
                    label: const Text('Mine'),
                    selected: on,
                    onSelected: (_) {},
                  ),
                ],
                GlossSlider(
                  value: 0.4,
                  semanticLabel: 'Volume',
                  onChanged: (_) {},
                ),
                const GlossProgressBar(value: 0.6, semanticLabel: 'Copied'),
                const GlossCard(child: Text('Today')),
                const GlossBadge(count: 3, child: Text('Mail')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(await tester.runDesignCheck(_check), hasNoDesignProblems);

      field.requestFocus();
      await tester.pumpAndSettle();
      expect(await tester.runDesignCheck(_check), hasNoDesignProblems);

      final held = await tester.startGesture(
        tester.getCenter(find.text('Save')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      await held.up();
      await tester.pumpAndSettle();
    }, experimentalLeakTesting: _leaks);
  }
}
