@Tags(['alone'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';

// The first frame is on the screen, which a test never tells.
class _Binding extends AutomatedTestWidgetsFlutterBinding {
  @override
  Future<void> get waitUntilFirstFrameRasterized async {}
}

// The warm-up of an app that goes, and that comes back. One test: a file has one warm-up.
void main() {
  _Binding();

  testWidgets(
    'the warm-up ends with the last host, and begins again with the next',
    (t) async {
      WarmUp.web = true;
      GlassPrograms.byItself = true;
      addTearDown(() {
        WarmUp.web = false;
        GlassPrograms.byItself = false;
      });
      var drawn = 0;
      void count() {
        if (GlassPrograms.trial.value != null) drawn++;
      }

      GlassPrograms.trial.addListener(count);
      addTearDown(() => GlassPrograms.trial.removeListener(count));
      Future<void> wait() async {
        for (var i = 0; i < 600 && drawn == 0; i++) {
          await t.pump(const Duration(milliseconds: 50));
          // What it draws is drawn for real.
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 2)),
          );
        }
      }

      const app = GlassApp(home: Center(child: Text('Hello')));
      await t.runAsync(GlassPrograms.load);
      await t.pumpWidget(app);
      // Somebody holds a finger on it, so the warm-up waits.
      final finger = await t.startGesture(const Offset(50, 50));
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(seconds: 1));
      expect(drawn, 0);
      await finger.up();

      // The app goes. Nothing may be on its way any more, or the test would fail for it as it ends.
      await t.pumpWidget(const SizedBox());
      await wait();
      expect(drawn, 0, reason: 'nobody is there');
      expect(t.binding.hasScheduledFrame, isFalse);

      await t.pumpWidget(app);
      await wait();
      expect(drawn, greaterThan(0), reason: 'the next one gets it');
      await t.pumpWidget(const SizedBox());
    },
  );
}
