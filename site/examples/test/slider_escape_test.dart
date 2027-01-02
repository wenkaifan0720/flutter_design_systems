// Escape takes back the drag of every look's slider. Liquid Glass tests its own.
import 'package:ant_design_ui/ant_design_ui.dart' show AntSlider;
import 'package:appliance_ui/appliance_ui.dart' show ApplianceSlider;
import 'package:brutal_ui/brutal_ui.dart' show BrutalSlider;
import 'package:carbon_ui/carbon_ui.dart' show CarbonSlider;
import 'package:civic_ui/civic_ui.dart' show CivicSlider;
import 'package:clay_ui/clay_ui.dart' show ClaySlider;
import 'package:comic_ui/comic_ui.dart' show ComicSlider;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' show CyberdeckSlider;
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2Slider;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart' show FrostedSlider;
import 'package:gloss_ui/gloss_ui.dart' show GlossSlider;
import 'package:hologram_ui/hologram_ui.dart' show HologramSlider;
import 'package:hyper_design_ui/hyper_design_ui.dart' show HyperSlider;
import 'package:keycap_ui/keycap_ui.dart' show KeycapSlider;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerSlider;
import 'package:ledger_ui/ledger_ui.dart' show LedgerSlider;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    show ExpressiveSlider;
import 'package:minimal_ui/minimal_ui.dart' show MinimalSlider;
import 'package:neumorphism_ui/neumorphism_ui.dart' show NeumorphicSlider;
import 'package:northern_lights_ui/northern_lights_ui.dart' show AuroraSlider;
import 'package:nothing_ui/nothing_ui.dart' show NothingSlider;
import 'package:one_design_ui/one_design_ui.dart' show OneSlider;
import 'package:pixel_art_ui/pixel_art_ui.dart' show PixelSlider;
import 'package:polariscope_ui/polariscope_ui.dart' show PolariscopeSlider;
import 'package:retro_desktop_ui/retro_desktop_ui.dart' show RetroDesktopSlider;
import 'package:sketch_ui/sketch_ui.dart' show SketchSlider;
import 'package:spectrum_ui/spectrum_ui.dart' show SpectrumSlider;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' show MacOs9Slider;
import 'package:streamline_ui/streamline_ui.dart' show StreamlineSlider;
import 'package:studio_ui/studio_ui.dart' show StudioFader;
import 'package:terminal_ui/terminal_ui.dart' show TermSlider;
import 'package:ui_core_test/slider_keys.dart';
import 'package:we_design_ui/we_design_ui.dart' show WeSlider;
import 'package:windows_95_ui/windows_95_ui.dart' show Win95Slider;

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
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;

typedef _Slider = Widget Function(
  double value,
  ValueChanged<double> onChanged,
  ValueChanged<double> onChangeEnd,
);

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, _Slider)> _looks = {
  'ant': (
    ant.wrapLook,
    (value, onChanged, onChangeEnd) => AntSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      tooltip: (value) => '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'appliance': (
    appliance.wrapLook,
    (value, onChanged, onChangeEnd) => ApplianceSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      semanticFormatterCallback: (v) => '${v.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'brutal': (
    brutal.wrapLook,
    (value, onChanged, onChangeEnd) => BrutalSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'carbon': (
    carbon.wrapLook,
    (value, onChanged, onChangeEnd) => CarbonSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'civic': (
    civic.wrapLook,
    (value, onChanged, onChangeEnd) => CivicSlider(
      labelText: 'Volume',
      value: value,
      max: 100,
      divisions: 20,
      valueLabel: (v) => 'Volume ${v.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'clay': (
    clay.wrapLook,
    (value, onChanged, onChangeEnd) => ClaySlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'comic': (
    comic.wrapLook,
    (value, onChanged, onChangeEnd) => ComicSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    (value, onChanged, onChangeEnd) => CyberdeckSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      valueText: (v) => '${v.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'fluent2': (
    fluent2.wrapLook,
    (value, onChanged, onChangeEnd) => Fluent2Slider(
      value: value,
      max: 100,
      step: 5,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'frosted': (
    frosted.wrapLook,
    (value, onChanged, onChangeEnd) => FrostedSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'gloss': (
    gloss.wrapLook,
    (value, onChanged, onChangeEnd) => GlossSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'hologram': (
    hologram.wrapLook,
    (value, onChanged, onChangeEnd) => HologramSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'hyper': (
    hyper.wrapLook,
    (value, onChanged, onChangeEnd) => HyperSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      label: '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'keycap': (
    keycap.wrapLook,
    (value, onChanged, onChangeEnd) => KeycapSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      valueText: (v) => '${v.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'lacquer': (
    lacquer.wrapLook,
    (value, onChanged, onChangeEnd) => LacquerSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'ledger': (
    ledger.wrapLook,
    (value, onChanged, onChangeEnd) => LedgerSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: const Text('Volume'),
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    (value, onChanged, onChangeEnd) => ExpressiveSlider(
      value: value,
      max: 100,
      steps: 19,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'minimal': (
    minimal.wrapLook,
    (value, onChanged, onChangeEnd) => MinimalSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: const Text('Volume'),
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    (value, onChanged, onChangeEnd) => NeumorphicSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    (value, onChanged, onChangeEnd) => AuroraSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      label: '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'nothing': (
    nothing.wrapLook,
    (value, onChanged, onChangeEnd) => NothingSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      label: '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'one_ui': (
    one_ui.wrapLook,
    (value, onChanged, onChangeEnd) => OneSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      label: '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    (value, onChanged, onChangeEnd) => PixelSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      label: '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'polariscope': (
    polariscope.wrapLook,
    (value, onChanged, onChangeEnd) => PolariscopeSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      semanticFormatterCallback: (value) => '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    (value, onChanged, onChangeEnd) => RetroDesktopSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: const Text('Volume'),
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'sketch': (
    sketch.wrapLook,
    (value, onChanged, onChangeEnd) => SketchSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'spectrum': (
    spectrum.wrapLook,
    (value, onChanged, onChangeEnd) => SpectrumSlider(
      value: value,
      max: 100,
      divisions: 20,
      labelText: 'Volume',
      valueText: '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    (value, onChanged, onChangeEnd) => MacOs9Slider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      semanticFormatterCallback: (value) => '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'streamline': (
    streamline.wrapLook,
    (value, onChanged, onChangeEnd) => StreamlineSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      semanticFormatterCallback: (value) => '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'studio': (
    studio.wrapLook,
    (value, onChanged, onChangeEnd) => StudioFader(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'weui': (
    weui.wrapLook,
    (value, onChanged, onChangeEnd) => WeSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      label: '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'windows_95': (
    windows_95.wrapLook,
    (value, onChanged, onChangeEnd) => Win95Slider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      semanticFormatterCallback: (value) => '${value.round()}%',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  ),
  'terminal': (
    terminal.wrapLook,
    (value, onChanged, onChangeEnd) => TermSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, slider)) in _looks.entries) {
    group(look, () {
      testSliderEscape(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        slider: slider,
        // Terminal's slider doesn't tell the end of a drag.
        tellsEnd: look != 'terminal',
      );
    });
  }
}
