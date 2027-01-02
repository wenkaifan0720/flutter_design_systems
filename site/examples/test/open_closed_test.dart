// A button that opens something says whether it is open, in every look: a menu, a
// popover, a select, a split button, and a date or a time picker that opens in
// place. Those that open a dialog are left out, and so are the menus of Fluent 2,
// Frosted, Ledger and Neumorphism: a call from the app's own button opens them.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/open_closed.dart';
import 'package:design_system_examples/components/menu/ant/sort_files.dart'
    as ant_menu;
import 'package:design_system_examples/components/popover/ant/read_sharing_details.dart'
    as ant_popover;
import 'package:design_system_examples/components/menu/appliance/sort_files.dart'
    as appliance_menu;
import 'package:design_system_examples/components/popover/appliance/read_sharing_details.dart'
    as appliance_popover;
import 'package:design_system_examples/components/menu/brutal/sort_files.dart'
    as brutal_menu;
import 'package:design_system_examples/components/popover/brutal/read_sharing_details.dart'
    as brutal_popover;
import 'package:design_system_examples/components/menu/carbon/sort_files.dart'
    as carbon_menu;
import 'package:design_system_examples/components/popover/carbon/read_sharing_details.dart'
    as carbon_popover;
import 'package:design_system_examples/components/menu/civic/sort_files.dart'
    as civic_menu;
import 'package:design_system_examples/components/popover/civic/read_sharing_details.dart'
    as civic_popover;
import 'package:design_system_examples/components/menu/clay/sort_files.dart'
    as clay_menu;
import 'package:design_system_examples/components/popover/clay/read_sharing_details.dart'
    as clay_popover;
import 'package:design_system_examples/components/menu/comic/sort_files.dart'
    as comic_menu;
import 'package:design_system_examples/components/popover/comic/read_sharing_details.dart'
    as comic_popover;
import 'package:design_system_examples/components/menu/cyberdeck/sort_files.dart'
    as cyberdeck_menu;
import 'package:design_system_examples/components/popover/cyberdeck/read_sharing_details.dart'
    as cyberdeck_popover;
import 'package:design_system_examples/components/popover/fluent2/read_sharing_details.dart'
    as fluent2_popover;
import 'package:design_system_examples/components/popover/frosted/read_sharing_details.dart'
    as frosted_popover;
import 'package:design_system_examples/components/menu/gloss/sort_files.dart'
    as gloss_menu;
import 'package:design_system_examples/components/popover/gloss/read_sharing_details.dart'
    as gloss_popover;
import 'package:design_system_examples/components/menu/hologram/sort_files.dart'
    as hologram_menu;
import 'package:design_system_examples/components/popover/hologram/read_sharing_details.dart'
    as hologram_popover;
import 'package:design_system_examples/components/menu/hyper/sort_files.dart'
    as hyper_menu;
import 'package:design_system_examples/components/popover/hyper/read_sharing_details.dart'
    as hyper_popover;
import 'package:design_system_examples/components/menu/keycap/sort_files.dart'
    as keycap_menu;
import 'package:design_system_examples/components/popover/keycap/read_sharing_details.dart'
    as keycap_popover;
import 'package:design_system_examples/components/menu/lacquer/sort_files.dart'
    as lacquer_menu;
import 'package:design_system_examples/components/popover/lacquer/read_sharing_details.dart'
    as lacquer_popover;
import 'package:design_system_examples/components/popover/ledger/read_sharing_details.dart'
    as ledger_popover;
import 'package:design_system_examples/components/menu/material_expressive/sort_files.dart'
    as material_expressive_menu;
import 'package:design_system_examples/components/popover/material_expressive/read_sharing_details.dart'
    as material_expressive_popover;
import 'package:design_system_examples/components/menu/minimal/sort_files.dart'
    as minimal_menu;
import 'package:design_system_examples/components/popover/minimal/read_sharing_details.dart'
    as minimal_popover;
import 'package:design_system_examples/components/popover/neumorphism/read_sharing_details.dart'
    as neumorphism_popover;
import 'package:design_system_examples/components/menu/northern_lights/sort_files.dart'
    as northern_lights_menu;
import 'package:design_system_examples/components/popover/northern_lights/read_sharing_details.dart'
    as northern_lights_popover;
import 'package:design_system_examples/components/menu/nothing/sort_files.dart'
    as nothing_menu;
import 'package:design_system_examples/components/popover/nothing/read_sharing_details.dart'
    as nothing_popover;
import 'package:design_system_examples/components/menu/one_ui/sort_files.dart'
    as one_ui_menu;
import 'package:design_system_examples/components/popover/one_ui/read_sharing_details.dart'
    as one_ui_popover;
import 'package:design_system_examples/components/menu/pixel_art/sort_files.dart'
    as pixel_art_menu;
import 'package:design_system_examples/components/popover/pixel_art/read_sharing_details.dart'
    as pixel_art_popover;
import 'package:design_system_examples/components/menu/polariscope/sort_files.dart'
    as polariscope_menu;
import 'package:design_system_examples/components/popover/polariscope/read_sharing_details.dart'
    as polariscope_popover;
import 'package:design_system_examples/components/menu/retro_desktop/sort_files.dart'
    as retro_desktop_menu;
import 'package:design_system_examples/components/popover/retro_desktop/read_sharing_details.dart'
    as retro_desktop_popover;
import 'package:design_system_examples/components/menu/sketch/sort_files.dart'
    as sketch_menu;
import 'package:design_system_examples/components/popover/sketch/read_sharing_details.dart'
    as sketch_popover;
import 'package:design_system_examples/components/menu/spectrum/sort_files.dart'
    as spectrum_menu;
import 'package:design_system_examples/components/menu/mac_os_9/sort_files.dart'
    as mac_os_9_menu;
import 'package:design_system_examples/components/popover/spectrum/read_sharing_details.dart'
    as spectrum_popover;
import 'package:design_system_examples/components/popover/mac_os_9/read_sharing_details.dart'
    as mac_os_9_popover;
import 'package:design_system_examples/components/menu/streamline/sort_files.dart'
    as streamline_menu;
import 'package:design_system_examples/components/popover/streamline/read_sharing_details.dart'
    as streamline_popover;
import 'package:design_system_examples/components/menu/studio/sort_files.dart'
    as studio_menu;
import 'package:design_system_examples/components/popover/studio/read_sharing_details.dart'
    as studio_popover;
import 'package:design_system_examples/components/menu/terminal/sort_files.dart'
    as terminal_menu;
import 'package:design_system_examples/components/popover/terminal/read_sharing_details.dart'
    as terminal_popover;
import 'package:design_system_examples/components/menu/weui/sort_files.dart'
    as weui_menu;
import 'package:design_system_examples/components/menu/windows_95/sort_files.dart'
    as windows_95_menu;
import 'package:design_system_examples/components/popover/weui/read_sharing_details.dart'
    as weui_popover;
import 'package:design_system_examples/components/popover/windows_95/read_sharing_details.dart'
    as windows_95_popover;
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
import 'package:design_system_examples/components/date-picker/windows_95/set_due_date.dart'
    as windows_95_date_picker;
import 'package:design_system_examples/components/date-range-picker/ant/book_dates.dart'
    as ant_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/appliance/book_dates.dart'
    as appliance_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/brutal/book_dates.dart'
    as brutal_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/carbon/book_dates.dart'
    as carbon_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/civic/book_dates.dart'
    as civic_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/clay/book_dates.dart'
    as clay_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/cyberdeck/book_dates.dart'
    as cyberdeck_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/gloss/book_dates.dart'
    as gloss_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/hologram/book_dates.dart'
    as hologram_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/hyper/book_dates.dart'
    as hyper_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/keycap/book_dates.dart'
    as keycap_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/lacquer/book_dates.dart'
    as lacquer_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/ledger/book_dates.dart'
    as ledger_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/minimal/book_dates.dart'
    as minimal_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/northern_lights/book_dates.dart'
    as northern_lights_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/nothing/book_dates.dart'
    as nothing_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/one_ui/book_dates.dart'
    as one_ui_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/pixel_art/book_dates.dart'
    as pixel_art_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/polariscope/book_dates.dart'
    as polariscope_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/sketch/book_dates.dart'
    as sketch_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/spectrum/book_dates.dart'
    as spectrum_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/mac_os_9/book_dates.dart'
    as mac_os_9_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/streamline/book_dates.dart'
    as streamline_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/studio/book_dates.dart'
    as studio_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/terminal/book_dates.dart'
    as terminal_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/weui/book_dates.dart'
    as weui_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/windows_95/book_dates.dart'
    as windows_95_date_range_picker;
import 'package:design_system_examples/components/date-time-picker/ant/schedule_call.dart'
    as ant_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/appliance/schedule_call.dart'
    as appliance_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/brutal/schedule_call.dart'
    as brutal_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/carbon/schedule_call.dart'
    as carbon_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/civic/schedule_call.dart'
    as civic_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/clay/schedule_call.dart'
    as clay_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/cyberdeck/schedule_call.dart'
    as cyberdeck_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/fluent2/schedule_call.dart'
    as fluent2_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/gloss/schedule_call.dart'
    as gloss_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/hologram/schedule_call.dart'
    as hologram_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/hyper/schedule_call.dart'
    as hyper_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/keycap/schedule_call.dart'
    as keycap_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/lacquer/schedule_call.dart'
    as lacquer_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/minimal/schedule_call.dart'
    as minimal_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/northern_lights/schedule_call.dart'
    as northern_lights_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/nothing/schedule_call.dart'
    as nothing_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/one_ui/schedule_call.dart'
    as one_ui_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/pixel_art/schedule_call.dart'
    as pixel_art_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/polariscope/schedule_call.dart'
    as polariscope_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/sketch/schedule_call.dart'
    as sketch_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/spectrum/schedule_call.dart'
    as spectrum_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/mac_os_9/schedule_call.dart'
    as mac_os_9_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/streamline/schedule_call.dart'
    as streamline_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/studio/schedule_call.dart'
    as studio_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/terminal/schedule_call.dart'
    as terminal_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/weui/schedule_call.dart'
    as weui_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/windows_95/schedule_call.dart'
    as windows_95_date_time_picker;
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
import 'package:design_system_examples/components/split-button/windows_95/save_options.dart'
    as windows_95_split_button;
import 'package:design_system_examples/components/time-picker/ant/set_reminder.dart'
    as ant_time_picker;
import 'package:design_system_examples/components/time-picker/comic/set_reminder.dart'
    as comic_time_picker;
import 'package:design_system_examples/components/time-picker/fluent2/set_reminder.dart'
    as fluent2_time_picker;
import 'package:design_system_examples/components/time-picker/keycap/set_reminder.dart'
    as keycap_time_picker;
import 'package:design_system_examples/components/time-picker/minimal/set_reminder.dart'
    as minimal_time_picker;
import 'package:design_system_examples/components/toolbar/fluent2/format_note.dart'
    as fluent2_toolbar;
import 'package:design_system_examples/components/toolbar/streamline/format_note.dart'
    as streamline_toolbar;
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

typedef _Wrap = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

// The parts of each, and the names of those that open something only on a phone and
// only in a window.
final Map<
  String,
  (_Wrap, Map<String, ValueGetter<Widget>>, Set<String>, Set<String>)
>
_looks = {
  'ant': (
    ant.wrapLook,
    {
      'a menu': ant_menu.SortFiles.new,
      'a popover': ant_popover.ReadSharingDetails.new,
      'a select': ant_select.ChoosePaper.new,
      'a date picker': ant_date_picker.SetDueDate.new,
      'a date range picker': ant_date_range_picker.BookDates.new,
      'a time picker': ant_time_picker.SetReminder.new,
      'a date and time picker': ant_date_time_picker.ScheduleCall.new,
      'a split button': ant_split_button.SaveOptions.new,
    },
    {},
    {
      'a date picker',
      'a date range picker',
      'a time picker',
      'a date and time picker',
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a menu': appliance_menu.SortFiles.new,
      'a popover': appliance_popover.ReadSharingDetails.new,
      'a select': appliance_select.ChoosePaper.new,
      'a date picker': appliance_date_picker.SetDueDate.new,
      'a date range picker': appliance_date_range_picker.BookDates.new,
      'a date and time picker': appliance_date_time_picker.ScheduleCall.new,
      'a split button': appliance_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a menu': brutal_menu.SortFiles.new,
      'a popover': brutal_popover.ReadSharingDetails.new,
      'a select': brutal_select.ChoosePaper.new,
      'a date picker': brutal_date_picker.SetDueDate.new,
      'a date range picker': brutal_date_range_picker.BookDates.new,
      'a date and time picker': brutal_date_time_picker.ScheduleCall.new,
      'a split button': brutal_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a menu': carbon_menu.SortFiles.new,
      'a popover': carbon_popover.ReadSharingDetails.new,
      'a select': carbon_select.ChoosePaper.new,
      'a date picker': carbon_date_picker.SetDueDate.new,
      'a date range picker': carbon_date_range_picker.BookDates.new,
      'a date and time picker': carbon_date_time_picker.ScheduleCall.new,
      'a split button': carbon_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'civic': (
    civic.wrapLook,
    {
      'a menu': civic_menu.SortFiles.new,
      'a popover': civic_popover.ReadSharingDetails.new,
      'a select': civic_select.ChoosePaper.new,
      'a date range picker': civic_date_range_picker.BookDates.new,
      'a date and time picker': civic_date_time_picker.ScheduleCall.new,
      'a split button': civic_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'clay': (
    clay.wrapLook,
    {
      'a menu': clay_menu.SortFiles.new,
      'a popover': clay_popover.ReadSharingDetails.new,
      'a select': clay_select.ChoosePaper.new,
      'a date picker': clay_date_picker.SetDueDate.new,
      'a date range picker': clay_date_range_picker.BookDates.new,
      'a date and time picker': clay_date_time_picker.ScheduleCall.new,
      'a split button': clay_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'comic': (
    comic.wrapLook,
    {
      'a menu': comic_menu.SortFiles.new,
      'a popover': comic_popover.ReadSharingDetails.new,
      'a select': comic_select.ChoosePaper.new,
      'a time picker': comic_time_picker.SetReminder.new,
      'a split button': comic_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a menu': cyberdeck_menu.SortFiles.new,
      'a popover': cyberdeck_popover.ReadSharingDetails.new,
      'a select': cyberdeck_select.ChoosePaper.new,
      'a date picker': cyberdeck_date_picker.SetDueDate.new,
      'a date range picker': cyberdeck_date_range_picker.BookDates.new,
      'a date and time picker': cyberdeck_date_time_picker.ScheduleCall.new,
      'a split button': cyberdeck_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a popover': fluent2_popover.ReadSharingDetails.new,
      'a select': fluent2_select.ChoosePaper.new,
      'a date picker': fluent2_date_picker.SetDueDate.new,
      'a time picker': fluent2_time_picker.SetReminder.new,
      'a date and time picker': fluent2_date_time_picker.ScheduleCall.new,
      'a split button': fluent2_split_button.SaveOptions.new,
      'a toolbar': fluent2_toolbar.FormatNote.new,
    },
    {'a toolbar'},
    {},
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a popover': frosted_popover.ReadSharingDetails.new,
      'a select': frosted_select.ChoosePaper.new,
      'a split button': frosted_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a menu': gloss_menu.SortFiles.new,
      'a popover': gloss_popover.ReadSharingDetails.new,
      'a select': gloss_select.ChoosePaper.new,
      'a date picker': gloss_date_picker.SetDueDate.new,
      'a date range picker': gloss_date_range_picker.BookDates.new,
      'a date and time picker': gloss_date_time_picker.ScheduleCall.new,
      'a split button': gloss_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a menu': hologram_menu.SortFiles.new,
      'a popover': hologram_popover.ReadSharingDetails.new,
      'a select': hologram_select.ChoosePaper.new,
      'a date picker': hologram_date_picker.SetDueDate.new,
      'a date range picker': hologram_date_range_picker.BookDates.new,
      'a date and time picker': hologram_date_time_picker.ScheduleCall.new,
      'a split button': hologram_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a menu': hyper_menu.SortFiles.new,
      'a popover': hyper_popover.ReadSharingDetails.new,
      'a select': hyper_select.ChoosePaper.new,
      'a date picker': hyper_date_picker.SetDueDate.new,
      'a date range picker': hyper_date_range_picker.BookDates.new,
      'a date and time picker': hyper_date_time_picker.ScheduleCall.new,
      'a split button': hyper_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a menu': keycap_menu.SortFiles.new,
      'a popover': keycap_popover.ReadSharingDetails.new,
      'a select': keycap_select.ChoosePaper.new,
      'a date picker': keycap_date_picker.SetDueDate.new,
      'a date range picker': keycap_date_range_picker.BookDates.new,
      'a time picker': keycap_time_picker.SetReminder.new,
      'a date and time picker': keycap_date_time_picker.ScheduleCall.new,
      'a split button': keycap_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a menu': lacquer_menu.SortFiles.new,
      'a popover': lacquer_popover.ReadSharingDetails.new,
      'a select': lacquer_select.ChoosePaper.new,
      'a date picker': lacquer_date_picker.SetDueDate.new,
      'a date range picker': lacquer_date_range_picker.BookDates.new,
      'a date and time picker': lacquer_date_time_picker.ScheduleCall.new,
      'a split button': lacquer_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a popover': ledger_popover.ReadSharingDetails.new,
      'a select': ledger_select.ChoosePaper.new,
      'a date picker': ledger_date_picker.SetDueDate.new,
      'a date range picker': ledger_date_range_picker.BookDates.new,
      'a split button': ledger_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a menu': material_expressive_menu.SortFiles.new,
      'a popover': material_expressive_popover.ReadSharingDetails.new,
      'a split button': material_expressive_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a menu': minimal_menu.SortFiles.new,
      'a popover': minimal_popover.ReadSharingDetails.new,
      'a select': minimal_select.ChoosePaper.new,
      'a date picker': minimal_date_picker.SetDueDate.new,
      'a date range picker': minimal_date_range_picker.BookDates.new,
      'a time picker': minimal_time_picker.SetReminder.new,
      'a date and time picker': minimal_date_time_picker.ScheduleCall.new,
      'a split button': minimal_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a popover': neumorphism_popover.ReadSharingDetails.new,
      'a select': neumorphism_select.ChoosePaper.new,
      'a split button': neumorphism_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a menu': northern_lights_menu.SortFiles.new,
      'a popover': northern_lights_popover.ReadSharingDetails.new,
      'a select': northern_lights_select.ChoosePaper.new,
      'a date picker': northern_lights_date_picker.SetDueDate.new,
      'a date range picker': northern_lights_date_range_picker.BookDates.new,
      'a date and time picker':
          northern_lights_date_time_picker.ScheduleCall.new,
      'a split button': northern_lights_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a menu': nothing_menu.SortFiles.new,
      'a popover': nothing_popover.ReadSharingDetails.new,
      'a select': nothing_select.ChoosePaper.new,
      'a date picker': nothing_date_picker.SetDueDate.new,
      'a date range picker': nothing_date_range_picker.BookDates.new,
      'a date and time picker': nothing_date_time_picker.ScheduleCall.new,
      'a split button': nothing_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a menu': one_ui_menu.SortFiles.new,
      'a popover': one_ui_popover.ReadSharingDetails.new,
      'a select': one_ui_select.ChoosePaper.new,
      'a date picker': one_ui_date_picker.SetDueDate.new,
      'a date range picker': one_ui_date_range_picker.BookDates.new,
      'a date and time picker': one_ui_date_time_picker.ScheduleCall.new,
      'a split button': one_ui_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a menu': pixel_art_menu.SortFiles.new,
      'a popover': pixel_art_popover.ReadSharingDetails.new,
      'a select': pixel_art_select.ChoosePaper.new,
      'a date picker': pixel_art_date_picker.SetDueDate.new,
      'a date range picker': pixel_art_date_range_picker.BookDates.new,
      'a date and time picker': pixel_art_date_time_picker.ScheduleCall.new,
      'a split button': pixel_art_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a menu': polariscope_menu.SortFiles.new,
      'a popover': polariscope_popover.ReadSharingDetails.new,
      'a select': polariscope_select.ChoosePaper.new,
      'a date picker': polariscope_date_picker.SetDueDate.new,
      'a date range picker': polariscope_date_range_picker.BookDates.new,
      'a date and time picker': polariscope_date_time_picker.ScheduleCall.new,
      'a split button': polariscope_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a menu': retro_desktop_menu.SortFiles.new,
      'a popover': retro_desktop_popover.ReadSharingDetails.new,
      'a select': retro_desktop_select.ChoosePaper.new,
      'a split button': retro_desktop_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a menu': sketch_menu.SortFiles.new,
      'a popover': sketch_popover.ReadSharingDetails.new,
      'a select': sketch_select.ChoosePaper.new,
      'a date picker': sketch_date_picker.SetDueDate.new,
      'a date range picker': sketch_date_range_picker.BookDates.new,
      'a date and time picker': sketch_date_time_picker.ScheduleCall.new,
      'a split button': sketch_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a menu': spectrum_menu.SortFiles.new,
      'a popover': spectrum_popover.ReadSharingDetails.new,
      'a select': spectrum_select.ChoosePaper.new,
      'a date picker': spectrum_date_picker.SetDueDate.new,
      'a date range picker': spectrum_date_range_picker.BookDates.new,
      'a date and time picker': spectrum_date_time_picker.ScheduleCall.new,
      'a split button': spectrum_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a menu': mac_os_9_menu.SortFiles.new,
      'a popover': mac_os_9_popover.ReadSharingDetails.new,
      'a select': mac_os_9_select.ChoosePaper.new,
      'a date picker': mac_os_9_date_picker.SetDueDate.new,
      'a date range picker': mac_os_9_date_range_picker.BookDates.new,
      'a date and time picker': mac_os_9_date_time_picker.ScheduleCall.new,
      'a split button': mac_os_9_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a menu': streamline_menu.SortFiles.new,
      'a popover': streamline_popover.ReadSharingDetails.new,
      'a select': streamline_select.ChoosePaper.new,
      'a date picker': streamline_date_picker.SetDueDate.new,
      'a date range picker': streamline_date_range_picker.BookDates.new,
      'a date and time picker': streamline_date_time_picker.ScheduleCall.new,
      'a split button': streamline_split_button.SaveOptions.new,
      'a toolbar': streamline_toolbar.FormatNote.new,
    },
    {'a toolbar'},
    {},
  ),
  'studio': (
    studio.wrapLook,
    {
      'a menu': studio_menu.SortFiles.new,
      'a popover': studio_popover.ReadSharingDetails.new,
      'a select': studio_select.ChoosePaper.new,
      'a date picker': studio_date_picker.SetDueDate.new,
      'a date range picker': studio_date_range_picker.BookDates.new,
      'a date and time picker': studio_date_time_picker.ScheduleCall.new,
      'a split button': studio_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a menu': terminal_menu.SortFiles.new,
      'a popover': terminal_popover.ReadSharingDetails.new,
      'a select': terminal_select.ChoosePaper.new,
      'a date picker': terminal_date_picker.SetDueDate.new,
      'a date range picker': terminal_date_range_picker.BookDates.new,
      'a date and time picker': terminal_date_time_picker.ScheduleCall.new,
      'a split button': terminal_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'weui': (
    weui.wrapLook,
    {
      'a menu': weui_menu.SortFiles.new,
      'a popover': weui_popover.ReadSharingDetails.new,
      'a select': weui_select.ChoosePaper.new,
      'a date picker': weui_date_picker.SetDueDate.new,
      'a date range picker': weui_date_range_picker.BookDates.new,
      'a date and time picker': weui_date_time_picker.ScheduleCall.new,
      'a split button': weui_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a menu': windows_95_menu.SortFiles.new,
      'a popover': windows_95_popover.ReadSharingDetails.new,
      'a select': windows_95_select.ChoosePaper.new,
      'a date picker': windows_95_date_picker.SetDueDate.new,
      'a date range picker': windows_95_date_range_picker.BookDates.new,
      'a date and time picker': windows_95_date_time_picker.ScheduleCall.new,
      'a split button': windows_95_split_button.SaveOptions.new,
    },
    {},
    {},
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, parts, onPhones, inWindows))
      in _looks.entries) {
    group(look, () {
      testOpenAndClosed(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        parts: parts,
        onlyOnPhones: onPhones,
        onlyInWindows: inWindows,
      );
    });
  }
}
