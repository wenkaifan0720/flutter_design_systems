// A button that stays on, such as Bold in a toolbar, is a button that is on or off. A switch is another control.
import 'dart:ui' show Tristate;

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
import 'package:design_system_examples/components/toolbar/ant/format_note.dart'
    as ant_format_note;
import 'package:design_system_examples/components/toolbar/appliance/format_note.dart'
    as appliance_format_note;
import 'package:design_system_examples/components/toolbar/brutal/format_note.dart'
    as brutal_format_note;
import 'package:design_system_examples/components/toolbar/carbon/format_note.dart'
    as carbon_format_note;
import 'package:design_system_examples/components/toolbar/civic/format_note.dart'
    as civic_format_note;
import 'package:design_system_examples/components/toolbar/clay/format_note.dart'
    as clay_format_note;
import 'package:design_system_examples/components/toolbar/comic/format_note.dart'
    as comic_format_note;
import 'package:design_system_examples/components/toolbar/cyberdeck/format_note.dart'
    as cyberdeck_format_note;
import 'package:design_system_examples/components/toolbar/fluent2/format_note.dart'
    as fluent2_format_note;
import 'package:design_system_examples/components/toolbar/frosted/format_note.dart'
    as frosted_format_note;
import 'package:design_system_examples/components/toolbar/gloss/format_note.dart'
    as gloss_format_note;
import 'package:design_system_examples/components/toolbar/hologram/format_note.dart'
    as hologram_format_note;
import 'package:design_system_examples/components/toolbar/hyper/format_note.dart'
    as hyper_format_note;
import 'package:design_system_examples/components/toolbar/keycap/format_note.dart'
    as keycap_format_note;
import 'package:design_system_examples/components/toolbar/lacquer/format_note.dart'
    as lacquer_format_note;
import 'package:design_system_examples/components/toolbar/ledger/format_note.dart'
    as ledger_format_note;
import 'package:design_system_examples/components/toolbar/liquid_glass/format_note.dart'
    as liquid_glass_format_note;
import 'package:design_system_examples/components/toolbar/material_expressive/format_note.dart'
    as material_expressive_format_note;
import 'package:design_system_examples/components/toolbar/minimal/format_note.dart'
    as minimal_format_note;
import 'package:design_system_examples/components/toolbar/neumorphism/format_note.dart'
    as neumorphism_format_note;
import 'package:design_system_examples/components/toolbar/northern_lights/format_note.dart'
    as northern_lights_format_note;
import 'package:design_system_examples/components/toolbar/nothing/format_note.dart'
    as nothing_format_note;
import 'package:design_system_examples/components/toolbar/one_ui/format_note.dart'
    as one_ui_format_note;
import 'package:design_system_examples/components/toolbar/pixel_art/format_note.dart'
    as pixel_art_format_note;
import 'package:design_system_examples/components/toolbar/polariscope/format_note.dart'
    as polariscope_format_note;
import 'package:design_system_examples/components/toolbar/retro_desktop/format_note.dart'
    as retro_desktop_format_note;
import 'package:design_system_examples/components/toolbar/sketch/format_note.dart'
    as sketch_format_note;
import 'package:design_system_examples/components/toolbar/spectrum/format_note.dart'
    as spectrum_format_note;
import 'package:design_system_examples/components/toolbar/mac_os_9/format_note.dart'
    as mac_os_9_format_note;
import 'package:design_system_examples/components/toolbar/streamline/format_note.dart'
    as streamline_format_note;
import 'package:design_system_examples/components/toolbar/studio/format_note.dart'
    as studio_format_note;
import 'package:design_system_examples/components/toolbar/terminal/format_note.dart'
    as terminal_format_note;
import 'package:design_system_examples/components/toolbar/weui/format_note.dart'
    as weui_format_note;
import 'package:design_system_examples/components/toolbar/windows_95/format_note.dart'
    as windows_95_format_note;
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
  'ant': (ant.wrapLook, const ant_format_note.FormatNote()),
  'appliance': (appliance.wrapLook, const appliance_format_note.FormatNote()),
  'brutal': (brutal.wrapLook, const brutal_format_note.FormatNote()),
  'carbon': (carbon.wrapLook, const carbon_format_note.FormatNote()),
  'civic': (civic.wrapLook, const civic_format_note.FormatNote()),
  'clay': (clay.wrapLook, const clay_format_note.FormatNote()),
  'comic': (comic.wrapLook, const comic_format_note.FormatNote()),
  'cyberdeck': (cyberdeck.wrapLook, const cyberdeck_format_note.FormatNote()),
  'fluent2': (fluent2.wrapLook, const fluent2_format_note.FormatNote()),
  'frosted': (frosted.wrapLook, const frosted_format_note.FormatNote()),
  'gloss': (gloss.wrapLook, const gloss_format_note.FormatNote()),
  'hologram': (hologram.wrapLook, const hologram_format_note.FormatNote()),
  'hyper': (hyper.wrapLook, const hyper_format_note.FormatNote()),
  'keycap': (keycap.wrapLook, const keycap_format_note.FormatNote()),
  'lacquer': (lacquer.wrapLook, const lacquer_format_note.FormatNote()),
  'ledger': (ledger.wrapLook, const ledger_format_note.FormatNote()),
  'liquid_glass': (
    liquid_glass.wrapLook,
    const liquid_glass_format_note.FormatNote(),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    const material_expressive_format_note.FormatNote(),
  ),
  'minimal': (minimal.wrapLook, const minimal_format_note.FormatNote()),
  'neumorphism': (
    neumorphism.wrapLook,
    const neumorphism_format_note.FormatNote(),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    const northern_lights_format_note.FormatNote(),
  ),
  'nothing': (nothing.wrapLook, const nothing_format_note.FormatNote()),
  'one_ui': (one_ui.wrapLook, const one_ui_format_note.FormatNote()),
  'pixel_art': (pixel_art.wrapLook, const pixel_art_format_note.FormatNote()),
  'polariscope': (
    polariscope.wrapLook,
    const polariscope_format_note.FormatNote(),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    const retro_desktop_format_note.FormatNote(),
  ),
  'sketch': (sketch.wrapLook, const sketch_format_note.FormatNote()),
  'spectrum': (spectrum.wrapLook, const spectrum_format_note.FormatNote()),
  'mac_os_9': (mac_os_9.wrapLook, const mac_os_9_format_note.FormatNote()),
  'streamline': (
    streamline.wrapLook,
    const streamline_format_note.FormatNote(),
  ),
  'studio': (studio.wrapLook, const studio_format_note.FormatNote()),
  'terminal': (terminal.wrapLook, const terminal_format_note.FormatNote()),
  'weui': (weui.wrapLook, const weui_format_note.FormatNote()),
  'windows_95': (
    windows_95.wrapLook,
    const windows_95_format_note.FormatNote(),
  ),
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
      final bold = find.semantics.byPredicate((node) {
        final data = node.getSemanticsData();
        return !node.isMergedIntoParent &&
            data.label.startsWith('Bold') &&
            data.hasAction(SemanticsAction.tap);
      }, describeMatch: (_) => 'Bold');
      SemanticsData said() => bold.evaluate().single.getSemanticsData();
      bool on() =>
          said().flagsCollection.isSelected == Tristate.isTrue ||
          said().value.isNotEmpty;
      expect(said().flagsCollection.isButton, isTrue);
      expect(said().flagsCollection.isToggled, Tristate.none);
      final before = on();
      tester.semantics.tap(bold);
      await tester.pump(const Duration(seconds: 1));
      expect(on(), !before);
      expect(said().flagsCollection.isToggled, Tristate.none);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
      semantics.dispose();
    });
  }
}
