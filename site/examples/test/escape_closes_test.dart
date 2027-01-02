// Escape closes what a button opens, in every look: a menu, a select, a popover, a
// date picker and a time picker, whether a finger, a mouse or a key opened them,
// and the button has the focus then. Material's and Cupertino's are Flutter's own.
//
// Not here: the date picker of `windows_95`, a field to type in that has the focus again.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/escape.dart';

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
import 'package:design_system_examples/components/date-picker/cyberdeck/set_due_date.dart'
    as cyberdeck_date_picker;
import 'package:design_system_examples/components/date-picker/fluent2/set_due_date.dart'
    as fluent2_date_picker;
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
import 'package:design_system_examples/components/date-picker/minimal/set_due_date.dart'
    as minimal_date_picker;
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
import 'package:design_system_examples/components/date-time-picker/ant/schedule_call.dart'
    as ant_date_time_picker;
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
import 'package:design_system_examples/components/date-time-picker/comic/schedule_call.dart'
    as comic_date_time_picker;
import 'package:design_system_examples/components/menu/comic/sort_files.dart'
    as comic_menu;
import 'package:design_system_examples/components/menu/cyberdeck/sort_files.dart'
    as cyberdeck_menu;
import 'package:design_system_examples/components/date-time-picker/fluent2/schedule_call.dart'
    as fluent2_date_time_picker;
import 'package:design_system_examples/components/menu/fluent2/sort_files.dart'
    as fluent2_menu;
import 'package:design_system_examples/components/date-time-picker/frosted/schedule_call.dart'
    as frosted_date_time_picker;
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
import 'package:design_system_examples/components/date-time-picker/neumorphism/schedule_call.dart'
    as neumorphism_date_time_picker;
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
import 'package:design_system_examples/components/date-range-picker/retro_desktop/book_dates.dart'
    as retro_desktop_date_range_picker;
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
import 'package:design_system_examples/components/popover/windows_95/read_sharing_details.dart'
    as windows_95_popover;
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
import 'package:design_system_examples/components/time-picker/ant/set_reminder.dart'
    as ant_time_picker;
import 'package:design_system_examples/components/time-picker/comic/set_reminder.dart'
    as comic_time_picker;
import 'package:design_system_examples/components/time-picker/fluent2/set_reminder.dart'
    as fluent2_time_picker;
import 'package:design_system_examples/components/time-picker/hyper/set_reminder.dart'
    as hyper_time_picker;
import 'package:design_system_examples/components/time-picker/keycap/set_reminder.dart'
    as keycap_time_picker;
import 'package:design_system_examples/components/time-picker/ledger/set_reminder.dart'
    as ledger_time_picker;
import 'package:design_system_examples/components/time-picker/minimal/set_reminder.dart'
    as minimal_time_picker;
import 'package:design_system_examples/components/time-picker/northern_lights/set_reminder.dart'
    as northern_lights_time_picker;
import 'package:design_system_examples/components/time-picker/nothing/set_reminder.dart'
    as nothing_time_picker;
import 'package:design_system_examples/components/time-picker/one_ui/set_reminder.dart'
    as one_ui_time_picker;
import 'package:design_system_examples/components/time-picker/retro_desktop/set_reminder.dart'
    as retro_desktop_time_picker;
import 'package:design_system_examples/components/time-picker/weui/set_reminder.dart'
    as weui_time_picker;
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
      'a select': ant_select.ChoosePaper.new,
      'a popover': ant_popover.ReadSharingDetails.new,
      'a date picker': ant_date_picker.SetDueDate.new,
      'a date and time picker': ant_date_time_picker.ScheduleCall.new,
      'a time picker': ant_time_picker.SetReminder.new,
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a menu': appliance_menu.SortFiles.new,
      'a select': appliance_select.ChoosePaper.new,
      'a popover': appliance_popover.ReadSharingDetails.new,
      'a date picker': appliance_date_picker.SetDueDate.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a menu': brutal_menu.SortFiles.new,
      'a select': brutal_select.ChoosePaper.new,
      'a popover': brutal_popover.ReadSharingDetails.new,
      'a date picker': brutal_date_picker.SetDueDate.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a menu': carbon_menu.SortFiles.new,
      'a select': carbon_select.ChoosePaper.new,
      'a popover': carbon_popover.ReadSharingDetails.new,
      'a date picker': carbon_date_picker.SetDueDate.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a menu': civic_menu.SortFiles.new,
      'a select': civic_select.ChoosePaper.new,
      'a popover': civic_popover.ReadSharingDetails.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a menu': clay_menu.SortFiles.new,
      'a select': clay_select.ChoosePaper.new,
      'a popover': clay_popover.ReadSharingDetails.new,
      'a date picker': clay_date_picker.SetDueDate.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'a menu': comic_menu.SortFiles.new,
      'a select': comic_select.ChoosePaper.new,
      'a date and time picker': comic_date_time_picker.ScheduleCall.new,
      'a popover': comic_popover.ReadSharingDetails.new,
      'a time picker': comic_time_picker.SetReminder.new,
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a menu': cyberdeck_menu.SortFiles.new,
      'a select': cyberdeck_select.ChoosePaper.new,
      'a popover': cyberdeck_popover.ReadSharingDetails.new,
      'a date picker': cyberdeck_date_picker.SetDueDate.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a menu': fluent2_menu.SortFiles.new,
      'a select': fluent2_select.ChoosePaper.new,
      'a popover': fluent2_popover.ReadSharingDetails.new,
      'a date picker': fluent2_date_picker.SetDueDate.new,
      'a date and time picker': fluent2_date_time_picker.ScheduleCall.new,
      'a time picker': fluent2_time_picker.SetReminder.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a menu': frosted_menu.SortFiles.new,
      'a select': frosted_select.ChoosePaper.new,
      'a date and time picker': frosted_date_time_picker.ScheduleCall.new,
      'a popover': frosted_popover.ReadSharingDetails.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a menu': gloss_menu.SortFiles.new,
      'a select': gloss_select.ChoosePaper.new,
      'a popover': gloss_popover.ReadSharingDetails.new,
      'a date picker': gloss_date_picker.SetDueDate.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a menu': hologram_menu.SortFiles.new,
      'a select': hologram_select.ChoosePaper.new,
      'a popover': hologram_popover.ReadSharingDetails.new,
      'a date picker': hologram_date_picker.SetDueDate.new,
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a menu': hyper_menu.SortFiles.new,
      'a select': hyper_select.ChoosePaper.new,
      'a popover': hyper_popover.ReadSharingDetails.new,
      'a date picker': hyper_date_picker.SetDueDate.new,
      'a time picker': hyper_time_picker.SetReminder.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a menu': keycap_menu.SortFiles.new,
      'a select': keycap_select.ChoosePaper.new,
      'a popover': keycap_popover.ReadSharingDetails.new,
      'a date picker': keycap_date_picker.SetDueDate.new,
      'a time picker': keycap_time_picker.SetReminder.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a menu': lacquer_menu.SortFiles.new,
      'a select': lacquer_select.ChoosePaper.new,
      'a popover': lacquer_popover.ReadSharingDetails.new,
      'a date picker': lacquer_date_picker.SetDueDate.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a menu': ledger_menu.SortFiles.new,
      'a select': ledger_select.ChoosePaper.new,
      'a popover': ledger_popover.ReadSharingDetails.new,
      'a date picker': ledger_date_picker.SetDueDate.new,
      'a time picker': ledger_time_picker.SetReminder.new,
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a menu': material_expressive_menu.SortFiles.new,
      'a select': material_expressive_select.ChoosePaper.new,
      'a popover': material_expressive_popover.ReadSharingDetails.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a menu': minimal_menu.SortFiles.new,
      'a select': minimal_select.ChoosePaper.new,
      'a popover': minimal_popover.ReadSharingDetails.new,
      'a date picker': minimal_date_picker.SetDueDate.new,
      'a time picker': minimal_time_picker.SetReminder.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a menu': neumorphism_menu.SortFiles.new,
      'a select': neumorphism_select.ChoosePaper.new,
      'a date and time picker': neumorphism_date_time_picker.ScheduleCall.new,
      'a popover': neumorphism_popover.ReadSharingDetails.new,
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a menu': northern_lights_menu.SortFiles.new,
      'a select': northern_lights_select.ChoosePaper.new,
      'a popover': northern_lights_popover.ReadSharingDetails.new,
      'a date picker': northern_lights_date_picker.SetDueDate.new,
      'a time picker': northern_lights_time_picker.SetReminder.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a menu': nothing_menu.SortFiles.new,
      'a select': nothing_select.ChoosePaper.new,
      'a popover': nothing_popover.ReadSharingDetails.new,
      'a date picker': nothing_date_picker.SetDueDate.new,
      'a time picker': nothing_time_picker.SetReminder.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a menu': one_ui_menu.SortFiles.new,
      'a select': one_ui_select.ChoosePaper.new,
      'a popover': one_ui_popover.ReadSharingDetails.new,
      'a date picker': one_ui_date_picker.SetDueDate.new,
      'a time picker': one_ui_time_picker.SetReminder.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a menu': pixel_art_menu.SortFiles.new,
      'a select': pixel_art_select.ChoosePaper.new,
      'a popover': pixel_art_popover.ReadSharingDetails.new,
      'a date picker': pixel_art_date_picker.SetDueDate.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a menu': polariscope_menu.SortFiles.new,
      'a select': polariscope_select.ChoosePaper.new,
      'a popover': polariscope_popover.ReadSharingDetails.new,
      'a date picker': polariscope_date_picker.SetDueDate.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a menu': retro_desktop_menu.SortFiles.new,
      'a select': retro_desktop_select.ChoosePaper.new,
      'a date range picker': retro_desktop_date_range_picker.BookDates.new,
      'a popover': retro_desktop_popover.ReadSharingDetails.new,
      'a time picker': retro_desktop_time_picker.SetReminder.new,
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a menu': sketch_menu.SortFiles.new,
      'a select': sketch_select.ChoosePaper.new,
      'a popover': sketch_popover.ReadSharingDetails.new,
      'a date picker': sketch_date_picker.SetDueDate.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a menu': spectrum_menu.SortFiles.new,
      'a select': spectrum_select.ChoosePaper.new,
      'a popover': spectrum_popover.ReadSharingDetails.new,
      'a date picker': spectrum_date_picker.SetDueDate.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a menu': mac_os_9_menu.SortFiles.new,
      'a select': mac_os_9_select.ChoosePaper.new,
      'a popover': mac_os_9_popover.ReadSharingDetails.new,
      'a date picker': mac_os_9_date_picker.SetDueDate.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a menu': streamline_menu.SortFiles.new,
      'a select': streamline_select.ChoosePaper.new,
      'a popover': streamline_popover.ReadSharingDetails.new,
      'a date picker': streamline_date_picker.SetDueDate.new,
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'a menu': studio_menu.SortFiles.new,
      'a select': studio_select.ChoosePaper.new,
      'a popover': studio_popover.ReadSharingDetails.new,
      'a date picker': studio_date_picker.SetDueDate.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a menu': terminal_menu.SortFiles.new,
      'a select': terminal_select.ChoosePaper.new,
      'a popover': terminal_popover.ReadSharingDetails.new,
      'a date picker': terminal_date_picker.SetDueDate.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a menu': weui_menu.SortFiles.new,
      'a select': weui_select.ChoosePaper.new,
      'a popover': weui_popover.ReadSharingDetails.new,
      'a date picker': weui_date_picker.SetDueDate.new,
      'a time picker': weui_time_picker.SetReminder.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a menu': windows_95_menu.SortFiles.new,
      'a select': windows_95_select.ChoosePaper.new,
      'a popover': windows_95_popover.ReadSharingDetails.new,
    },
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, parts)) in _looks.entries) {
    group(look, () {
      testEscapeCloses(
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
