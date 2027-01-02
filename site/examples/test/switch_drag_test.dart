// A finger and a mouse push the thumb of every look's switch. Material's and Cupertino's are Flutter's own, and
// Liquid Glass tests its own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/switch_drag.dart';

import 'package:ant_design_ui/ant_design_ui.dart' show AntSwitch;
import 'package:appliance_ui/appliance_ui.dart' show ApplianceSwitch;
import 'package:brutal_ui/brutal_ui.dart' show BrutalSwitch;
import 'package:carbon_ui/carbon_ui.dart'
    show CarbonSwitch, CarbonSwitchListTile;
import 'package:civic_ui/civic_ui.dart' show CivicSwitch;
import 'package:clay_ui/clay_ui.dart' show ClaySwitch;
import 'package:comic_ui/comic_ui.dart' show ComicSwitch, ComicSwitchRow;
import 'package:cyberdeck_ui/cyberdeck_ui.dart'
    show CyberdeckSwitch, CyberdeckSwitchListTile;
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2Switch;
import 'package:frosted_ui/frosted_ui.dart'
    show FrostedSwitch, FrostedSwitchRow;
import 'package:gloss_ui/gloss_ui.dart' show GlossSwitch;
import 'package:hologram_ui/hologram_ui.dart' show HologramSwitch;
import 'package:hyper_design_ui/hyper_design_ui.dart' show HyperSwitch;
import 'package:keycap_ui/keycap_ui.dart'
    show KeycapSwitch, KeycapSwitchListTile;
import 'package:lacquer_ui/lacquer_ui.dart'
    show LacquerSwitch, LacquerSwitchListTile;
import 'package:ledger_ui/ledger_ui.dart' show LedgerSwitch, LedgerToggleRow;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    show ExpressiveSwitch, ExpressiveSwitchRow;
import 'package:minimal_ui/minimal_ui.dart' show MinimalSwitch;
import 'package:neumorphism_ui/neumorphism_ui.dart'
    show NeumorphicSwitch, NeumorphicSwitchRow;
import 'package:northern_lights_ui/northern_lights_ui.dart' show AuroraSwitch;
import 'package:nothing_ui/nothing_ui.dart' show NothingListTile, NothingSwitch;
import 'package:one_design_ui/one_design_ui.dart' show OneSwitch;
import 'package:pixel_art_ui/pixel_art_ui.dart' show PixelSwitch;
import 'package:polariscope_ui/polariscope_ui.dart' show PolariscopeSwitch;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show RetroDesktopSwitch, RetroDesktopSwitchRow;
import 'package:sketch_ui/sketch_ui.dart'
    show SketchSwitch, SketchSwitchListTile;
import 'package:spectrum_ui/spectrum_ui.dart' show SpectrumSwitch;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' show MacOs9Switch;
import 'package:streamline_ui/streamline_ui.dart' show StreamlineSwitch;
import 'package:studio_ui/studio_ui.dart' show StudioListTile, StudioSwitch;
import 'package:terminal_ui/terminal_ui.dart' show TermSwitch;
import 'package:we_design_ui/we_design_ui.dart' show WeListTile, WeSwitch;
import 'package:windows_95_ui/windows_95_ui.dart' show Win95Switch;

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);
typedef _Switch = Widget Function(bool value, ValueChanged<bool>? onChanged);

final Map<String, (_Wrap, _Switch)> _looks = {
  'ant': (
    ant.wrapLook,
    (value, onChanged) => AntSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'appliance': (
    appliance.wrapLook,
    (value, onChanged) => ApplianceSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'brutal': (
    brutal.wrapLook,
    (value, onChanged) => BrutalSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'carbon': (
    carbon.wrapLook,
    (value, onChanged) => CarbonSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'civic': (
    civic.wrapLook,
    (value, onChanged) => CivicSwitch(value: value, onChanged: onChanged),
  ),
  'clay': (
    clay.wrapLook,
    (value, onChanged) => ClaySwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'comic': (
    comic.wrapLook,
    (value, onChanged) => ComicSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    (value, onChanged) => CyberdeckSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'fluent2': (
    fluent2.wrapLook,
    (value, onChanged) => Fluent2Switch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'frosted': (
    frosted.wrapLook,
    (value, onChanged) => FrostedSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'gloss': (
    gloss.wrapLook,
    (value, onChanged) => GlossSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'hologram': (
    hologram.wrapLook,
    (value, onChanged) => HologramSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'hyper': (
    hyper.wrapLook,
    (value, onChanged) => HyperSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'keycap': (
    keycap.wrapLook,
    (value, onChanged) => KeycapSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'lacquer': (
    lacquer.wrapLook,
    (value, onChanged) => LacquerSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'ledger': (
    ledger.wrapLook,
    (value, onChanged) => LedgerSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    (value, onChanged) => ExpressiveSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'minimal': (
    minimal.wrapLook,
    (value, onChanged) => MinimalSwitch(value: value, onChanged: onChanged),
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    (value, onChanged) => NeumorphicSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    (value, onChanged) => AuroraSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'nothing': (
    nothing.wrapLook,
    (value, onChanged) => NothingSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'one_ui': (
    one_ui.wrapLook,
    (value, onChanged) => OneSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    (value, onChanged) => PixelSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'polariscope': (
    polariscope.wrapLook,
    (value, onChanged) => PolariscopeSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    (value, onChanged) => RetroDesktopSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'sketch': (
    sketch.wrapLook,
    (value, onChanged) => SketchSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'spectrum': (
    spectrum.wrapLook,
    (value, onChanged) => SpectrumSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    (value, onChanged) => MacOs9Switch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'streamline': (
    streamline.wrapLook,
    (value, onChanged) => StreamlineSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'studio': (
    studio.wrapLook,
    (value, onChanged) => StudioSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'terminal': (
    terminal.wrapLook,
    (value, onChanged) => TermSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'weui': (
    weui.wrapLook,
    (value, onChanged) => WeSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'windows_95': (
    windows_95.wrapLook,
    (value, onChanged) => Win95Switch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
};

// The rows that are a switch themselves.
final Map<String, _Switch> _rows = {
  'carbon': (value, onChanged) => CarbonSwitchListTile(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'comic': (value, onChanged) => ComicSwitchRow(
    label: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'cyberdeck': (value, onChanged) => CyberdeckSwitchListTile(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'frosted': (value, onChanged) => FrostedSwitchRow(
    label: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'keycap': (value, onChanged) => KeycapSwitchListTile(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'lacquer': (value, onChanged) => LacquerSwitchListTile(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'ledger': (value, onChanged) => LedgerToggleRow(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'material_expressive': (value, onChanged) => ExpressiveSwitchRow(
    label: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'neumorphism': (value, onChanged) => NeumorphicSwitchRow(
    label: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'nothing': (value, onChanged) => NothingListTile.toggle(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'retro_desktop': (value, onChanged) => RetroDesktopSwitchRow(
    label: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'sketch': (value, onChanged) => SketchSwitchListTile(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'studio': (value, onChanged) => StudioListTile.toggle(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'weui': (value, onChanged) => WeListTile.toggle(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, control)) in _looks.entries) {
    group(look, () {
      Widget app(Widget home) => wrap(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => child!,
        home,
      );
      testSwitchDrag(app: app, control: control);
      if (_rows[look] case final row?) testSwitchRowDrag(app: app, row: row);
    });
  }
}
