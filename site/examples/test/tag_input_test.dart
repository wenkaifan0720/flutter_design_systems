// The field for tags, in every look: a finger and a mouse hit the button that
// removes a tag, a screen reader says which tag it removes, and the text gets no
// higher for it under several lines of tags. Retro Desktop has no field for tags. In
// Liquid Glass a tag has no button, as on iOS: a press selects it, and another one
// removes it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/tag_input.dart';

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
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;
import 'package:ant_design_ui/ant_design_ui.dart' as kit_ant;
import 'package:appliance_ui/appliance_ui.dart' as kit_appliance;
import 'package:brutal_ui/brutal_ui.dart' as kit_brutal;
import 'package:carbon_ui/carbon_ui.dart' as kit_carbon;
import 'package:civic_ui/civic_ui.dart' as kit_civic;
import 'package:clay_ui/clay_ui.dart' as kit_clay;
import 'package:comic_ui/comic_ui.dart' as kit_comic;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' as kit_cyberdeck;
import 'package:fluent2_design_ui/fluent2_design_ui.dart' as kit_fluent2;
import 'package:frosted_ui/frosted_ui.dart' as kit_frosted;
import 'package:gloss_ui/gloss_ui.dart' as kit_gloss;
import 'package:hologram_ui/hologram_ui.dart' as kit_hologram;
import 'package:hyper_design_ui/hyper_design_ui.dart' as kit_hyper;
import 'package:keycap_ui/keycap_ui.dart' as kit_keycap;
import 'package:lacquer_ui/lacquer_ui.dart' as kit_lacquer;
import 'package:ledger_ui/ledger_ui.dart' as kit_ledger;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    as kit_material_expressive;
import 'package:minimal_ui/minimal_ui.dart' as kit_minimal;
import 'package:neumorphism_ui/neumorphism_ui.dart' as kit_neumorphism;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    as kit_northern_lights;
import 'package:nothing_ui/nothing_ui.dart' as kit_nothing;
import 'package:one_design_ui/one_design_ui.dart' as kit_one_ui;
import 'package:pixel_art_ui/pixel_art_ui.dart' as kit_pixel_art;
import 'package:polariscope_ui/polariscope_ui.dart' as kit_polariscope;
import 'package:sketch_ui/sketch_ui.dart' as kit_sketch;
import 'package:spectrum_ui/spectrum_ui.dart' as kit_spectrum;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' as kit_mac_os_9;
import 'package:streamline_ui/streamline_ui.dart' as kit_streamline;
import 'package:studio_ui/studio_ui.dart' as kit_studio;
import 'package:terminal_ui/terminal_ui.dart' as kit_terminal;
import 'package:we_design_ui/we_design_ui.dart' as kit_weui;
import 'package:windows_95_ui/windows_95_ui.dart' as kit_windows_95;

typedef _Wrap = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);
typedef _Field = Widget Function(
  List<String> tags,
  ValueChanged<List<String>> onChanged,
);

const _options = ['Work', 'Home', 'Travel'];

final Map<String, (_Wrap, _Field)> _looks = {
  'ant': (
    ant.wrapLook,
    (tags, onChanged) => kit_ant.AntMultiSelect<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'appliance': (
    appliance.wrapLook,
    (tags, onChanged) => kit_appliance.ApplianceTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'brutal': (
    brutal.wrapLook,
    (tags, onChanged) => kit_brutal.BrutalTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      displayStringForOption: (name) => name,
      onChanged: onChanged,
    ),
  ),
  'carbon': (
    carbon.wrapLook,
    (tags, onChanged) => kit_carbon.CarbonTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      displayStringForOption: (name) => name,
      onChanged: onChanged,
    ),
  ),
  'civic': (
    civic.wrapLook,
    (tags, onChanged) => kit_civic.CivicMultiSelect<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'clay': (
    clay.wrapLook,
    (tags, onChanged) => kit_clay.ClayTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'comic': (
    comic.wrapLook,
    (tags, onChanged) => kit_comic.ComicMultiSelect<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    (tags, onChanged) => kit_cyberdeck.CyberdeckTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'fluent2': (
    fluent2.wrapLook,
    (tags, onChanged) => kit_fluent2.Fluent2MultiSelect<String>(
      semanticLabel: 'Labels',
      options: const [
        kit_fluent2.Fluent2Option('Work', 'Work'),
        kit_fluent2.Fluent2Option('Home', 'Home'),
        kit_fluent2.Fluent2Option('Travel', 'Travel'),
      ],
      selected: tags,
      onChanged: onChanged,
    ),
  ),
  'frosted': (
    frosted.wrapLook,
    (tags, onChanged) => kit_frosted.FrostedMultiSelect<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'gloss': (
    gloss.wrapLook,
    (tags, onChanged) => kit_gloss.GlossTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'hologram': (
    hologram.wrapLook,
    (tags, onChanged) => kit_hologram.HologramTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'hyper': (
    hyper.wrapLook,
    (tags, onChanged) => kit_hyper.HyperTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'keycap': (
    keycap.wrapLook,
    (tags, onChanged) => kit_keycap.KeycapTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'lacquer': (
    lacquer.wrapLook,
    (tags, onChanged) => kit_lacquer.LacquerTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      displayStringForOption: (name) => name,
      onChanged: onChanged,
    ),
  ),
  'ledger': (
    ledger.wrapLook,
    (tags, onChanged) => kit_ledger.LedgerMultiSelect<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    (tags, onChanged) => kit_material_expressive.ExpressiveMultiSelect<String>(
      labelText: 'Labels',
      options: const [
        kit_material_expressive.ExpressiveSelectOption('Work', 'Work'),
        kit_material_expressive.ExpressiveSelectOption('Home', 'Home'),
        kit_material_expressive.ExpressiveSelectOption('Travel', 'Travel'),
      ],
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'minimal': (
    minimal.wrapLook,
    (tags, onChanged) => kit_minimal.MinimalMultiSelect<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    (tags, onChanged) => kit_neumorphism.NeumorphicMultiSelect<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    (tags, onChanged) => kit_northern_lights.AuroraTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'nothing': (
    nothing.wrapLook,
    (tags, onChanged) => kit_nothing.NothingTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'one_ui': (
    one_ui.wrapLook,
    (tags, onChanged) => kit_one_ui.OneTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    (tags, onChanged) => kit_pixel_art.PixelTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'polariscope': (
    polariscope.wrapLook,
    (tags, onChanged) => kit_polariscope.PolariscopeTagInput<String>(
      label: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'sketch': (
    sketch.wrapLook,
    (tags, onChanged) => kit_sketch.SketchTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      displayStringForOption: (name) => name,
      onChanged: onChanged,
    ),
  ),
  'spectrum': (
    spectrum.wrapLook,
    (tags, onChanged) => kit_spectrum.SpectrumTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    (tags, onChanged) => kit_mac_os_9.MacOs9TagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'streamline': (
    streamline.wrapLook,
    (tags, onChanged) => kit_streamline.StreamlineTagInput<String>(
      label: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'studio': (
    studio.wrapLook,
    (tags, onChanged) => kit_studio.StudioTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      labelOf: (name) => name,
      onChanged: onChanged,
    ),
  ),
  'terminal': (
    terminal.wrapLook,
    (tags, onChanged) => kit_terminal.TermTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'weui': (
    weui.wrapLook,
    (tags, onChanged) => kit_weui.WeTagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
  'windows_95': (
    windows_95.wrapLook,
    (tags, onChanged) => kit_windows_95.Win95TagInput<String>(
      labelText: 'Labels',
      options: _options,
      values: tags,
      onChanged: onChanged,
    ),
  ),
};

// On a phone Ant's line of text is 24 high, and so is a tag in it. Carbon says no
// smallest target: here it is its small button's size.
const _least = {'ant': Size(40, 24), 'carbon': Size.square(32)};

void main() {
  for (final MapEntry(key: look, value: (wrap, field)) in _looks.entries) {
    group(look, () {
      testTagInput(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        field: field,
        least: _least[look],
      );
    });
  }
}
