// Every look's toggle-group example takes every press: each option pressed,
// and pressed again. The example shows the one layout chosen, so its group
// lets one option be on, and never none. Keycap's and Cyberdeck's groups
// latch several keys unless told otherwise, and their examples read the one
// layout of a set (`layout.single`): a second key down threw, and the
// preview turned into an error box.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/appliance/theme.dart' as appliance_look;
import 'package:design_system_examples/components/toggle-group/appliance/choose_layout.dart'
    as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal_look;
import 'package:design_system_examples/components/toggle-group/brutal/choose_layout.dart'
    as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon_look;
import 'package:design_system_examples/components/toggle-group/carbon/choose_layout.dart'
    as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic_look;
import 'package:design_system_examples/components/toggle-group/civic/choose_layout.dart'
    as civic;
import 'package:design_system_examples/clay/theme.dart' as clay_look;
import 'package:design_system_examples/components/toggle-group/clay/choose_layout.dart'
    as clay;
import 'package:design_system_examples/comic/theme.dart' as comic_look;
import 'package:design_system_examples/components/toggle-group/comic/choose_layout.dart'
    as comic;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck_look;
import 'package:design_system_examples/components/toggle-group/cyberdeck/choose_layout.dart'
    as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2_look;
import 'package:design_system_examples/components/toggle-group/fluent2/choose_layout.dart'
    as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted_look;
import 'package:design_system_examples/components/toggle-group/frosted/choose_layout.dart'
    as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss_look;
import 'package:design_system_examples/components/toggle-group/gloss/choose_layout.dart'
    as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram_look;
import 'package:design_system_examples/components/toggle-group/hologram/choose_layout.dart'
    as hologram;
import 'package:design_system_examples/keycap/theme.dart' as keycap_look;
import 'package:design_system_examples/components/toggle-group/keycap/choose_layout.dart'
    as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer_look;
import 'package:design_system_examples/components/toggle-group/lacquer/choose_layout.dart'
    as lacquer;
import 'package:design_system_examples/ledger/theme.dart' as ledger_look;
import 'package:design_system_examples/components/toggle-group/ledger/choose_layout.dart'
    as ledger;
import 'package:design_system_examples/material/theme.dart' as material_look;
import 'package:design_system_examples/components/toggle-group/material/choose_layout.dart'
    as material;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive_look;
import 'package:design_system_examples/components/toggle-group/material_expressive/choose_layout.dart'
    as material_expressive;
import 'package:design_system_examples/minimal/theme.dart' as minimal_look;
import 'package:design_system_examples/components/toggle-group/minimal/choose_layout.dart'
    as minimal;
import 'package:design_system_examples/neumorphism/theme.dart'
    as neumorphism_look;
import 'package:design_system_examples/components/toggle-group/neumorphism/choose_layout.dart'
    as neumorphism;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop_look;
import 'package:design_system_examples/components/toggle-group/retro_desktop/choose_layout.dart'
    as retro_desktop;
import 'package:design_system_examples/sketch/theme.dart' as sketch_look;
import 'package:design_system_examples/components/toggle-group/sketch/choose_layout.dart'
    as sketch;
import 'package:design_system_examples/studio/theme.dart' as studio_look;
import 'package:design_system_examples/components/toggle-group/studio/choose_layout.dart'
    as studio;
import 'package:design_system_examples/terminal/theme.dart' as terminal_look;
import 'package:design_system_examples/components/toggle-group/terminal/choose_layout.dart'
    as terminal;

typedef _Wrap = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

final _examples = <String, (_Wrap, Widget Function())>{
  'appliance': (appliance_look.wrapLook, () => const appliance.ChooseLayout()),
  'brutal': (brutal_look.wrapLook, () => const brutal.ChooseLayout()),
  'carbon': (carbon_look.wrapLook, () => const carbon.ChooseLayout()),
  'civic': (civic_look.wrapLook, () => const civic.ChooseLayout()),
  'clay': (clay_look.wrapLook, () => const clay.ChooseLayout()),
  'comic': (comic_look.wrapLook, () => const comic.ChooseLayout()),
  'cyberdeck': (cyberdeck_look.wrapLook, () => const cyberdeck.ChooseLayout()),
  'fluent2': (fluent2_look.wrapLook, () => const fluent2.ChooseLayout()),
  'frosted': (frosted_look.wrapLook, () => const frosted.ChooseLayout()),
  'gloss': (gloss_look.wrapLook, () => const gloss.ChooseLayout()),
  'hologram': (hologram_look.wrapLook, () => const hologram.ChooseLayout()),
  'keycap': (keycap_look.wrapLook, () => const keycap.ChooseLayout()),
  'lacquer': (lacquer_look.wrapLook, () => const lacquer.ChooseLayout()),
  'ledger': (ledger_look.wrapLook, () => const ledger.ChooseLayout()),
  'material': (material_look.wrapLook, () => const material.ChooseLayout()),
  'material_expressive': (
    material_expressive_look.wrapLook,
    () => const material_expressive.ChooseLayout(),
  ),
  'minimal': (minimal_look.wrapLook, () => const minimal.ChooseLayout()),
  'neumorphism': (
    neumorphism_look.wrapLook,
    () => const neumorphism.ChooseLayout(),
  ),
  'retro_desktop': (
    retro_desktop_look.wrapLook,
    () => const retro_desktop.ChooseLayout(),
  ),
  'sketch': (sketch_look.wrapLook, () => const sketch.ChooseLayout()),
  'studio': (studio_look.wrapLook, () => const studio.ChooseLayout()),
  'terminal': (terminal_look.wrapLook, () => const terminal.ChooseLayout()),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, example)) in _examples.entries) {
    testWidgets('$look: the layout example takes every press', (tester) async {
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
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Layout: List'), findsOneWidget);
      final semantics = tester.ensureSemantics();
      for (final option in ['Grid', 'Grid', 'List', 'List', 'Grid']) {
        await tester.tap(find.bySemanticsLabel(RegExp('^$option\$')).first);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: 'after $option');
        expect(find.text('Layout: $option'), findsOneWidget);
      }
      semantics.dispose();
    });
  }
}
