// Escape clears the search field of every look, and closes the dialog round it only when there is nothing to clear.
// Terminal has no search field. Liquid Glass tests its own.
import 'package:ant_design_ui/ant_design_ui.dart' show AntSearch;
import 'package:appliance_ui/appliance_ui.dart' show ApplianceSearchField;
import 'package:brutal_ui/brutal_ui.dart' show BrutalSearchField;
import 'package:carbon_ui/carbon_ui.dart' show CarbonSearchField;
import 'package:civic_ui/civic_ui.dart' show CivicSearchField;
import 'package:clay_ui/clay_ui.dart' show ClaySearchField;
import 'package:comic_ui/comic_ui.dart' show ComicSearchField;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' show CyberdeckSearchField;
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2SearchBox;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart' show FrostedSearchField;
import 'package:gloss_ui/gloss_ui.dart' show GlossSearchField;
import 'package:hologram_ui/hologram_ui.dart' show HologramSearchField;
import 'package:hyper_design_ui/hyper_design_ui.dart' show HyperSearchField;
import 'package:keycap_ui/keycap_ui.dart' show KeycapSearchField;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerSearchField;
import 'package:ledger_ui/ledger_ui.dart' show LedgerSearchField;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    show ExpressiveSearchField;
import 'package:minimal_ui/minimal_ui.dart' show MinimalSearchField;
import 'package:neumorphism_ui/neumorphism_ui.dart' show NeumorphicSearchField;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    show AuroraSearchField;
import 'package:nothing_ui/nothing_ui.dart' show NothingSearchField;
import 'package:one_design_ui/one_design_ui.dart' show OneSearchField;
import 'package:pixel_art_ui/pixel_art_ui.dart' show PixelSearchField;
import 'package:polariscope_ui/polariscope_ui.dart' show PolariscopeSearchField;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show RetroDesktopSearchField;
import 'package:sketch_ui/sketch_ui.dart' show SketchSearchField;
import 'package:spectrum_ui/spectrum_ui.dart' show SpectrumSearchField;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' show MacOs9SearchField;
import 'package:streamline_ui/streamline_ui.dart' show StreamlineSearchField;
import 'package:studio_ui/studio_ui.dart' show StudioSearchField;
import 'package:ui_core_test/escape.dart';
import 'package:we_design_ui/we_design_ui.dart' show WeSearchField;
import 'package:windows_95_ui/windows_95_ui.dart' show Win95SearchField;

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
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
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;

final _looks = {
  'ant': (
    ant.wrapLook,
    (ValueChanged<String> heard) => AntSearch(onChanged: heard),
  ),
  'appliance': (
    appliance.wrapLook,
    (ValueChanged<String> heard) => ApplianceSearchField(onChanged: heard),
  ),
  'brutal': (
    brutal.wrapLook,
    (ValueChanged<String> heard) => BrutalSearchField(onChanged: heard),
  ),
  'carbon': (
    carbon.wrapLook,
    (ValueChanged<String> heard) => CarbonSearchField(onChanged: heard),
  ),
  'civic': (
    civic.wrapLook,
    (ValueChanged<String> heard) => CivicSearchField(onChanged: heard),
  ),
  'clay': (
    clay.wrapLook,
    (ValueChanged<String> heard) =>
        ClaySearchField(hintText: 'Search', onChanged: heard),
  ),
  'comic': (
    comic.wrapLook,
    (ValueChanged<String> heard) =>
        ComicSearchField(hintText: 'Search', onChanged: heard),
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    (ValueChanged<String> heard) =>
        CyberdeckSearchField(hintText: 'Search', onChanged: heard),
  ),
  'fluent2': (
    fluent2.wrapLook,
    (ValueChanged<String> heard) => Fluent2SearchBox(onChanged: heard),
  ),
  'frosted': (
    frosted.wrapLook,
    (ValueChanged<String> heard) => FrostedSearchField(onChanged: heard),
  ),
  'gloss': (
    gloss.wrapLook,
    (ValueChanged<String> heard) => GlossSearchField(onChanged: heard),
  ),
  'hologram': (
    hologram.wrapLook,
    (ValueChanged<String> heard) => HologramSearchField(onChanged: heard),
  ),
  'hyper': (
    hyper.wrapLook,
    (ValueChanged<String> heard) => HyperSearchField(onChanged: heard),
  ),
  'keycap': (
    keycap.wrapLook,
    (ValueChanged<String> heard) => KeycapSearchField(onChanged: heard),
  ),
  'lacquer': (
    lacquer.wrapLook,
    (ValueChanged<String> heard) => LacquerSearchField(onChanged: heard),
  ),
  'ledger': (
    ledger.wrapLook,
    (ValueChanged<String> heard) => LedgerSearchField(onChanged: heard),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    (ValueChanged<String> heard) => ExpressiveSearchField(onChanged: heard),
  ),
  'minimal': (
    minimal.wrapLook,
    (ValueChanged<String> heard) => MinimalSearchField(onChanged: heard),
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    (ValueChanged<String> heard) =>
        NeumorphicSearchField(hintText: 'Search', onChanged: heard),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    (ValueChanged<String> heard) => AuroraSearchField(onChanged: heard),
  ),
  'nothing': (
    nothing.wrapLook,
    (ValueChanged<String> heard) => NothingSearchField(onChanged: heard),
  ),
  'one_ui': (
    one_ui.wrapLook,
    (ValueChanged<String> heard) => OneSearchField(onChanged: heard),
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    (ValueChanged<String> heard) => PixelSearchField(onChanged: heard),
  ),
  'polariscope': (
    polariscope.wrapLook,
    (ValueChanged<String> heard) => PolariscopeSearchField(onChanged: heard),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    (ValueChanged<String> heard) =>
        RetroDesktopSearchField(hintText: 'Search', onChanged: heard),
  ),
  'sketch': (
    sketch.wrapLook,
    (ValueChanged<String> heard) => SketchSearchField(onChanged: heard),
  ),
  'spectrum': (
    spectrum.wrapLook,
    (ValueChanged<String> heard) => SpectrumSearchField(onChanged: heard),
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    (ValueChanged<String> heard) => MacOs9SearchField(onChanged: heard),
  ),
  'streamline': (
    streamline.wrapLook,
    (ValueChanged<String> heard) => StreamlineSearchField(onChanged: heard),
  ),
  'studio': (
    studio.wrapLook,
    (ValueChanged<String> heard) => StudioSearchField(onChanged: heard),
  ),
  'weui': (
    weui.wrapLook,
    (ValueChanged<String> heard) => WeSearchField(onChanged: heard),
  ),
  'windows_95': (
    windows_95.wrapLook,
    (ValueChanged<String> heard) => Win95SearchField(onChanged: heard),
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, field)) in _looks.entries) {
    group(look, () {
      testEscapeClearsSearch(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        field: field,
      );
    });
  }
}
