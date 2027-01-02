// Stint's Phone, Tablet and Desktop buttons on the documentation page choose
// the device its app is drawn for: a reader at another one sees controls as
// high as one who has it.
import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:design_system_examples/preview_platform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

void main() {
  for (final id in looks) {
    testWidgets('$id: Stint is as high for every reader', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final android = studies.android.contains(id);

      /// The height of each button, field and row of [page] for [reader].
      Future<List<String>> heights(
        TargetPlatform reader,
        String device,
        Size window,
        String page,
      ) async {
        debugDefaultTargetPlatformOverride = reader;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        tester.view.physicalSize = window;
        final launch = StintLaunch.fromUri(
          Uri.parse('https://stint.example/?page=$page&theme=day'),
        );
        final settings = StintSettings(launch);
        final app = await tester.runAsync(
          () => studies.openStudy(id, launch.sharing(settings)),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          PreviewPlatform(
            platform: previewPlatform({'device': device}, android: android),
            child: app!,
          ),
        );
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        final found = <String>[];
        void look(SemanticsNode node) {
          final data = node.getSemanticsData();
          // A tab and an item of a menu are buttons as well on a desktop.
          final kind = data.flagsCollection.isTextField
              ? 'field'
              : data.role == SemanticsRole.tab ||
                    data.role == SemanticsRole.menuItem
              ? 'row'
              : data.flagsCollection.isButton
              ? 'button'
              : data.hasAction(SemanticsAction.tap)
              ? 'row'
              : null;
          // Android alone also names an icon button beside its tooltip. The clock
          // runs on from one reading to the next.
          final said = (data.label.isEmpty ? data.tooltip : data.label)
              .replaceAll(RegExp(r'\d+:\d{2}:\d{2}'), 'the time');
          if (kind != null) {
            found.add(
              '$kind ${said.split('\n').first} '
              '${node.rect.height.toStringAsFixed(1)}',
            );
          }
          node.visitChildren((child) {
            look(child);
            return true;
          });
        }

        look(
          tester
              .binding
              .renderViews
              .first
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        return found;
      }

      final semantics = tester.ensureSemantics();
      final phone = android ? TargetPlatform.android : TargetPlatform.iOS;
      const small = Size(390, 844), wide = Size(1440, 900);
      for (final page in ['tasks', 'chat', 'settings']) {
        final own = await heights(phone, 'phone', small, page);
        if (page == 'chat') {
          expect(own.where((e) => e.startsWith('field')), isNotEmpty);
        }
        expect(own.where((e) => e.startsWith('button')), isNotEmpty);
        expect(
          await heights(TargetPlatform.macOS, 'phone', small, page),
          own,
          reason: '$page under Phone on a Mac',
        );
        expect(
          await heights(TargetPlatform.iOS, 'desktop', wide, page),
          await heights(TargetPlatform.macOS, 'desktop', wide, page),
          reason: '$page under Desktop on an iPhone',
        );
      }
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
