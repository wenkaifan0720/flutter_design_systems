// The words an empty field shows are read with its name, once.
import 'package:ledger_ui/ledger_ui.dart' show LedgerTextField;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/search-field/ant/find_title.dart'
    as ant_find_title;
import 'package:design_system_examples/components/search-field/appliance/find_title.dart'
    as appliance_find_title;
import 'package:design_system_examples/components/search-field/brutal/find_title.dart'
    as brutal_find_title;
import 'package:design_system_examples/components/search-field/carbon/find_title.dart'
    as carbon_find_title;
import 'package:design_system_examples/components/search-field/civic/find_title.dart'
    as civic_find_title;
import 'package:design_system_examples/components/search-field/clay/find_title.dart'
    as clay_find_title;
import 'package:design_system_examples/components/search-field/comic/find_title.dart'
    as comic_find_title;
import 'package:design_system_examples/components/search-field/cyberdeck/find_title.dart'
    as cyberdeck_find_title;
import 'package:design_system_examples/components/search-field/fluent2/find_title.dart'
    as fluent2_find_title;
import 'package:design_system_examples/components/search-field/frosted/find_title.dart'
    as frosted_find_title;
import 'package:design_system_examples/components/search-field/gloss/find_title.dart'
    as gloss_find_title;
import 'package:design_system_examples/components/search-field/hologram/find_title.dart'
    as hologram_find_title;
import 'package:design_system_examples/components/search-field/hyper/find_title.dart'
    as hyper_find_title;
import 'package:design_system_examples/components/search-field/keycap/find_title.dart'
    as keycap_find_title;
import 'package:design_system_examples/components/search-field/lacquer/find_title.dart'
    as lacquer_find_title;
import 'package:design_system_examples/components/search-field/liquid_glass/find_title.dart'
    as liquid_glass_find_title;
import 'package:design_system_examples/components/search-field/material_expressive/find_title.dart'
    as material_expressive_find_title;
import 'package:design_system_examples/components/search-field/minimal/find_title.dart'
    as minimal_find_title;
import 'package:design_system_examples/components/search-field/neumorphism/find_title.dart'
    as neumorphism_find_title;
import 'package:design_system_examples/components/search-field/northern_lights/find_title.dart'
    as northern_lights_find_title;
import 'package:design_system_examples/components/search-field/nothing/find_title.dart'
    as nothing_find_title;
import 'package:design_system_examples/components/search-field/one_ui/find_title.dart'
    as one_ui_find_title;
import 'package:design_system_examples/components/search-field/pixel_art/find_title.dart'
    as pixel_art_find_title;
import 'package:design_system_examples/components/search-field/polariscope/find_title.dart'
    as polariscope_find_title;
import 'package:design_system_examples/components/search-field/retro_desktop/find_title.dart'
    as retro_desktop_find_title;
import 'package:design_system_examples/components/search-field/sketch/find_title.dart'
    as sketch_find_title;
import 'package:design_system_examples/components/search-field/spectrum/find_title.dart'
    as spectrum_find_title;
import 'package:design_system_examples/components/search-field/mac_os_9/find_title.dart'
    as mac_os_9_find_title;
import 'package:design_system_examples/components/search-field/streamline/find_title.dart'
    as streamline_find_title;
import 'package:design_system_examples/components/search-field/studio/find_title.dart'
    as studio_find_title;
import 'package:design_system_examples/components/search-field/terminal/find_title.dart'
    as terminal_find_title;
import 'package:design_system_examples/components/search-field/weui/find_title.dart'
    as weui_find_title;
import 'package:design_system_examples/components/search-field/windows_95/find_title.dart'
    as windows_95_find_title;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
import 'package:design_system_examples/liquid_glass/theme.dart' as liquid_glass;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive;
import 'package:design_system_examples/minimal/theme.dart' as minimal;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights;
import 'package:design_system_examples/nothing/theme.dart' as nothing;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop;
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, Widget)> _looks = {
  'ant': (ant.wrapLook, const ant_find_title.FindTitle()),
  'appliance': (appliance.wrapLook, const appliance_find_title.FindTitle()),
  'brutal': (brutal.wrapLook, const brutal_find_title.FindTitle()),
  'carbon': (carbon.wrapLook, const carbon_find_title.FindTitle()),
  'civic': (civic.wrapLook, const civic_find_title.FindTitle()),
  'clay': (clay.wrapLook, const clay_find_title.FindTitle()),
  'comic': (comic.wrapLook, const comic_find_title.FindTitle()),
  'cyberdeck': (cyberdeck.wrapLook, const cyberdeck_find_title.FindTitle()),
  'fluent2': (fluent2.wrapLook, const fluent2_find_title.FindTitle()),
  'frosted': (frosted.wrapLook, const frosted_find_title.FindTitle()),
  'gloss': (gloss.wrapLook, const gloss_find_title.FindTitle()),
  'hologram': (hologram.wrapLook, const hologram_find_title.FindTitle()),
  'hyper': (hyper.wrapLook, const hyper_find_title.FindTitle()),
  'keycap': (keycap.wrapLook, const keycap_find_title.FindTitle()),
  'lacquer': (lacquer.wrapLook, const lacquer_find_title.FindTitle()),
  // Its example is a button until it is pressed.
  'ledger': (ledger.wrapLook, const LedgerTextField(hintText: 'Search titles')),
  'liquid_glass': (
    liquid_glass.wrapLook,
    const liquid_glass_find_title.FindTitle(),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    const material_expressive_find_title.FindTitle(),
  ),
  'minimal': (minimal.wrapLook, const minimal_find_title.FindTitle()),
  'neumorphism': (
    neumorphism.wrapLook,
    const neumorphism_find_title.FindTitle(),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    const northern_lights_find_title.FindTitle(),
  ),
  'nothing': (nothing.wrapLook, const nothing_find_title.FindTitle()),
  'one_ui': (one_ui.wrapLook, const one_ui_find_title.FindTitle()),
  'pixel_art': (pixel_art.wrapLook, const pixel_art_find_title.FindTitle()),
  'polariscope': (
    polariscope.wrapLook,
    const polariscope_find_title.FindTitle(),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    const retro_desktop_find_title.FindTitle(),
  ),
  'sketch': (sketch.wrapLook, const sketch_find_title.FindTitle()),
  'spectrum': (spectrum.wrapLook, const spectrum_find_title.FindTitle()),
  'mac_os_9': (mac_os_9.wrapLook, const mac_os_9_find_title.FindTitle()),
  'streamline': (streamline.wrapLook, const streamline_find_title.FindTitle()),
  'studio': (studio.wrapLook, const studio_find_title.FindTitle()),
  'terminal': (terminal.wrapLook, const terminal_find_title.FindTitle()),
  'weui': (weui.wrapLook, const weui_find_title.FindTitle()),
  'windows_95': (windows_95.wrapLook, const windows_95_find_title.FindTitle()),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, example)) in _looks.entries) {
    testWidgets(look, (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          example,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      var said = 0;
      void read(SemanticsNode node) {
        if (!node.isMergedIntoParent) {
          final data = node.getSemanticsData();
          said += 'Search titles'
              .allMatches('${data.label}\n${data.hint}\n${data.value}')
              .length;
        }
        node.visitChildren((child) {
          read(child);
          return true;
        });
      }

      read(tester.semantics.find(find.byType(EditableText)));
      expect(said, 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
      semantics.dispose();
    });
  }
}
