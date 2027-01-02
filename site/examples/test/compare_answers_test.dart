// Every look's "Compare answers" example keeps the answers it had: Try again
// adds one and shows it, the arrows go between them and stop at the ends, and
// a screen reader hears which one shows. It fits a phone at 200% text.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant_look;
import 'package:design_system_examples/components/chat-bubble/ant/compare_answers.dart'
    as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance_look;
import 'package:design_system_examples/components/chat-bubble/appliance/compare_answers.dart'
    as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal_look;
import 'package:design_system_examples/components/chat-bubble/brutal/compare_answers.dart'
    as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon_look;
import 'package:design_system_examples/components/chat-bubble/carbon/compare_answers.dart'
    as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic_look;
import 'package:design_system_examples/components/chat-bubble/civic/compare_answers.dart'
    as civic;
import 'package:design_system_examples/clay/theme.dart' as clay_look;
import 'package:design_system_examples/components/chat-bubble/clay/compare_answers.dart'
    as clay;
import 'package:design_system_examples/comic/theme.dart' as comic_look;
import 'package:design_system_examples/components/chat-bubble/comic/compare_answers.dart'
    as comic;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck_look;
import 'package:design_system_examples/components/chat-bubble/cyberdeck/compare_answers.dart'
    as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2_look;
import 'package:design_system_examples/components/chat-bubble/fluent2/compare_answers.dart'
    as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted_look;
import 'package:design_system_examples/components/chat-bubble/frosted/compare_answers.dart'
    as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss_look;
import 'package:design_system_examples/components/chat-bubble/gloss/compare_answers.dart'
    as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram_look;
import 'package:design_system_examples/components/chat-bubble/hologram/compare_answers.dart'
    as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper_look;
import 'package:design_system_examples/components/chat-bubble/hyper/compare_answers.dart'
    as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap_look;
import 'package:design_system_examples/components/chat-bubble/keycap/compare_answers.dart'
    as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer_look;
import 'package:design_system_examples/components/chat-bubble/lacquer/compare_answers.dart'
    as lacquer;
import 'package:design_system_examples/ledger/theme.dart' as ledger_look;
import 'package:design_system_examples/components/chat-bubble/ledger/compare_answers.dart'
    as ledger;
import 'package:design_system_examples/liquid_glass/theme.dart'
    as liquid_glass_look;
import 'package:design_system_examples/components/chat-bubble/liquid_glass/compare_answers.dart'
    as liquid_glass;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive_look;
import 'package:design_system_examples/components/chat-bubble/material_expressive/compare_answers.dart'
    as material_expressive;
import 'package:design_system_examples/minimal/theme.dart' as minimal_look;
import 'package:design_system_examples/components/chat-bubble/minimal/compare_answers.dart'
    as minimal;
import 'package:design_system_examples/neumorphism/theme.dart'
    as neumorphism_look;
import 'package:design_system_examples/components/chat-bubble/neumorphism/compare_answers.dart'
    as neumorphism;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights_look;
import 'package:design_system_examples/components/chat-bubble/northern_lights/compare_answers.dart'
    as northern_lights;
import 'package:design_system_examples/nothing/theme.dart' as nothing_look;
import 'package:design_system_examples/components/chat-bubble/nothing/compare_answers.dart'
    as nothing;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui_look;
import 'package:design_system_examples/components/chat-bubble/one_ui/compare_answers.dart'
    as one_ui;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art_look;
import 'package:design_system_examples/components/chat-bubble/pixel_art/compare_answers.dart'
    as pixel_art;
import 'package:design_system_examples/polariscope/theme.dart'
    as polariscope_look;
import 'package:design_system_examples/components/chat-bubble/polariscope/compare_answers.dart'
    as polariscope;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop_look;
import 'package:design_system_examples/components/chat-bubble/retro_desktop/compare_answers.dart'
    as retro_desktop;
import 'package:design_system_examples/sketch/theme.dart' as sketch_look;
import 'package:design_system_examples/components/chat-bubble/sketch/compare_answers.dart'
    as sketch;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum_look;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9_look;
import 'package:design_system_examples/components/chat-bubble/spectrum/compare_answers.dart'
    as spectrum;
import 'package:design_system_examples/components/chat-bubble/mac_os_9/compare_answers.dart'
    as mac_os_9;
import 'package:design_system_examples/streamline/theme.dart'
    as streamline_look;
import 'package:design_system_examples/components/chat-bubble/streamline/compare_answers.dart'
    as streamline;
import 'package:design_system_examples/studio/theme.dart' as studio_look;
import 'package:design_system_examples/components/chat-bubble/studio/compare_answers.dart'
    as studio;
import 'package:design_system_examples/terminal/theme.dart' as terminal_look;
import 'package:design_system_examples/components/chat-bubble/terminal/compare_answers.dart'
    as terminal;
import 'package:design_system_examples/weui/theme.dart' as weui_look;
import 'package:design_system_examples/windows_95/theme.dart'
    as windows_95_look;
import 'package:design_system_examples/components/chat-bubble/weui/compare_answers.dart'
    as weui;
import 'package:design_system_examples/components/chat-bubble/windows_95/compare_answers.dart'
    as windows_95;

typedef _Wrap = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

final _examples = <String, (_Wrap, Widget Function())>{
  'ant': (ant_look.wrapLook, () => const ant.CompareAnswers()),
  'appliance': (
    appliance_look.wrapLook,
    () => const appliance.CompareAnswers(),
  ),
  'brutal': (brutal_look.wrapLook, () => const brutal.CompareAnswers()),
  'carbon': (carbon_look.wrapLook, () => const carbon.CompareAnswers()),
  'civic': (civic_look.wrapLook, () => const civic.CompareAnswers()),
  'clay': (clay_look.wrapLook, () => const clay.CompareAnswers()),
  'comic': (comic_look.wrapLook, () => const comic.CompareAnswers()),
  'cyberdeck': (
    cyberdeck_look.wrapLook,
    () => const cyberdeck.CompareAnswers(),
  ),
  'fluent2': (fluent2_look.wrapLook, () => const fluent2.CompareAnswers()),
  'frosted': (frosted_look.wrapLook, () => const frosted.CompareAnswers()),
  'gloss': (gloss_look.wrapLook, () => const gloss.CompareAnswers()),
  'hologram': (hologram_look.wrapLook, () => const hologram.CompareAnswers()),
  'hyper': (hyper_look.wrapLook, () => const hyper.CompareAnswers()),
  'keycap': (keycap_look.wrapLook, () => const keycap.CompareAnswers()),
  'lacquer': (lacquer_look.wrapLook, () => const lacquer.CompareAnswers()),
  'ledger': (ledger_look.wrapLook, () => const ledger.CompareAnswers()),
  'liquid_glass': (
    liquid_glass_look.wrapLook,
    () => const liquid_glass.CompareAnswers(),
  ),
  'material_expressive': (
    material_expressive_look.wrapLook,
    () => const material_expressive.CompareAnswers(),
  ),
  'minimal': (minimal_look.wrapLook, () => const minimal.CompareAnswers()),
  'neumorphism': (
    neumorphism_look.wrapLook,
    () => const neumorphism.CompareAnswers(),
  ),
  'northern_lights': (
    northern_lights_look.wrapLook,
    () => const northern_lights.CompareAnswers(),
  ),
  'nothing': (nothing_look.wrapLook, () => const nothing.CompareAnswers()),
  'one_ui': (one_ui_look.wrapLook, () => const one_ui.CompareAnswers()),
  'pixel_art': (
    pixel_art_look.wrapLook,
    () => const pixel_art.CompareAnswers(),
  ),
  'polariscope': (
    polariscope_look.wrapLook,
    () => const polariscope.CompareAnswers(),
  ),
  'retro_desktop': (
    retro_desktop_look.wrapLook,
    () => const retro_desktop.CompareAnswers(),
  ),
  'sketch': (sketch_look.wrapLook, () => const sketch.CompareAnswers()),
  'spectrum': (spectrum_look.wrapLook, () => const spectrum.CompareAnswers()),
  'mac_os_9': (mac_os_9_look.wrapLook, () => const mac_os_9.CompareAnswers()),
  'streamline': (
    streamline_look.wrapLook,
    () => const streamline.CompareAnswers(),
  ),
  'studio': (studio_look.wrapLook, () => const studio.CompareAnswers()),
  'terminal': (terminal_look.wrapLook, () => const terminal.CompareAnswers()),
  'weui': (weui_look.wrapLook, () => const weui.CompareAnswers()),
  'windows_95': (
    windows_95_look.wrapLook,
    () => const windows_95.CompareAnswers(),
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, example)) in _examples.entries) {
    testWidgets('$look keeps the answers it had', (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          Center(child: example()),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      // What a screen reader hears of the row, and the answer it stands for.
      Future<void> shows(int answer, int of, String words) async {
        await settle();
        expect(tester.takeException(), isNull);
        final heard = tester.getSemantics(
          find.bySemanticsLabel('Answer $answer of $of'),
        );
        expect(heard.flagsCollection.isLiveRegion, isTrue);
        expect(
          find.textContaining(words, findRichText: true),
          findsWidgets,
          reason: 'answer $answer',
        );
      }

      // As a screen reader presses it: Clay's and others' names are tooltips.
      Future<void> press(String name) async => tester.semantics.tap(
        find.semantics.byPredicate((node) {
          final data = node.getSemanticsData();
          return (data.label == name || data.tooltip == name) &&
              data.hasAction(SemanticsAction.tap);
        }).first,
      );

      await shows(2, 2, '10:15');
      await press('Try again');
      await shows(3, 3, '8:55');
      await press('Previous answer');
      await shows(2, 3, '10:15');
      await press('Previous answer');
      await shows(1, 3, '9:40');
      await press('Next answer');
      await shows(2, 3, '10:15');
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
