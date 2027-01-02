// A finger, Page Down and Page Up turn the month of every look's calendar. Material's and Cupertino's are Flutter's own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/month_swipe.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/calendar/ant/pick_day.dart'
    as ant_calendar;
import 'package:design_system_examples/components/calendar/appliance/pick_day.dart'
    as appliance_calendar;
import 'package:design_system_examples/components/calendar/brutal/pick_day.dart'
    as brutal_calendar;
import 'package:design_system_examples/components/calendar/carbon/pick_day.dart'
    as carbon_calendar;
import 'package:design_system_examples/components/calendar/civic/pick_day.dart'
    as civic_calendar;
import 'package:design_system_examples/components/calendar/clay/pick_day.dart'
    as clay_calendar;
import 'package:design_system_examples/components/calendar/comic/pick_day.dart'
    as comic_calendar;
import 'package:design_system_examples/components/calendar/cyberdeck/pick_day.dart'
    as cyberdeck_calendar;
import 'package:design_system_examples/components/calendar/fluent2/pick_day.dart'
    as fluent2_calendar;
import 'package:design_system_examples/components/calendar/frosted/pick_day.dart'
    as frosted_calendar;
import 'package:design_system_examples/components/calendar/gloss/pick_day.dart'
    as gloss_calendar;
import 'package:design_system_examples/components/calendar/hologram/pick_day.dart'
    as hologram_calendar;
import 'package:design_system_examples/components/calendar/hyper/pick_day.dart'
    as hyper_calendar;
import 'package:design_system_examples/components/calendar/keycap/pick_day.dart'
    as keycap_calendar;
import 'package:design_system_examples/components/calendar/lacquer/pick_day.dart'
    as lacquer_calendar;
import 'package:design_system_examples/components/calendar/ledger/pick_day.dart'
    as ledger_calendar;
import 'package:design_system_examples/components/calendar/liquid_glass/pick_day.dart'
    as liquid_glass_calendar;
import 'package:design_system_examples/components/calendar/material_expressive/pick_day.dart'
    as material_expressive_calendar;
import 'package:design_system_examples/components/calendar/minimal/pick_day.dart'
    as minimal_calendar;
import 'package:design_system_examples/components/calendar/neumorphism/pick_day.dart'
    as neumorphism_calendar;
import 'package:design_system_examples/components/calendar/northern_lights/pick_day.dart'
    as northern_lights_calendar;
import 'package:design_system_examples/components/calendar/nothing/pick_day.dart'
    as nothing_calendar;
import 'package:design_system_examples/components/calendar/one_ui/pick_day.dart'
    as one_ui_calendar;
import 'package:design_system_examples/components/calendar/pixel_art/pick_day.dart'
    as pixel_art_calendar;
import 'package:design_system_examples/components/calendar/polariscope/pick_day.dart'
    as polariscope_calendar;
import 'package:design_system_examples/components/calendar/retro_desktop/pick_day.dart'
    as retro_desktop_calendar;
import 'package:design_system_examples/components/calendar/sketch/pick_day.dart'
    as sketch_calendar;
import 'package:design_system_examples/components/calendar/spectrum/pick_day.dart'
    as spectrum_calendar;
import 'package:design_system_examples/components/calendar/mac_os_9/pick_day.dart'
    as mac_os_9_calendar;
import 'package:design_system_examples/components/calendar/streamline/pick_day.dart'
    as streamline_calendar;
import 'package:design_system_examples/components/calendar/studio/pick_day.dart'
    as studio_calendar;
import 'package:design_system_examples/components/calendar/terminal/pick_day.dart'
    as terminal_calendar;
import 'package:design_system_examples/components/calendar/weui/pick_day.dart'
    as weui_calendar;
import 'package:design_system_examples/components/calendar/windows_95/pick_day.dart'
    as windows_95_calendar;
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
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

const Map<String, (_Wrap, Widget)> _looks = {
  'ant': (ant.wrapLook, ant_calendar.PickDay()),
  'appliance': (appliance.wrapLook, appliance_calendar.PickDay()),
  'brutal': (brutal.wrapLook, brutal_calendar.PickDay()),
  'carbon': (carbon.wrapLook, carbon_calendar.PickDay()),
  'civic': (civic.wrapLook, civic_calendar.PickDay()),
  'clay': (clay.wrapLook, clay_calendar.PickDay()),
  'comic': (comic.wrapLook, comic_calendar.PickDay()),
  'cyberdeck': (cyberdeck.wrapLook, cyberdeck_calendar.PickDay()),
  'fluent2': (fluent2.wrapLook, fluent2_calendar.PickDay()),
  'frosted': (frosted.wrapLook, frosted_calendar.PickDay()),
  'gloss': (gloss.wrapLook, gloss_calendar.PickDay()),
  'hologram': (hologram.wrapLook, hologram_calendar.PickDay()),
  'hyper': (hyper.wrapLook, hyper_calendar.PickDay()),
  'keycap': (keycap.wrapLook, keycap_calendar.PickDay()),
  'lacquer': (lacquer.wrapLook, lacquer_calendar.PickDay()),
  'ledger': (ledger.wrapLook, ledger_calendar.PickDay()),
  'liquid_glass': (liquid_glass.wrapLook, liquid_glass_calendar.PickDay()),
  'material_expressive': (
    material_expressive.wrapLook,
    material_expressive_calendar.PickDay(),
  ),
  'minimal': (minimal.wrapLook, minimal_calendar.PickDay()),
  'neumorphism': (neumorphism.wrapLook, neumorphism_calendar.PickDay()),
  'northern_lights': (
    northern_lights.wrapLook,
    northern_lights_calendar.PickDay(),
  ),
  'nothing': (nothing.wrapLook, nothing_calendar.PickDay()),
  'one_ui': (one_ui.wrapLook, one_ui_calendar.PickDay()),
  'pixel_art': (pixel_art.wrapLook, pixel_art_calendar.PickDay()),
  'polariscope': (polariscope.wrapLook, polariscope_calendar.PickDay()),
  'retro_desktop': (retro_desktop.wrapLook, retro_desktop_calendar.PickDay()),
  'sketch': (sketch.wrapLook, sketch_calendar.PickDay()),
  'spectrum': (spectrum.wrapLook, spectrum_calendar.PickDay()),
  'mac_os_9': (mac_os_9.wrapLook, mac_os_9_calendar.PickDay()),
  'streamline': (streamline.wrapLook, streamline_calendar.PickDay()),
  'studio': (studio.wrapLook, studio_calendar.PickDay()),
  'terminal': (terminal.wrapLook, terminal_calendar.PickDay()),
  'weui': (weui.wrapLook, weui_calendar.PickDay()),
  'windows_95': (windows_95.wrapLook, windows_95_calendar.PickDay()),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, calendar)) in _looks.entries) {
    group(look, () {
      testMonthSwipe(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        calendar: () => calendar,
      );
    });
  }
}
