// In every look, a menu, a list and a popover go as they came: with a movement if they came with one, and without standing
// still first. Material's and Cupertino's are Flutter's own.
//
// Not here: the date pickers of Civic and of Liquid Glass, whose fields to type in open nothing in a wide window. Nor
// the menus, lists and popovers of `windows_95`, which slide open and are gone at once, as on the computers it follows.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/closing.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/date-picker/ant/set_due_date.dart'
    as ant_date_picker;
import 'package:design_system_examples/components/date-picker/appliance/set_due_date.dart'
    as appliance_date_picker;
import 'package:design_system_examples/components/date-picker/brutal/set_due_date.dart'
    as brutal_date_picker;
import 'package:design_system_examples/components/date-picker/carbon/set_due_date.dart'
    as carbon_date_picker;
import 'package:design_system_examples/components/date-picker/clay/set_due_date.dart'
    as clay_date_picker;
import 'package:design_system_examples/components/date-picker/comic/set_due_date.dart'
    as comic_date_picker;
import 'package:design_system_examples/components/date-picker/cyberdeck/set_due_date.dart'
    as cyberdeck_date_picker;
import 'package:design_system_examples/components/date-picker/fluent2/set_due_date.dart'
    as fluent2_date_picker;
import 'package:design_system_examples/components/date-picker/frosted/set_due_date.dart'
    as frosted_date_picker;
import 'package:design_system_examples/components/date-picker/gloss/set_due_date.dart'
    as gloss_date_picker;
import 'package:design_system_examples/components/date-picker/hologram/set_due_date.dart'
    as hologram_date_picker;
import 'package:design_system_examples/components/date-picker/hyper/set_due_date.dart'
    as hyper_date_picker;
import 'package:design_system_examples/components/date-picker/keycap/set_due_date.dart'
    as keycap_date_picker;
import 'package:design_system_examples/components/date-picker/lacquer/set_due_date.dart'
    as lacquer_date_picker;
import 'package:design_system_examples/components/date-picker/ledger/set_due_date.dart'
    as ledger_date_picker;
import 'package:design_system_examples/components/date-picker/material_expressive/set_due_date.dart'
    as material_expressive_date_picker;
import 'package:design_system_examples/components/date-picker/minimal/set_due_date.dart'
    as minimal_date_picker;
import 'package:design_system_examples/components/date-picker/neumorphism/set_due_date.dart'
    as neumorphism_date_picker;
import 'package:design_system_examples/components/date-picker/northern_lights/set_due_date.dart'
    as northern_lights_date_picker;
import 'package:design_system_examples/components/date-picker/nothing/set_due_date.dart'
    as nothing_date_picker;
import 'package:design_system_examples/components/date-picker/one_ui/set_due_date.dart'
    as one_ui_date_picker;
import 'package:design_system_examples/components/date-picker/pixel_art/set_due_date.dart'
    as pixel_art_date_picker;
import 'package:design_system_examples/components/date-picker/polariscope/set_due_date.dart'
    as polariscope_date_picker;
import 'package:design_system_examples/components/date-picker/retro_desktop/set_due_date.dart'
    as retro_desktop_date_picker;
import 'package:design_system_examples/components/date-picker/sketch/set_due_date.dart'
    as sketch_date_picker;
import 'package:design_system_examples/components/date-picker/spectrum/set_due_date.dart'
    as spectrum_date_picker;
import 'package:design_system_examples/components/date-picker/mac_os_9/set_due_date.dart'
    as mac_os_9_date_picker;
import 'package:design_system_examples/components/date-picker/streamline/set_due_date.dart'
    as streamline_date_picker;
import 'package:design_system_examples/components/date-picker/studio/set_due_date.dart'
    as studio_date_picker;
import 'package:design_system_examples/components/date-picker/terminal/set_due_date.dart'
    as terminal_date_picker;
import 'package:design_system_examples/components/date-picker/weui/set_due_date.dart'
    as weui_date_picker;
import 'package:design_system_examples/components/date-picker/windows_95/set_due_date.dart'
    as windows_95_date_picker;
import 'package:design_system_examples/components/menu-bar/ant/edit_note.dart'
    as ant_menu_bar;
import 'package:design_system_examples/components/menu-bar/appliance/edit_note.dart'
    as appliance_menu_bar;
import 'package:design_system_examples/components/menu-bar/brutal/edit_note.dart'
    as brutal_menu_bar;
import 'package:design_system_examples/components/menu-bar/carbon/edit_note.dart'
    as carbon_menu_bar;
import 'package:design_system_examples/components/menu-bar/clay/edit_note.dart'
    as clay_menu_bar;
import 'package:design_system_examples/components/menu-bar/comic/edit_note.dart'
    as comic_menu_bar;
import 'package:design_system_examples/components/menu-bar/cyberdeck/edit_note.dart'
    as cyberdeck_menu_bar;
import 'package:design_system_examples/components/menu-bar/frosted/edit_note.dart'
    as frosted_menu_bar;
import 'package:design_system_examples/components/menu-bar/gloss/edit_note.dart'
    as gloss_menu_bar;
import 'package:design_system_examples/components/menu-bar/hologram/edit_note.dart'
    as hologram_menu_bar;
import 'package:design_system_examples/components/menu-bar/hyper/edit_note.dart'
    as hyper_menu_bar;
import 'package:design_system_examples/components/menu-bar/keycap/edit_note.dart'
    as keycap_menu_bar;
import 'package:design_system_examples/components/menu-bar/lacquer/edit_note.dart'
    as lacquer_menu_bar;
import 'package:design_system_examples/components/menu-bar/liquid_glass/edit_note.dart'
    as liquid_glass_menu_bar;
import 'package:design_system_examples/components/menu-bar/material_expressive/edit_note.dart'
    as material_expressive_menu_bar;
import 'package:design_system_examples/components/menu-bar/minimal/edit_note.dart'
    as minimal_menu_bar;
import 'package:design_system_examples/components/menu-bar/neumorphism/edit_note.dart'
    as neumorphism_menu_bar;
import 'package:design_system_examples/components/menu-bar/northern_lights/edit_note.dart'
    as northern_lights_menu_bar;
import 'package:design_system_examples/components/menu-bar/nothing/edit_note.dart'
    as nothing_menu_bar;
import 'package:design_system_examples/components/menu-bar/one_ui/edit_note.dart'
    as one_ui_menu_bar;
import 'package:design_system_examples/components/menu-bar/pixel_art/edit_note.dart'
    as pixel_art_menu_bar;
import 'package:design_system_examples/components/menu-bar/polariscope/edit_note.dart'
    as polariscope_menu_bar;
import 'package:design_system_examples/components/menu-bar/retro_desktop/edit_note.dart'
    as retro_desktop_menu_bar;
import 'package:design_system_examples/components/menu-bar/sketch/edit_note.dart'
    as sketch_menu_bar;
import 'package:design_system_examples/components/menu-bar/spectrum/edit_note.dart'
    as spectrum_menu_bar;
import 'package:design_system_examples/components/menu-bar/mac_os_9/edit_note.dart'
    as mac_os_9_menu_bar;
import 'package:design_system_examples/components/menu-bar/streamline/edit_note.dart'
    as streamline_menu_bar;
import 'package:design_system_examples/components/menu-bar/studio/edit_note.dart'
    as studio_menu_bar;
import 'package:design_system_examples/components/menu-bar/terminal/edit_note.dart'
    as terminal_menu_bar;
import 'package:design_system_examples/components/menu-bar/weui/edit_note.dart'
    as weui_menu_bar;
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
import 'package:design_system_examples/components/menu/liquid_glass/sort_files.dart'
    as liquid_glass_menu;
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
import 'package:design_system_examples/components/popover/ant/read_sharing_details.dart'
    as ant_popover;
import 'package:design_system_examples/components/popover/appliance/read_sharing_details.dart'
    as appliance_popover;
import 'package:design_system_examples/components/popover/brutal/read_sharing_details.dart'
    as brutal_popover;
import 'package:design_system_examples/components/popover/carbon/read_sharing_details.dart'
    as carbon_popover;
import 'package:design_system_examples/components/popover/civic/read_sharing_details.dart'
    as civic_popover;
import 'package:design_system_examples/components/popover/clay/read_sharing_details.dart'
    as clay_popover;
import 'package:design_system_examples/components/popover/comic/read_sharing_details.dart'
    as comic_popover;
import 'package:design_system_examples/components/popover/cyberdeck/read_sharing_details.dart'
    as cyberdeck_popover;
import 'package:design_system_examples/components/popover/fluent2/read_sharing_details.dart'
    as fluent2_popover;
import 'package:design_system_examples/components/popover/frosted/read_sharing_details.dart'
    as frosted_popover;
import 'package:design_system_examples/components/popover/gloss/read_sharing_details.dart'
    as gloss_popover;
import 'package:design_system_examples/components/popover/hologram/read_sharing_details.dart'
    as hologram_popover;
import 'package:design_system_examples/components/popover/hyper/read_sharing_details.dart'
    as hyper_popover;
import 'package:design_system_examples/components/popover/keycap/read_sharing_details.dart'
    as keycap_popover;
import 'package:design_system_examples/components/popover/lacquer/read_sharing_details.dart'
    as lacquer_popover;
import 'package:design_system_examples/components/popover/ledger/read_sharing_details.dart'
    as ledger_popover;
import 'package:design_system_examples/components/popover/liquid_glass/read_sharing_details.dart'
    as liquid_glass_popover;
import 'package:design_system_examples/components/popover/material_expressive/read_sharing_details.dart'
    as material_expressive_popover;
import 'package:design_system_examples/components/popover/minimal/read_sharing_details.dart'
    as minimal_popover;
import 'package:design_system_examples/components/popover/neumorphism/read_sharing_details.dart'
    as neumorphism_popover;
import 'package:design_system_examples/components/popover/northern_lights/read_sharing_details.dart'
    as northern_lights_popover;
import 'package:design_system_examples/components/popover/nothing/read_sharing_details.dart'
    as nothing_popover;
import 'package:design_system_examples/components/popover/one_ui/read_sharing_details.dart'
    as one_ui_popover;
import 'package:design_system_examples/components/popover/pixel_art/read_sharing_details.dart'
    as pixel_art_popover;
import 'package:design_system_examples/components/popover/polariscope/read_sharing_details.dart'
    as polariscope_popover;
import 'package:design_system_examples/components/popover/retro_desktop/read_sharing_details.dart'
    as retro_desktop_popover;
import 'package:design_system_examples/components/popover/sketch/read_sharing_details.dart'
    as sketch_popover;
import 'package:design_system_examples/components/popover/spectrum/read_sharing_details.dart'
    as spectrum_popover;
import 'package:design_system_examples/components/popover/mac_os_9/read_sharing_details.dart'
    as mac_os_9_popover;
import 'package:design_system_examples/components/popover/streamline/read_sharing_details.dart'
    as streamline_popover;
import 'package:design_system_examples/components/popover/studio/read_sharing_details.dart'
    as studio_popover;
import 'package:design_system_examples/components/popover/terminal/read_sharing_details.dart'
    as terminal_popover;
import 'package:design_system_examples/components/popover/weui/read_sharing_details.dart'
    as weui_popover;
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
import 'package:design_system_examples/components/select/liquid_glass/choose_paper.dart'
    as liquid_glass_select;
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
import 'package:design_system_examples/components/split-button/ant/save_options.dart'
    as ant_split_button;
import 'package:design_system_examples/components/split-button/appliance/save_options.dart'
    as appliance_split_button;
import 'package:design_system_examples/components/split-button/brutal/save_options.dart'
    as brutal_split_button;
import 'package:design_system_examples/components/split-button/carbon/save_options.dart'
    as carbon_split_button;
import 'package:design_system_examples/components/split-button/civic/save_options.dart'
    as civic_split_button;
import 'package:design_system_examples/components/split-button/clay/save_options.dart'
    as clay_split_button;
import 'package:design_system_examples/components/split-button/comic/save_options.dart'
    as comic_split_button;
import 'package:design_system_examples/components/split-button/cyberdeck/save_options.dart'
    as cyberdeck_split_button;
import 'package:design_system_examples/components/split-button/fluent2/save_options.dart'
    as fluent2_split_button;
import 'package:design_system_examples/components/split-button/frosted/save_options.dart'
    as frosted_split_button;
import 'package:design_system_examples/components/split-button/gloss/save_options.dart'
    as gloss_split_button;
import 'package:design_system_examples/components/split-button/hologram/save_options.dart'
    as hologram_split_button;
import 'package:design_system_examples/components/split-button/hyper/save_options.dart'
    as hyper_split_button;
import 'package:design_system_examples/components/split-button/keycap/save_options.dart'
    as keycap_split_button;
import 'package:design_system_examples/components/split-button/lacquer/save_options.dart'
    as lacquer_split_button;
import 'package:design_system_examples/components/split-button/ledger/save_options.dart'
    as ledger_split_button;
import 'package:design_system_examples/components/split-button/liquid_glass/save_options.dart'
    as liquid_glass_split_button;
import 'package:design_system_examples/components/split-button/material_expressive/save_options.dart'
    as material_expressive_split_button;
import 'package:design_system_examples/components/split-button/minimal/save_options.dart'
    as minimal_split_button;
import 'package:design_system_examples/components/split-button/neumorphism/save_options.dart'
    as neumorphism_split_button;
import 'package:design_system_examples/components/split-button/northern_lights/save_options.dart'
    as northern_lights_split_button;
import 'package:design_system_examples/components/split-button/nothing/save_options.dart'
    as nothing_split_button;
import 'package:design_system_examples/components/split-button/one_ui/save_options.dart'
    as one_ui_split_button;
import 'package:design_system_examples/components/split-button/pixel_art/save_options.dart'
    as pixel_art_split_button;
import 'package:design_system_examples/components/split-button/polariscope/save_options.dart'
    as polariscope_split_button;
import 'package:design_system_examples/components/split-button/retro_desktop/save_options.dart'
    as retro_desktop_split_button;
import 'package:design_system_examples/components/split-button/sketch/save_options.dart'
    as sketch_split_button;
import 'package:design_system_examples/components/split-button/spectrum/save_options.dart'
    as spectrum_split_button;
import 'package:design_system_examples/components/split-button/mac_os_9/save_options.dart'
    as mac_os_9_split_button;
import 'package:design_system_examples/components/split-button/streamline/save_options.dart'
    as streamline_split_button;
import 'package:design_system_examples/components/split-button/studio/save_options.dart'
    as studio_split_button;
import 'package:design_system_examples/components/split-button/terminal/save_options.dart'
    as terminal_split_button;
import 'package:design_system_examples/components/split-button/weui/save_options.dart'
    as weui_split_button;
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
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

final Map<String, (_Wrap, Map<String, ValueGetter<Widget>>)> _looks = {
  'ant': (
    ant.wrapLook,
    {
      'a menu': ant_menu.SortFiles.new,
      'a menu bar': ant_menu_bar.EditNote.new,
      'a split button': ant_split_button.SaveOptions.new,
      'a select': ant_select.ChoosePaper.new,
      'a popover': ant_popover.ReadSharingDetails.new,
      'a date picker': ant_date_picker.SetDueDate.new,
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a menu': appliance_menu.SortFiles.new,
      'a menu bar': appliance_menu_bar.EditNote.new,
      'a split button': appliance_split_button.SaveOptions.new,
      'a select': appliance_select.ChoosePaper.new,
      'a popover': appliance_popover.ReadSharingDetails.new,
      'a date picker': appliance_date_picker.SetDueDate.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a menu': brutal_menu.SortFiles.new,
      'a menu bar': brutal_menu_bar.EditNote.new,
      'a split button': brutal_split_button.SaveOptions.new,
      'a select': brutal_select.ChoosePaper.new,
      'a popover': brutal_popover.ReadSharingDetails.new,
      'a date picker': brutal_date_picker.SetDueDate.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a menu': carbon_menu.SortFiles.new,
      'a menu bar': carbon_menu_bar.EditNote.new,
      'a split button': carbon_split_button.SaveOptions.new,
      'a select': carbon_select.ChoosePaper.new,
      'a popover': carbon_popover.ReadSharingDetails.new,
      'a date picker': carbon_date_picker.SetDueDate.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a menu': civic_menu.SortFiles.new,
      'a split button': civic_split_button.SaveOptions.new,
      'a select': civic_select.ChoosePaper.new,
      'a popover': civic_popover.ReadSharingDetails.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a menu': clay_menu.SortFiles.new,
      'a menu bar': clay_menu_bar.EditNote.new,
      'a split button': clay_split_button.SaveOptions.new,
      'a select': clay_select.ChoosePaper.new,
      'a popover': clay_popover.ReadSharingDetails.new,
      'a date picker': clay_date_picker.SetDueDate.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'a menu': comic_menu.SortFiles.new,
      'a menu bar': comic_menu_bar.EditNote.new,
      'a split button': comic_split_button.SaveOptions.new,
      'a select': comic_select.ChoosePaper.new,
      'a popover': comic_popover.ReadSharingDetails.new,
      'a date picker': comic_date_picker.SetDueDate.new,
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a menu': cyberdeck_menu.SortFiles.new,
      'a menu bar': cyberdeck_menu_bar.EditNote.new,
      'a split button': cyberdeck_split_button.SaveOptions.new,
      'a select': cyberdeck_select.ChoosePaper.new,
      'a popover': cyberdeck_popover.ReadSharingDetails.new,
      'a date picker': cyberdeck_date_picker.SetDueDate.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a menu': fluent2_menu.SortFiles.new,
      'a split button': fluent2_split_button.SaveOptions.new,
      'a select': fluent2_select.ChoosePaper.new,
      'a popover': fluent2_popover.ReadSharingDetails.new,
      'a date picker': fluent2_date_picker.SetDueDate.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a menu': frosted_menu.SortFiles.new,
      'a menu bar': frosted_menu_bar.EditNote.new,
      'a split button': frosted_split_button.SaveOptions.new,
      'a select': frosted_select.ChoosePaper.new,
      'a popover': frosted_popover.ReadSharingDetails.new,
      'a date picker': frosted_date_picker.SetDueDate.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a menu': gloss_menu.SortFiles.new,
      'a menu bar': gloss_menu_bar.EditNote.new,
      'a split button': gloss_split_button.SaveOptions.new,
      'a select': gloss_select.ChoosePaper.new,
      'a popover': gloss_popover.ReadSharingDetails.new,
      'a date picker': gloss_date_picker.SetDueDate.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a menu': hologram_menu.SortFiles.new,
      'a menu bar': hologram_menu_bar.EditNote.new,
      'a split button': hologram_split_button.SaveOptions.new,
      'a select': hologram_select.ChoosePaper.new,
      'a popover': hologram_popover.ReadSharingDetails.new,
      'a date picker': hologram_date_picker.SetDueDate.new,
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a menu': hyper_menu.SortFiles.new,
      'a menu bar': hyper_menu_bar.EditNote.new,
      'a split button': hyper_split_button.SaveOptions.new,
      'a select': hyper_select.ChoosePaper.new,
      'a popover': hyper_popover.ReadSharingDetails.new,
      'a date picker': hyper_date_picker.SetDueDate.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a menu': keycap_menu.SortFiles.new,
      'a menu bar': keycap_menu_bar.EditNote.new,
      'a split button': keycap_split_button.SaveOptions.new,
      'a select': keycap_select.ChoosePaper.new,
      'a popover': keycap_popover.ReadSharingDetails.new,
      'a date picker': keycap_date_picker.SetDueDate.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a menu': lacquer_menu.SortFiles.new,
      'a menu bar': lacquer_menu_bar.EditNote.new,
      'a split button': lacquer_split_button.SaveOptions.new,
      'a select': lacquer_select.ChoosePaper.new,
      'a popover': lacquer_popover.ReadSharingDetails.new,
      'a date picker': lacquer_date_picker.SetDueDate.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a menu': ledger_menu.SortFiles.new,
      'a split button': ledger_split_button.SaveOptions.new,
      'a select': ledger_select.ChoosePaper.new,
      'a popover': ledger_popover.ReadSharingDetails.new,
      'a date picker': ledger_date_picker.SetDueDate.new,
    },
  ),
  'liquid_glass': (
    liquid_glass.wrapLook,
    {
      'a menu': liquid_glass_menu.SortFiles.new,
      'a menu bar': liquid_glass_menu_bar.EditNote.new,
      'a split button': liquid_glass_split_button.SaveOptions.new,
      'a select': liquid_glass_select.ChoosePaper.new,
      'a popover': liquid_glass_popover.ReadSharingDetails.new,
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a menu': material_expressive_menu.SortFiles.new,
      'a menu bar': material_expressive_menu_bar.EditNote.new,
      'a split button': material_expressive_split_button.SaveOptions.new,
      'a select': material_expressive_select.ChoosePaper.new,
      'a popover': material_expressive_popover.ReadSharingDetails.new,
      'a date picker': material_expressive_date_picker.SetDueDate.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a menu': minimal_menu.SortFiles.new,
      'a menu bar': minimal_menu_bar.EditNote.new,
      'a split button': minimal_split_button.SaveOptions.new,
      'a select': minimal_select.ChoosePaper.new,
      'a popover': minimal_popover.ReadSharingDetails.new,
      'a date picker': minimal_date_picker.SetDueDate.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a menu': neumorphism_menu.SortFiles.new,
      'a menu bar': neumorphism_menu_bar.EditNote.new,
      'a split button': neumorphism_split_button.SaveOptions.new,
      'a select': neumorphism_select.ChoosePaper.new,
      'a popover': neumorphism_popover.ReadSharingDetails.new,
      'a date picker': neumorphism_date_picker.SetDueDate.new,
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a menu': northern_lights_menu.SortFiles.new,
      'a menu bar': northern_lights_menu_bar.EditNote.new,
      'a split button': northern_lights_split_button.SaveOptions.new,
      'a select': northern_lights_select.ChoosePaper.new,
      'a popover': northern_lights_popover.ReadSharingDetails.new,
      'a date picker': northern_lights_date_picker.SetDueDate.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a menu': nothing_menu.SortFiles.new,
      'a menu bar': nothing_menu_bar.EditNote.new,
      'a split button': nothing_split_button.SaveOptions.new,
      'a select': nothing_select.ChoosePaper.new,
      'a popover': nothing_popover.ReadSharingDetails.new,
      'a date picker': nothing_date_picker.SetDueDate.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a menu': one_ui_menu.SortFiles.new,
      'a menu bar': one_ui_menu_bar.EditNote.new,
      'a split button': one_ui_split_button.SaveOptions.new,
      'a select': one_ui_select.ChoosePaper.new,
      'a popover': one_ui_popover.ReadSharingDetails.new,
      'a date picker': one_ui_date_picker.SetDueDate.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a menu': pixel_art_menu.SortFiles.new,
      'a menu bar': pixel_art_menu_bar.EditNote.new,
      'a split button': pixel_art_split_button.SaveOptions.new,
      'a select': pixel_art_select.ChoosePaper.new,
      'a popover': pixel_art_popover.ReadSharingDetails.new,
      'a date picker': pixel_art_date_picker.SetDueDate.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a menu': polariscope_menu.SortFiles.new,
      'a menu bar': polariscope_menu_bar.EditNote.new,
      'a split button': polariscope_split_button.SaveOptions.new,
      'a select': polariscope_select.ChoosePaper.new,
      'a popover': polariscope_popover.ReadSharingDetails.new,
      'a date picker': polariscope_date_picker.SetDueDate.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a menu': retro_desktop_menu.SortFiles.new,
      'a menu bar': retro_desktop_menu_bar.EditNote.new,
      'a split button': retro_desktop_split_button.SaveOptions.new,
      'a select': retro_desktop_select.ChoosePaper.new,
      'a popover': retro_desktop_popover.ReadSharingDetails.new,
      'a date picker': retro_desktop_date_picker.SetDueDate.new,
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a menu': sketch_menu.SortFiles.new,
      'a menu bar': sketch_menu_bar.EditNote.new,
      'a split button': sketch_split_button.SaveOptions.new,
      'a select': sketch_select.ChoosePaper.new,
      'a popover': sketch_popover.ReadSharingDetails.new,
      'a date picker': sketch_date_picker.SetDueDate.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a menu': spectrum_menu.SortFiles.new,
      'a menu bar': spectrum_menu_bar.EditNote.new,
      'a split button': spectrum_split_button.SaveOptions.new,
      'a select': spectrum_select.ChoosePaper.new,
      'a popover': spectrum_popover.ReadSharingDetails.new,
      'a date picker': spectrum_date_picker.SetDueDate.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a menu': mac_os_9_menu.SortFiles.new,
      'a menu bar': mac_os_9_menu_bar.EditNote.new,
      'a split button': mac_os_9_split_button.SaveOptions.new,
      'a select': mac_os_9_select.ChoosePaper.new,
      'a popover': mac_os_9_popover.ReadSharingDetails.new,
      'a date picker': mac_os_9_date_picker.SetDueDate.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a menu': streamline_menu.SortFiles.new,
      'a menu bar': streamline_menu_bar.EditNote.new,
      'a split button': streamline_split_button.SaveOptions.new,
      'a select': streamline_select.ChoosePaper.new,
      'a popover': streamline_popover.ReadSharingDetails.new,
      'a date picker': streamline_date_picker.SetDueDate.new,
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'a menu': studio_menu.SortFiles.new,
      'a menu bar': studio_menu_bar.EditNote.new,
      'a split button': studio_split_button.SaveOptions.new,
      'a select': studio_select.ChoosePaper.new,
      'a popover': studio_popover.ReadSharingDetails.new,
      'a date picker': studio_date_picker.SetDueDate.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a menu': terminal_menu.SortFiles.new,
      'a menu bar': terminal_menu_bar.EditNote.new,
      'a split button': terminal_split_button.SaveOptions.new,
      'a select': terminal_select.ChoosePaper.new,
      'a popover': terminal_popover.ReadSharingDetails.new,
      'a date picker': terminal_date_picker.SetDueDate.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a menu': weui_menu.SortFiles.new,
      'a menu bar': weui_menu_bar.EditNote.new,
      'a split button': weui_split_button.SaveOptions.new,
      'a select': weui_select.ChoosePaper.new,
      'a popover': weui_popover.ReadSharingDetails.new,
      'a date picker': weui_date_picker.SetDueDate.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {'a date picker': windows_95_date_picker.SetDueDate.new},
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, parts)) in _looks.entries) {
    group(look, () {
      testClosing(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        parts: parts,
      );
    });
  }
}
