// Enter goes through the tour of every look, step by step: the button that leads on keeps the focus. Material and Cupertino
// have no tour.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/tour/ant/take_tour.dart'
    as ant_tour;
import 'package:design_system_examples/components/tour/appliance/take_tour.dart'
    as appliance_tour;
import 'package:design_system_examples/components/tour/brutal/take_tour.dart'
    as brutal_tour;
import 'package:design_system_examples/components/tour/carbon/take_tour.dart'
    as carbon_tour;
import 'package:design_system_examples/components/tour/civic/take_tour.dart'
    as civic_tour;
import 'package:design_system_examples/components/tour/clay/take_tour.dart'
    as clay_tour;
import 'package:design_system_examples/components/tour/comic/take_tour.dart'
    as comic_tour;
import 'package:design_system_examples/components/tour/cyberdeck/take_tour.dart'
    as cyberdeck_tour;
import 'package:design_system_examples/components/tour/fluent2/take_tour.dart'
    as fluent2_tour;
import 'package:design_system_examples/components/tour/frosted/take_tour.dart'
    as frosted_tour;
import 'package:design_system_examples/components/tour/gloss/take_tour.dart'
    as gloss_tour;
import 'package:design_system_examples/components/tour/hologram/take_tour.dart'
    as hologram_tour;
import 'package:design_system_examples/components/tour/hyper/take_tour.dart'
    as hyper_tour;
import 'package:design_system_examples/components/tour/keycap/take_tour.dart'
    as keycap_tour;
import 'package:design_system_examples/components/tour/lacquer/take_tour.dart'
    as lacquer_tour;
import 'package:design_system_examples/components/tour/ledger/take_tour.dart'
    as ledger_tour;
import 'package:design_system_examples/components/tour/liquid_glass/take_tour.dart'
    as liquid_glass_tour;
import 'package:design_system_examples/components/tour/material_expressive/take_tour.dart'
    as material_expressive_tour;
import 'package:design_system_examples/components/tour/minimal/take_tour.dart'
    as minimal_tour;
import 'package:design_system_examples/components/tour/neumorphism/take_tour.dart'
    as neumorphism_tour;
import 'package:design_system_examples/components/tour/northern_lights/take_tour.dart'
    as northern_lights_tour;
import 'package:design_system_examples/components/tour/nothing/take_tour.dart'
    as nothing_tour;
import 'package:design_system_examples/components/tour/one_ui/take_tour.dart'
    as one_ui_tour;
import 'package:design_system_examples/components/tour/pixel_art/take_tour.dart'
    as pixel_art_tour;
import 'package:design_system_examples/components/tour/polariscope/take_tour.dart'
    as polariscope_tour;
import 'package:design_system_examples/components/tour/retro_desktop/take_tour.dart'
    as retro_desktop_tour;
import 'package:design_system_examples/components/tour/sketch/take_tour.dart'
    as sketch_tour;
import 'package:design_system_examples/components/tour/spectrum/take_tour.dart'
    as spectrum_tour;
import 'package:design_system_examples/components/tour/mac_os_9/take_tour.dart'
    as mac_os_9_tour;
import 'package:design_system_examples/components/tour/streamline/take_tour.dart'
    as streamline_tour;
import 'package:design_system_examples/components/tour/studio/take_tour.dart'
    as studio_tour;
import 'package:design_system_examples/components/tour/terminal/take_tour.dart'
    as terminal_tour;
import 'package:design_system_examples/components/tour/weui/take_tour.dart'
    as weui_tour;
import 'package:design_system_examples/components/tour/windows_95/take_tour.dart'
    as windows_95_tour;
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
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, ValueGetter<Widget>)> _looks = {
  'ant': (ant.wrapLook, ant_tour.TakeTour.new),
  'appliance': (appliance.wrapLook, appliance_tour.TakeTour.new),
  'brutal': (brutal.wrapLook, brutal_tour.TakeTour.new),
  'carbon': (carbon.wrapLook, carbon_tour.TakeTour.new),
  'civic': (civic.wrapLook, civic_tour.TakeTour.new),
  'clay': (clay.wrapLook, clay_tour.TakeTour.new),
  'comic': (comic.wrapLook, comic_tour.TakeTour.new),
  'cyberdeck': (cyberdeck.wrapLook, cyberdeck_tour.TakeTour.new),
  'fluent2': (fluent2.wrapLook, fluent2_tour.TakeTour.new),
  'frosted': (frosted.wrapLook, frosted_tour.TakeTour.new),
  'gloss': (gloss.wrapLook, gloss_tour.TakeTour.new),
  'hologram': (hologram.wrapLook, hologram_tour.TakeTour.new),
  'hyper': (hyper.wrapLook, hyper_tour.TakeTour.new),
  'keycap': (keycap.wrapLook, keycap_tour.TakeTour.new),
  'lacquer': (lacquer.wrapLook, lacquer_tour.TakeTour.new),
  'ledger': (ledger.wrapLook, ledger_tour.TakeTour.new),
  'liquid_glass': (liquid_glass.wrapLook, liquid_glass_tour.TakeTour.new),
  'material_expressive': (
    material_expressive.wrapLook,
    material_expressive_tour.TakeTour.new,
  ),
  'minimal': (minimal.wrapLook, minimal_tour.TakeTour.new),
  'neumorphism': (neumorphism.wrapLook, neumorphism_tour.TakeTour.new),
  'northern_lights': (
    northern_lights.wrapLook,
    northern_lights_tour.TakeTour.new,
  ),
  'nothing': (nothing.wrapLook, nothing_tour.TakeTour.new),
  'one_ui': (one_ui.wrapLook, one_ui_tour.TakeTour.new),
  'pixel_art': (pixel_art.wrapLook, pixel_art_tour.TakeTour.new),
  'polariscope': (polariscope.wrapLook, polariscope_tour.TakeTour.new),
  'retro_desktop': (retro_desktop.wrapLook, retro_desktop_tour.TakeTour.new),
  'sketch': (sketch.wrapLook, sketch_tour.TakeTour.new),
  'spectrum': (spectrum.wrapLook, spectrum_tour.TakeTour.new),
  'mac_os_9': (mac_os_9.wrapLook, mac_os_9_tour.TakeTour.new),
  'streamline': (streamline.wrapLook, streamline_tour.TakeTour.new),
  'studio': (studio.wrapLook, studio_tour.TakeTour.new),
  'terminal': (terminal.wrapLook, terminal_tour.TakeTour.new),
  'weui': (weui.wrapLook, weui_tour.TakeTour.new),
  'windows_95': (windows_95.wrapLook, windows_95_tour.TakeTour.new),
};

// Some looks write in capitals.
Finder _words(String words) =>
    find.textContaining(RegExp(words, caseSensitive: false));

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 25));
  }
}

void main() {
  for (final MapEntry(key: look, value: (wrap, tour)) in _looks.entries) {
    testWidgets(look, (tester) async {
      await tester.pumpWidget(
        wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          Center(child: tour()),
        ),
      );
      await _rest(tester);
      await tester.tap(_words('Take (the|a quick) tour').first);
      await _rest(tester);
      expect(_words('Find any task by'), findsWidgets);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _rest(tester);
      expect(_words('Add a task to'), findsWidgets);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _rest(tester);
      expect(_words('All set'), findsWidgets);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _rest(tester);
      expect(_words('All set'), findsNothing);
    });
  }
}
