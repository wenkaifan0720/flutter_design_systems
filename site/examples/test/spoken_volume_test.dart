// A slider says its value as the page writes it: a volume in per cent.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/slider/ant/set_volume.dart'
    as ant_set_volume;
import 'package:design_system_examples/components/slider/appliance/set_volume.dart'
    as appliance_set_volume;
import 'package:design_system_examples/components/slider/brutal/set_volume.dart'
    as brutal_set_volume;
import 'package:design_system_examples/components/slider/carbon/set_volume.dart'
    as carbon_set_volume;
import 'package:design_system_examples/components/slider/civic/set_volume.dart'
    as civic_set_volume;
import 'package:design_system_examples/components/slider/clay/set_volume.dart'
    as clay_set_volume;
import 'package:design_system_examples/components/slider/comic/set_volume.dart'
    as comic_set_volume;
import 'package:design_system_examples/components/slider/cyberdeck/set_volume.dart'
    as cyberdeck_set_volume;
import 'package:design_system_examples/components/slider/fluent2/set_volume.dart'
    as fluent2_set_volume;
import 'package:design_system_examples/components/slider/frosted/set_volume.dart'
    as frosted_set_volume;
import 'package:design_system_examples/components/slider/gloss/set_volume.dart'
    as gloss_set_volume;
import 'package:design_system_examples/components/slider/hologram/set_volume.dart'
    as hologram_set_volume;
import 'package:design_system_examples/components/slider/hyper/set_volume.dart'
    as hyper_set_volume;
import 'package:design_system_examples/components/slider/keycap/set_volume.dart'
    as keycap_set_volume;
import 'package:design_system_examples/components/slider/lacquer/set_volume.dart'
    as lacquer_set_volume;
import 'package:design_system_examples/components/slider/ledger/set_volume.dart'
    as ledger_set_volume;
import 'package:design_system_examples/components/slider/liquid_glass/set_volume.dart'
    as liquid_glass_set_volume;
import 'package:design_system_examples/components/slider/material_expressive/set_volume.dart'
    as material_expressive_set_volume;
import 'package:design_system_examples/components/slider/minimal/set_volume.dart'
    as minimal_set_volume;
import 'package:design_system_examples/components/slider/neumorphism/set_volume.dart'
    as neumorphism_set_volume;
import 'package:design_system_examples/components/slider/northern_lights/set_volume.dart'
    as northern_lights_set_volume;
import 'package:design_system_examples/components/slider/nothing/set_volume.dart'
    as nothing_set_volume;
import 'package:design_system_examples/components/slider/one_ui/set_volume.dart'
    as one_ui_set_volume;
import 'package:design_system_examples/components/slider/pixel_art/set_volume.dart'
    as pixel_art_set_volume;
import 'package:design_system_examples/components/slider/polariscope/set_volume.dart'
    as polariscope_set_volume;
import 'package:design_system_examples/components/slider/retro_desktop/set_volume.dart'
    as retro_desktop_set_volume;
import 'package:design_system_examples/components/slider/sketch/set_volume.dart'
    as sketch_set_volume;
import 'package:design_system_examples/components/slider/spectrum/set_volume.dart'
    as spectrum_set_volume;
import 'package:design_system_examples/components/slider/mac_os_9/set_volume.dart'
    as mac_os_9_set_volume;
import 'package:design_system_examples/components/slider/streamline/set_volume.dart'
    as streamline_set_volume;
import 'package:design_system_examples/components/slider/studio/set_volume.dart'
    as studio_set_volume;
import 'package:design_system_examples/components/slider/terminal/set_volume.dart'
    as terminal_set_volume;
import 'package:design_system_examples/components/slider/weui/set_volume.dart'
    as weui_set_volume;
import 'package:design_system_examples/components/slider/windows_95/set_volume.dart'
    as windows_95_set_volume;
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
  'ant': (ant.wrapLook, const ant_set_volume.SetVolume()),
  'appliance': (appliance.wrapLook, const appliance_set_volume.SetVolume()),
  'brutal': (brutal.wrapLook, const brutal_set_volume.SetVolume()),
  'carbon': (carbon.wrapLook, const carbon_set_volume.SetVolume()),
  'civic': (civic.wrapLook, const civic_set_volume.SetVolume()),
  'clay': (clay.wrapLook, const clay_set_volume.SetVolume()),
  'comic': (comic.wrapLook, const comic_set_volume.SetVolume()),
  'cyberdeck': (cyberdeck.wrapLook, const cyberdeck_set_volume.SetVolume()),
  'fluent2': (fluent2.wrapLook, const fluent2_set_volume.SetVolume()),
  'frosted': (frosted.wrapLook, const frosted_set_volume.SetVolume()),
  'gloss': (gloss.wrapLook, const gloss_set_volume.SetVolume()),
  'hologram': (hologram.wrapLook, const hologram_set_volume.SetVolume()),
  'hyper': (hyper.wrapLook, const hyper_set_volume.SetVolume()),
  'keycap': (keycap.wrapLook, const keycap_set_volume.SetVolume()),
  'lacquer': (lacquer.wrapLook, const lacquer_set_volume.SetVolume()),
  'ledger': (ledger.wrapLook, const ledger_set_volume.SetVolume()),
  'liquid_glass': (
    liquid_glass.wrapLook,
    const liquid_glass_set_volume.SetVolume(),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    const material_expressive_set_volume.SetVolume(),
  ),
  'minimal': (minimal.wrapLook, const minimal_set_volume.SetVolume()),
  'neumorphism': (
    neumorphism.wrapLook,
    const neumorphism_set_volume.SetVolume(),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    const northern_lights_set_volume.SetVolume(),
  ),
  'nothing': (nothing.wrapLook, const nothing_set_volume.SetVolume()),
  'one_ui': (one_ui.wrapLook, const one_ui_set_volume.SetVolume()),
  'pixel_art': (pixel_art.wrapLook, const pixel_art_set_volume.SetVolume()),
  'polariscope': (
    polariscope.wrapLook,
    const polariscope_set_volume.SetVolume(),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    const retro_desktop_set_volume.SetVolume(),
  ),
  'sketch': (sketch.wrapLook, const sketch_set_volume.SetVolume()),
  'spectrum': (spectrum.wrapLook, const spectrum_set_volume.SetVolume()),
  'mac_os_9': (mac_os_9.wrapLook, const mac_os_9_set_volume.SetVolume()),
  'streamline': (streamline.wrapLook, const streamline_set_volume.SetVolume()),
  'studio': (studio.wrapLook, const studio_set_volume.SetVolume()),
  'terminal': (terminal.wrapLook, const terminal_set_volume.SetVolume()),
  'weui': (weui.wrapLook, const weui_set_volume.SetVolume()),
  'windows_95': (windows_95.wrapLook, const windows_95_set_volume.SetVolume()),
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
      final slider = find.semantics.byPredicate(
        (node) => node.getSemanticsData().flagsCollection.isSlider,
        describeMatch: (_) => 'the slider',
      );
      expect([
        for (final node in slider.evaluate()) node.getSemanticsData().value,
      ], contains(contains('%')));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
      semantics.dispose();
    });
  }
}
