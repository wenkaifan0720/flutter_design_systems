// A screen reader hears the row that the arrow keys go to, in every look: in a
// menu, a select, a combobox and a command palette.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/arrows_heard.dart';
import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/components/menu/ant/sort_files.dart'
    as ant_menu;
import 'package:design_system_examples/components/select/ant/choose_paper.dart'
    as ant_select;
import 'package:design_system_examples/components/combobox/ant/find_city.dart'
    as ant_combobox;
import 'package:design_system_examples/components/command-palette/ant/find_command.dart'
    as ant_command_palette;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/components/menu/appliance/sort_files.dart'
    as appliance_menu;
import 'package:design_system_examples/components/select/appliance/choose_paper.dart'
    as appliance_select;
import 'package:design_system_examples/components/combobox/appliance/find_city.dart'
    as appliance_combobox;
import 'package:design_system_examples/components/command-palette/appliance/find_command.dart'
    as appliance_command_palette;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/components/menu/brutal/sort_files.dart'
    as brutal_menu;
import 'package:design_system_examples/components/select/brutal/choose_paper.dart'
    as brutal_select;
import 'package:design_system_examples/components/combobox/brutal/find_city.dart'
    as brutal_combobox;
import 'package:design_system_examples/components/command-palette/brutal/find_command.dart'
    as brutal_command_palette;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/components/menu/carbon/sort_files.dart'
    as carbon_menu;
import 'package:design_system_examples/components/select/carbon/choose_paper.dart'
    as carbon_select;
import 'package:design_system_examples/components/combobox/carbon/find_city.dart'
    as carbon_combobox;
import 'package:design_system_examples/components/command-palette/carbon/find_command.dart'
    as carbon_command_palette;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/components/menu/civic/sort_files.dart'
    as civic_menu;
import 'package:design_system_examples/components/select/civic/choose_paper.dart'
    as civic_select;
import 'package:design_system_examples/components/combobox/civic/find_city.dart'
    as civic_combobox;
import 'package:design_system_examples/components/command-palette/civic/find_command.dart'
    as civic_command_palette;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/components/menu/clay/sort_files.dart'
    as clay_menu;
import 'package:design_system_examples/components/select/clay/choose_paper.dart'
    as clay_select;
import 'package:design_system_examples/components/combobox/clay/find_city.dart'
    as clay_combobox;
import 'package:design_system_examples/components/command-palette/clay/find_command.dart'
    as clay_command_palette;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/menu/comic/sort_files.dart'
    as comic_menu;
import 'package:design_system_examples/components/select/comic/choose_paper.dart'
    as comic_select;
import 'package:design_system_examples/components/combobox/comic/find_city.dart'
    as comic_combobox;
import 'package:design_system_examples/components/command-palette/comic/find_command.dart'
    as comic_command_palette;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/components/menu/cyberdeck/sort_files.dart'
    as cyberdeck_menu;
import 'package:design_system_examples/components/select/cyberdeck/choose_paper.dart'
    as cyberdeck_select;
import 'package:design_system_examples/components/combobox/cyberdeck/find_city.dart'
    as cyberdeck_combobox;
import 'package:design_system_examples/components/command-palette/cyberdeck/find_command.dart'
    as cyberdeck_command_palette;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/components/menu/fluent2/sort_files.dart'
    as fluent2_menu;
import 'package:design_system_examples/components/select/fluent2/choose_paper.dart'
    as fluent2_select;
import 'package:design_system_examples/components/combobox/fluent2/find_city.dart'
    as fluent2_combobox;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/components/menu/frosted/sort_files.dart'
    as frosted_menu;
import 'package:design_system_examples/components/select/frosted/choose_paper.dart'
    as frosted_select;
import 'package:design_system_examples/components/combobox/frosted/find_city.dart'
    as frosted_combobox;
import 'package:design_system_examples/components/command-palette/frosted/find_command.dart'
    as frosted_command_palette;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/components/menu/gloss/sort_files.dart'
    as gloss_menu;
import 'package:design_system_examples/components/select/gloss/choose_paper.dart'
    as gloss_select;
import 'package:design_system_examples/components/combobox/gloss/find_city.dart'
    as gloss_combobox;
import 'package:design_system_examples/components/command-palette/gloss/find_command.dart'
    as gloss_command_palette;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/components/menu/hologram/sort_files.dart'
    as hologram_menu;
import 'package:design_system_examples/components/select/hologram/choose_paper.dart'
    as hologram_select;
import 'package:design_system_examples/components/combobox/hologram/find_city.dart'
    as hologram_combobox;
import 'package:design_system_examples/components/command-palette/hologram/find_command.dart'
    as hologram_command_palette;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/components/menu/hyper/sort_files.dart'
    as hyper_menu;
import 'package:design_system_examples/components/select/hyper/choose_paper.dart'
    as hyper_select;
import 'package:design_system_examples/components/combobox/hyper/find_city.dart'
    as hyper_combobox;
import 'package:design_system_examples/components/command-palette/hyper/find_command.dart'
    as hyper_command_palette;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/components/menu/keycap/sort_files.dart'
    as keycap_menu;
import 'package:design_system_examples/components/select/keycap/choose_paper.dart'
    as keycap_select;
import 'package:design_system_examples/components/combobox/keycap/find_city.dart'
    as keycap_combobox;
import 'package:design_system_examples/components/command-palette/keycap/find_command.dart'
    as keycap_command_palette;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/components/menu/lacquer/sort_files.dart'
    as lacquer_menu;
import 'package:design_system_examples/components/select/lacquer/choose_paper.dart'
    as lacquer_select;
import 'package:design_system_examples/components/combobox/lacquer/find_city.dart'
    as lacquer_combobox;
import 'package:design_system_examples/components/command-palette/lacquer/find_command.dart'
    as lacquer_command_palette;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
import 'package:design_system_examples/components/menu/ledger/sort_files.dart'
    as ledger_menu;
import 'package:design_system_examples/components/select/ledger/choose_paper.dart'
    as ledger_select;
import 'package:design_system_examples/components/combobox/ledger/find_city.dart'
    as ledger_combobox;
import 'package:design_system_examples/components/command-palette/ledger/find_command.dart'
    as ledger_command_palette;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive;
import 'package:design_system_examples/components/menu/material_expressive/sort_files.dart'
    as material_expressive_menu;
import 'package:design_system_examples/components/select/material_expressive/choose_paper.dart'
    as material_expressive_select;
import 'package:design_system_examples/components/combobox/material_expressive/find_city.dart'
    as material_expressive_combobox;
import 'package:design_system_examples/minimal/theme.dart' as minimal;
import 'package:design_system_examples/components/menu/minimal/sort_files.dart'
    as minimal_menu;
import 'package:design_system_examples/components/select/minimal/choose_paper.dart'
    as minimal_select;
import 'package:design_system_examples/components/combobox/minimal/find_city.dart'
    as minimal_combobox;
import 'package:design_system_examples/components/command-palette/minimal/find_command.dart'
    as minimal_command_palette;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/components/menu/neumorphism/sort_files.dart'
    as neumorphism_menu;
import 'package:design_system_examples/components/select/neumorphism/choose_paper.dart'
    as neumorphism_select;
import 'package:design_system_examples/components/combobox/neumorphism/find_city.dart'
    as neumorphism_combobox;
import 'package:design_system_examples/components/command-palette/neumorphism/find_command.dart'
    as neumorphism_command_palette;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights;
import 'package:design_system_examples/components/menu/northern_lights/sort_files.dart'
    as northern_lights_menu;
import 'package:design_system_examples/components/select/northern_lights/choose_paper.dart'
    as northern_lights_select;
import 'package:design_system_examples/components/combobox/northern_lights/find_city.dart'
    as northern_lights_combobox;
import 'package:design_system_examples/components/command-palette/northern_lights/find_command.dart'
    as northern_lights_command_palette;
import 'package:design_system_examples/nothing/theme.dart' as nothing;
import 'package:design_system_examples/components/menu/nothing/sort_files.dart'
    as nothing_menu;
import 'package:design_system_examples/components/select/nothing/choose_paper.dart'
    as nothing_select;
import 'package:design_system_examples/components/combobox/nothing/find_city.dart'
    as nothing_combobox;
import 'package:design_system_examples/components/command-palette/nothing/find_command.dart'
    as nothing_command_palette;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui;
import 'package:design_system_examples/components/menu/one_ui/sort_files.dart'
    as one_ui_menu;
import 'package:design_system_examples/components/select/one_ui/choose_paper.dart'
    as one_ui_select;
import 'package:design_system_examples/components/combobox/one_ui/find_city.dart'
    as one_ui_combobox;
import 'package:design_system_examples/components/command-palette/one_ui/find_command.dart'
    as one_ui_command_palette;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art;
import 'package:design_system_examples/components/menu/pixel_art/sort_files.dart'
    as pixel_art_menu;
import 'package:design_system_examples/components/select/pixel_art/choose_paper.dart'
    as pixel_art_select;
import 'package:design_system_examples/components/combobox/pixel_art/find_city.dart'
    as pixel_art_combobox;
import 'package:design_system_examples/components/command-palette/pixel_art/find_command.dart'
    as pixel_art_command_palette;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/components/menu/polariscope/sort_files.dart'
    as polariscope_menu;
import 'package:design_system_examples/components/select/polariscope/choose_paper.dart'
    as polariscope_select;
import 'package:design_system_examples/components/combobox/polariscope/find_city.dart'
    as polariscope_combobox;
import 'package:design_system_examples/components/command-palette/polariscope/find_command.dart'
    as polariscope_command_palette;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop;
import 'package:design_system_examples/components/menu/retro_desktop/sort_files.dart'
    as retro_desktop_menu;
import 'package:design_system_examples/components/select/retro_desktop/choose_paper.dart'
    as retro_desktop_select;
import 'package:design_system_examples/components/combobox/retro_desktop/find_city.dart'
    as retro_desktop_combobox;
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/components/menu/sketch/sort_files.dart'
    as sketch_menu;
import 'package:design_system_examples/components/select/sketch/choose_paper.dart'
    as sketch_select;
import 'package:design_system_examples/components/combobox/sketch/find_city.dart'
    as sketch_combobox;
import 'package:design_system_examples/components/command-palette/sketch/find_command.dart'
    as sketch_command_palette;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/components/menu/spectrum/sort_files.dart'
    as spectrum_menu;
import 'package:design_system_examples/components/menu/mac_os_9/sort_files.dart'
    as mac_os_9_menu;
import 'package:design_system_examples/components/select/spectrum/choose_paper.dart'
    as spectrum_select;
import 'package:design_system_examples/components/select/mac_os_9/choose_paper.dart'
    as mac_os_9_select;
import 'package:design_system_examples/components/combobox/spectrum/find_city.dart'
    as spectrum_combobox;
import 'package:design_system_examples/components/combobox/mac_os_9/find_city.dart'
    as mac_os_9_combobox;
import 'package:design_system_examples/components/command-palette/spectrum/find_command.dart'
    as spectrum_command_palette;
import 'package:design_system_examples/components/command-palette/mac_os_9/find_command.dart'
    as mac_os_9_command_palette;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/components/menu/streamline/sort_files.dart'
    as streamline_menu;
import 'package:design_system_examples/components/select/streamline/choose_paper.dart'
    as streamline_select;
import 'package:design_system_examples/components/combobox/streamline/find_city.dart'
    as streamline_combobox;
import 'package:design_system_examples/components/command-palette/streamline/find_command.dart'
    as streamline_command_palette;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/components/menu/studio/sort_files.dart'
    as studio_menu;
import 'package:design_system_examples/components/select/studio/choose_paper.dart'
    as studio_select;
import 'package:design_system_examples/components/combobox/studio/find_city.dart'
    as studio_combobox;
import 'package:design_system_examples/components/command-palette/studio/find_command.dart'
    as studio_command_palette;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/components/menu/terminal/sort_files.dart'
    as terminal_menu;
import 'package:design_system_examples/components/select/terminal/choose_paper.dart'
    as terminal_select;
import 'package:design_system_examples/components/combobox/terminal/find_city.dart'
    as terminal_combobox;
import 'package:design_system_examples/components/command-palette/terminal/find_command.dart'
    as terminal_command_palette;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;
import 'package:design_system_examples/components/menu/weui/sort_files.dart'
    as weui_menu;
import 'package:design_system_examples/components/menu/windows_95/sort_files.dart'
    as windows_95_menu;
import 'package:design_system_examples/components/select/weui/choose_paper.dart'
    as weui_select;
import 'package:design_system_examples/components/select/windows_95/choose_paper.dart'
    as windows_95_select;
import 'package:design_system_examples/components/combobox/weui/find_city.dart'
    as weui_combobox;
import 'package:design_system_examples/components/combobox/windows_95/find_city.dart'
    as windows_95_combobox;
import 'package:design_system_examples/components/command-palette/weui/find_command.dart'
    as weui_command_palette;
import 'package:design_system_examples/components/command-palette/windows_95/find_command.dart'
    as windows_95_command_palette;

final _looks = {
  'ant': (
    ant.wrapLook,
    {
      'a menu': ant_menu.SortFiles.new,
      'a select': ant_select.ChoosePaper.new,
      'a combobox': ant_combobox.FindCity.new,
      'a command palette': ant_command_palette.FindCommand.new,
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a menu': appliance_menu.SortFiles.new,
      'a select': appliance_select.ChoosePaper.new,
      'a combobox': appliance_combobox.FindCity.new,
      'a command palette': appliance_command_palette.FindCommand.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a menu': brutal_menu.SortFiles.new,
      'a select': brutal_select.ChoosePaper.new,
      'a combobox': brutal_combobox.FindCity.new,
      'a command palette': brutal_command_palette.FindCommand.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a menu': carbon_menu.SortFiles.new,
      'a select': carbon_select.ChoosePaper.new,
      'a combobox': carbon_combobox.FindCity.new,
      'a command palette': carbon_command_palette.FindCommand.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a menu': civic_menu.SortFiles.new,
      'a select': civic_select.ChoosePaper.new,
      'a combobox': civic_combobox.FindCity.new,
      'a command palette': civic_command_palette.FindCommand.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a menu': clay_menu.SortFiles.new,
      'a select': clay_select.ChoosePaper.new,
      'a combobox': clay_combobox.FindCity.new,
      'a command palette': clay_command_palette.FindCommand.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'a menu': comic_menu.SortFiles.new,
      'a select': comic_select.ChoosePaper.new,
      'a combobox': comic_combobox.FindCity.new,
      'a command palette': comic_command_palette.FindCommand.new,
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a menu': cyberdeck_menu.SortFiles.new,
      'a select': cyberdeck_select.ChoosePaper.new,
      'a combobox': cyberdeck_combobox.FindCity.new,
      'a command palette': cyberdeck_command_palette.FindCommand.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a menu': fluent2_menu.SortFiles.new,
      'a select': fluent2_select.ChoosePaper.new,
      'a combobox': fluent2_combobox.FindCity.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a menu': frosted_menu.SortFiles.new,
      'a select': frosted_select.ChoosePaper.new,
      'a combobox': frosted_combobox.FindCity.new,
      'a command palette': frosted_command_palette.FindCommand.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a menu': gloss_menu.SortFiles.new,
      'a select': gloss_select.ChoosePaper.new,
      'a combobox': gloss_combobox.FindCity.new,
      'a command palette': gloss_command_palette.FindCommand.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a menu': hologram_menu.SortFiles.new,
      'a select': hologram_select.ChoosePaper.new,
      'a combobox': hologram_combobox.FindCity.new,
      'a command palette': hologram_command_palette.FindCommand.new,
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a menu': hyper_menu.SortFiles.new,
      'a select': hyper_select.ChoosePaper.new,
      'a combobox': hyper_combobox.FindCity.new,
      'a command palette': hyper_command_palette.FindCommand.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a menu': keycap_menu.SortFiles.new,
      'a select': keycap_select.ChoosePaper.new,
      'a combobox': keycap_combobox.FindCity.new,
      'a command palette': keycap_command_palette.FindCommand.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a menu': lacquer_menu.SortFiles.new,
      'a select': lacquer_select.ChoosePaper.new,
      'a combobox': lacquer_combobox.FindCity.new,
      'a command palette': lacquer_command_palette.FindCommand.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a menu': ledger_menu.SortFiles.new,
      'a select': ledger_select.ChoosePaper.new,
      'a combobox': ledger_combobox.FindCity.new,
      'a command palette': ledger_command_palette.FindCommand.new,
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a menu': material_expressive_menu.SortFiles.new,
      'a select': material_expressive_select.ChoosePaper.new,
      'a combobox': material_expressive_combobox.FindCity.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a menu': minimal_menu.SortFiles.new,
      'a select': minimal_select.ChoosePaper.new,
      'a combobox': minimal_combobox.FindCity.new,
      'a command palette': minimal_command_palette.FindCommand.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a menu': neumorphism_menu.SortFiles.new,
      'a select': neumorphism_select.ChoosePaper.new,
      'a combobox': neumorphism_combobox.FindCity.new,
      'a command palette': neumorphism_command_palette.FindCommand.new,
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a menu': northern_lights_menu.SortFiles.new,
      'a select': northern_lights_select.ChoosePaper.new,
      'a combobox': northern_lights_combobox.FindCity.new,
      'a command palette': northern_lights_command_palette.FindCommand.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a menu': nothing_menu.SortFiles.new,
      'a select': nothing_select.ChoosePaper.new,
      'a combobox': nothing_combobox.FindCity.new,
      'a command palette': nothing_command_palette.FindCommand.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a menu': one_ui_menu.SortFiles.new,
      'a select': one_ui_select.ChoosePaper.new,
      'a combobox': one_ui_combobox.FindCity.new,
      'a command palette': one_ui_command_palette.FindCommand.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a menu': pixel_art_menu.SortFiles.new,
      'a select': pixel_art_select.ChoosePaper.new,
      'a combobox': pixel_art_combobox.FindCity.new,
      'a command palette': pixel_art_command_palette.FindCommand.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a menu': polariscope_menu.SortFiles.new,
      'a select': polariscope_select.ChoosePaper.new,
      'a combobox': polariscope_combobox.FindCity.new,
      'a command palette': polariscope_command_palette.FindCommand.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a menu': retro_desktop_menu.SortFiles.new,
      'a select': retro_desktop_select.ChoosePaper.new,
      'a combobox': retro_desktop_combobox.FindCity.new,
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a menu': sketch_menu.SortFiles.new,
      'a select': sketch_select.ChoosePaper.new,
      'a combobox': sketch_combobox.FindCity.new,
      'a command palette': sketch_command_palette.FindCommand.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a menu': spectrum_menu.SortFiles.new,
      'a select': spectrum_select.ChoosePaper.new,
      'a combobox': spectrum_combobox.FindCity.new,
      'a command palette': spectrum_command_palette.FindCommand.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a menu': mac_os_9_menu.SortFiles.new,
      'a select': mac_os_9_select.ChoosePaper.new,
      'a combobox': mac_os_9_combobox.FindCity.new,
      'a command palette': mac_os_9_command_palette.FindCommand.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a menu': streamline_menu.SortFiles.new,
      'a select': streamline_select.ChoosePaper.new,
      'a combobox': streamline_combobox.FindCity.new,
      'a command palette': streamline_command_palette.FindCommand.new,
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'a menu': studio_menu.SortFiles.new,
      'a select': studio_select.ChoosePaper.new,
      'a combobox': studio_combobox.FindCity.new,
      'a command palette': studio_command_palette.FindCommand.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a menu': terminal_menu.SortFiles.new,
      'a select': terminal_select.ChoosePaper.new,
      'a combobox': terminal_combobox.FindCity.new,
      'a command palette': terminal_command_palette.FindCommand.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a menu': weui_menu.SortFiles.new,
      'a select': weui_select.ChoosePaper.new,
      'a combobox': weui_combobox.FindCity.new,
      'a command palette': weui_command_palette.FindCommand.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a menu': windows_95_menu.SortFiles.new,
      'a select': windows_95_select.ChoosePaper.new,
      'a combobox': windows_95_combobox.FindCity.new,
      'a command palette': windows_95_command_palette.FindCommand.new,
    },
  ),
};

const _rows = {
  'a menu': ['Name', 'Date'],
  'a select': ['A4', 'A5', 'Letter'],
  'a combobox': ['Lima', 'Lisbon', 'Oslo'],
  'a command palette': ['Review note', 'Reset note'],
};

void main() {
  for (final MapEntry(key: look, value: (wrap, parts)) in _looks.entries) {
    group(look, () {
      testArrowsHeard(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        lists: {
          for (final MapEntry(key: what, value: part) in parts.entries)
            // Ledger's is a list in a sheet, which Tab goes through.
            if (look != 'ledger' || what != 'a menu')
              what: (part, _rows[what]!),
        },
        typed: {
          // Expressive marks none as one types: the arrows go into its list.
          if (look != 'material_expressive') 'a combobox': 'l',
          if (parts.containsKey('a command palette')) 'a command palette': 're',
        },
      );
    });
  }
}
