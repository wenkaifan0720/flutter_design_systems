// Tab closes an open menu and an open select and goes on from its button, in every
// look but Liquid Glass, whose menus are Apple's: there Tab stays in the menu.
// Material's and Cupertino's are Flutter's own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/menu_tab.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/menu/ant/sort_files.dart'
    as ant_menu;
import 'package:design_system_examples/components/menu/appliance/sort_files.dart'
    as appliance_menu;
import 'package:design_system_examples/components/menu/brutal/sort_files.dart'
    as brutal_menu;
import 'package:design_system_examples/components/menu/carbon/sort_files.dart'
    as carbon_menu;
import 'package:design_system_examples/components/menu/civic/sort_files.dart'
    as civic_menu;
import 'package:design_system_examples/components/menu/clay/sort_files.dart'
    as clay_menu;
import 'package:design_system_examples/components/menu/comic/sort_files.dart'
    as comic_menu;
import 'package:design_system_examples/components/menu/cyberdeck/sort_files.dart'
    as cyberdeck_menu;
import 'package:design_system_examples/components/menu/fluent2/sort_files.dart'
    as fluent2_menu;
import 'package:design_system_examples/components/menu/frosted/sort_files.dart'
    as frosted_menu;
import 'package:design_system_examples/components/menu/gloss/sort_files.dart'
    as gloss_menu;
import 'package:design_system_examples/components/menu/hologram/sort_files.dart'
    as hologram_menu;
import 'package:design_system_examples/components/menu/hyper/sort_files.dart'
    as hyper_menu;
import 'package:design_system_examples/components/menu/keycap/sort_files.dart'
    as keycap_menu;
import 'package:design_system_examples/components/menu/lacquer/sort_files.dart'
    as lacquer_menu;
import 'package:design_system_examples/components/menu/ledger/sort_files.dart'
    as ledger_menu;
import 'package:design_system_examples/components/menu/material_expressive/sort_files.dart'
    as material_expressive_menu;
import 'package:design_system_examples/components/menu/minimal/sort_files.dart'
    as minimal_menu;
import 'package:design_system_examples/components/menu/neumorphism/sort_files.dart'
    as neumorphism_menu;
import 'package:design_system_examples/components/menu/northern_lights/sort_files.dart'
    as northern_lights_menu;
import 'package:design_system_examples/components/menu/nothing/sort_files.dart'
    as nothing_menu;
import 'package:design_system_examples/components/menu/one_ui/sort_files.dart'
    as one_ui_menu;
import 'package:design_system_examples/components/menu/pixel_art/sort_files.dart'
    as pixel_art_menu;
import 'package:design_system_examples/components/menu/polariscope/sort_files.dart'
    as polariscope_menu;
import 'package:design_system_examples/components/menu/retro_desktop/sort_files.dart'
    as retro_desktop_menu;
import 'package:design_system_examples/components/menu/sketch/sort_files.dart'
    as sketch_menu;
import 'package:design_system_examples/components/menu/spectrum/sort_files.dart'
    as spectrum_menu;
import 'package:design_system_examples/components/menu/mac_os_9/sort_files.dart'
    as mac_os_9_menu;
import 'package:design_system_examples/components/menu/streamline/sort_files.dart'
    as streamline_menu;
import 'package:design_system_examples/components/menu/studio/sort_files.dart'
    as studio_menu;
import 'package:design_system_examples/components/menu/terminal/sort_files.dart'
    as terminal_menu;
import 'package:design_system_examples/components/menu/weui/sort_files.dart'
    as weui_menu;
import 'package:design_system_examples/components/menu/windows_95/sort_files.dart'
    as windows_95_menu;
import 'package:design_system_examples/components/select/ant/choose_paper.dart'
    as ant_select;
import 'package:design_system_examples/components/select/appliance/choose_paper.dart'
    as appliance_select;
import 'package:design_system_examples/components/select/brutal/choose_paper.dart'
    as brutal_select;
import 'package:design_system_examples/components/select/carbon/choose_paper.dart'
    as carbon_select;
import 'package:design_system_examples/components/select/civic/choose_paper.dart'
    as civic_select;
import 'package:design_system_examples/components/select/clay/choose_paper.dart'
    as clay_select;
import 'package:design_system_examples/components/select/comic/choose_paper.dart'
    as comic_select;
import 'package:design_system_examples/components/select/cyberdeck/choose_paper.dart'
    as cyberdeck_select;
import 'package:design_system_examples/components/select/fluent2/choose_paper.dart'
    as fluent2_select;
import 'package:design_system_examples/components/select/frosted/choose_paper.dart'
    as frosted_select;
import 'package:design_system_examples/components/select/gloss/choose_paper.dart'
    as gloss_select;
import 'package:design_system_examples/components/select/hologram/choose_paper.dart'
    as hologram_select;
import 'package:design_system_examples/components/select/hyper/choose_paper.dart'
    as hyper_select;
import 'package:design_system_examples/components/select/keycap/choose_paper.dart'
    as keycap_select;
import 'package:design_system_examples/components/select/lacquer/choose_paper.dart'
    as lacquer_select;
import 'package:design_system_examples/components/select/ledger/choose_paper.dart'
    as ledger_select;
import 'package:design_system_examples/components/select/material_expressive/choose_paper.dart'
    as material_expressive_select;
import 'package:design_system_examples/components/select/minimal/choose_paper.dart'
    as minimal_select;
import 'package:design_system_examples/components/select/neumorphism/choose_paper.dart'
    as neumorphism_select;
import 'package:design_system_examples/components/select/northern_lights/choose_paper.dart'
    as northern_lights_select;
import 'package:design_system_examples/components/select/nothing/choose_paper.dart'
    as nothing_select;
import 'package:design_system_examples/components/select/one_ui/choose_paper.dart'
    as one_ui_select;
import 'package:design_system_examples/components/select/pixel_art/choose_paper.dart'
    as pixel_art_select;
import 'package:design_system_examples/components/select/polariscope/choose_paper.dart'
    as polariscope_select;
import 'package:design_system_examples/components/select/retro_desktop/choose_paper.dart'
    as retro_desktop_select;
import 'package:design_system_examples/components/select/sketch/choose_paper.dart'
    as sketch_select;
import 'package:design_system_examples/components/select/spectrum/choose_paper.dart'
    as spectrum_select;
import 'package:design_system_examples/components/select/mac_os_9/choose_paper.dart'
    as mac_os_9_select;
import 'package:design_system_examples/components/select/streamline/choose_paper.dart'
    as streamline_select;
import 'package:design_system_examples/components/select/studio/choose_paper.dart'
    as studio_select;
import 'package:design_system_examples/components/select/terminal/choose_paper.dart'
    as terminal_select;
import 'package:design_system_examples/components/select/weui/choose_paper.dart'
    as weui_select;
import 'package:design_system_examples/components/select/windows_95/choose_paper.dart'
    as windows_95_select;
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

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, Map<String, ValueGetter<Widget>>)> _looks = {
  'ant': (
    ant.wrapLook,
    {'a menu': ant_menu.SortFiles.new, 'a select': ant_select.ChoosePaper.new},
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a menu': appliance_menu.SortFiles.new,
      'a select': appliance_select.ChoosePaper.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a menu': brutal_menu.SortFiles.new,
      'a select': brutal_select.ChoosePaper.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a menu': carbon_menu.SortFiles.new,
      'a select': carbon_select.ChoosePaper.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a menu': civic_menu.SortFiles.new,
      'a select': civic_select.ChoosePaper.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a menu': clay_menu.SortFiles.new,
      'a select': clay_select.ChoosePaper.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'a menu': comic_menu.SortFiles.new,
      'a select': comic_select.ChoosePaper.new,
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a menu': cyberdeck_menu.SortFiles.new,
      'a select': cyberdeck_select.ChoosePaper.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a menu': fluent2_menu.SortFiles.new,
      'a select': fluent2_select.ChoosePaper.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a menu': frosted_menu.SortFiles.new,
      'a select': frosted_select.ChoosePaper.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a menu': gloss_menu.SortFiles.new,
      'a select': gloss_select.ChoosePaper.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a menu': hologram_menu.SortFiles.new,
      'a select': hologram_select.ChoosePaper.new,
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a menu': hyper_menu.SortFiles.new,
      'a select': hyper_select.ChoosePaper.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a menu': keycap_menu.SortFiles.new,
      'a select': keycap_select.ChoosePaper.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a menu': lacquer_menu.SortFiles.new,
      'a select': lacquer_select.ChoosePaper.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a menu': ledger_menu.SortFiles.new,
      'a select': ledger_select.ChoosePaper.new,
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a menu': material_expressive_menu.SortFiles.new,
      'a select': material_expressive_select.ChoosePaper.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a menu': minimal_menu.SortFiles.new,
      'a select': minimal_select.ChoosePaper.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a menu': neumorphism_menu.SortFiles.new,
      'a select': neumorphism_select.ChoosePaper.new,
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a menu': northern_lights_menu.SortFiles.new,
      'a select': northern_lights_select.ChoosePaper.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a menu': nothing_menu.SortFiles.new,
      'a select': nothing_select.ChoosePaper.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a menu': one_ui_menu.SortFiles.new,
      'a select': one_ui_select.ChoosePaper.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a menu': pixel_art_menu.SortFiles.new,
      'a select': pixel_art_select.ChoosePaper.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a menu': polariscope_menu.SortFiles.new,
      'a select': polariscope_select.ChoosePaper.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a menu': retro_desktop_menu.SortFiles.new,
      'a select': retro_desktop_select.ChoosePaper.new,
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a menu': sketch_menu.SortFiles.new,
      'a select': sketch_select.ChoosePaper.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a menu': spectrum_menu.SortFiles.new,
      'a select': spectrum_select.ChoosePaper.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a menu': mac_os_9_menu.SortFiles.new,
      'a select': mac_os_9_select.ChoosePaper.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a menu': streamline_menu.SortFiles.new,
      'a select': streamline_select.ChoosePaper.new,
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'a menu': studio_menu.SortFiles.new,
      'a select': studio_select.ChoosePaper.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a menu': terminal_menu.SortFiles.new,
      'a select': terminal_select.ChoosePaper.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a menu': weui_menu.SortFiles.new,
      'a select': weui_select.ChoosePaper.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a menu': windows_95_menu.SortFiles.new,
      'a select': windows_95_select.ChoosePaper.new,
    },
  ),
};

// Ledger's choices are in a sheet, where Tab stays.
const _sheets = {'ledger a menu'};

void main() {
  for (final MapEntry(key: look, value: (wrap, menus)) in _looks.entries) {
    group(look, () {
      testTabLeavesMenu(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        menus: {
          for (final MapEntry(key: name, value: menu) in menus.entries)
            if (!_sheets.contains('$look $name')) name: menu,
        },
      );
    });
  }
}
