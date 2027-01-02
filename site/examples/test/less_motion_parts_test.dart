// With less motion, in every look: a section of an accordion has its height at
// once, a slide to confirm that is let go half-way is back at its start, a switch
// and a segmented control take no longer than with motion, and a spinner or a
// skeleton that is on the screen stops as an iPhone's setting is switched on.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawSlideToConfirm;

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/components/accordion/ant/read_questions.dart'
    as ant_questions;
import 'package:design_system_examples/components/circular-progress/ant/sync_folder.dart'
    as ant_spinner;
import 'package:design_system_examples/components/skeleton/ant/load_file_details.dart'
    as ant_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/ant/pay_invoice.dart'
    as ant_slide;
import 'package:design_system_examples/components/switch/ant/set_reminders.dart'
    as ant_switch;
import 'package:design_system_examples/components/segmented-control/ant/choose_period.dart'
    as ant_segments;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/components/accordion/appliance/read_questions.dart'
    as appliance_questions;
import 'package:design_system_examples/components/circular-progress/appliance/sync_folder.dart'
    as appliance_spinner;
import 'package:design_system_examples/components/skeleton/appliance/load_file_details.dart'
    as appliance_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/appliance/pay_invoice.dart'
    as appliance_slide;
import 'package:design_system_examples/components/switch/appliance/set_reminders.dart'
    as appliance_switch;
import 'package:design_system_examples/components/segmented-control/appliance/choose_period.dart'
    as appliance_segments;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/components/accordion/brutal/read_questions.dart'
    as brutal_questions;
import 'package:design_system_examples/components/circular-progress/brutal/sync_folder.dart'
    as brutal_spinner;
import 'package:design_system_examples/components/skeleton/brutal/load_file_details.dart'
    as brutal_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/brutal/pay_invoice.dart'
    as brutal_slide;
import 'package:design_system_examples/components/switch/brutal/set_reminders.dart'
    as brutal_switch;
import 'package:design_system_examples/components/segmented-control/brutal/choose_period.dart'
    as brutal_segments;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/components/accordion/carbon/read_questions.dart'
    as carbon_questions;
import 'package:design_system_examples/components/circular-progress/carbon/sync_folder.dart'
    as carbon_spinner;
import 'package:design_system_examples/components/skeleton/carbon/load_file_details.dart'
    as carbon_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/carbon/pay_invoice.dart'
    as carbon_slide;
import 'package:design_system_examples/components/switch/carbon/set_reminders.dart'
    as carbon_switch;
import 'package:design_system_examples/components/segmented-control/carbon/choose_period.dart'
    as carbon_segments;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/components/accordion/civic/read_questions.dart'
    as civic_questions;
import 'package:design_system_examples/components/circular-progress/civic/sync_folder.dart'
    as civic_spinner;
import 'package:design_system_examples/components/skeleton/civic/load_file_details.dart'
    as civic_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/civic/pay_invoice.dart'
    as civic_slide;
import 'package:design_system_examples/components/switch/civic/set_reminders.dart'
    as civic_switch;
import 'package:design_system_examples/components/segmented-control/civic/choose_period.dart'
    as civic_segments;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/components/accordion/clay/read_questions.dart'
    as clay_questions;
import 'package:design_system_examples/components/circular-progress/clay/sync_folder.dart'
    as clay_spinner;
import 'package:design_system_examples/components/skeleton/clay/load_file_details.dart'
    as clay_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/clay/pay_invoice.dart'
    as clay_slide;
import 'package:design_system_examples/components/switch/clay/set_reminders.dart'
    as clay_switch;
import 'package:design_system_examples/components/segmented-control/clay/choose_period.dart'
    as clay_segments;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/accordion/comic/read_questions.dart'
    as comic_questions;
import 'package:design_system_examples/components/circular-progress/comic/sync_folder.dart'
    as comic_spinner;
import 'package:design_system_examples/components/skeleton/comic/load_file_details.dart'
    as comic_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/comic/pay_invoice.dart'
    as comic_slide;
import 'package:design_system_examples/components/switch/comic/set_reminders.dart'
    as comic_switch;
import 'package:design_system_examples/components/segmented-control/comic/choose_period.dart'
    as comic_segments;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/components/accordion/cyberdeck/read_questions.dart'
    as cyberdeck_questions;
import 'package:design_system_examples/components/circular-progress/cyberdeck/sync_folder.dart'
    as cyberdeck_spinner;
import 'package:design_system_examples/components/skeleton/cyberdeck/load_file_details.dart'
    as cyberdeck_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/cyberdeck/pay_invoice.dart'
    as cyberdeck_slide;
import 'package:design_system_examples/components/switch/cyberdeck/set_reminders.dart'
    as cyberdeck_switch;
import 'package:design_system_examples/components/segmented-control/cyberdeck/choose_period.dart'
    as cyberdeck_segments;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/components/accordion/fluent2/read_questions.dart'
    as fluent2_questions;
import 'package:design_system_examples/components/circular-progress/fluent2/sync_folder.dart'
    as fluent2_spinner;
import 'package:design_system_examples/components/skeleton/fluent2/load_file_details.dart'
    as fluent2_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/fluent2/pay_invoice.dart'
    as fluent2_slide;
import 'package:design_system_examples/components/switch/fluent2/set_reminders.dart'
    as fluent2_switch;
import 'package:design_system_examples/components/segmented-control/fluent2/choose_period.dart'
    as fluent2_segments;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/components/accordion/frosted/read_questions.dart'
    as frosted_questions;
import 'package:design_system_examples/components/circular-progress/frosted/sync_folder.dart'
    as frosted_spinner;
import 'package:design_system_examples/components/skeleton/frosted/load_file_details.dart'
    as frosted_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/frosted/pay_invoice.dart'
    as frosted_slide;
import 'package:design_system_examples/components/switch/frosted/set_reminders.dart'
    as frosted_switch;
import 'package:design_system_examples/components/segmented-control/frosted/choose_period.dart'
    as frosted_segments;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/components/accordion/gloss/read_questions.dart'
    as gloss_questions;
import 'package:design_system_examples/components/circular-progress/gloss/sync_folder.dart'
    as gloss_spinner;
import 'package:design_system_examples/components/skeleton/gloss/load_file_details.dart'
    as gloss_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/gloss/pay_invoice.dart'
    as gloss_slide;
import 'package:design_system_examples/components/switch/gloss/set_reminders.dart'
    as gloss_switch;
import 'package:design_system_examples/components/segmented-control/gloss/choose_period.dart'
    as gloss_segments;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/components/accordion/hologram/read_questions.dart'
    as hologram_questions;
import 'package:design_system_examples/components/circular-progress/hologram/sync_folder.dart'
    as hologram_spinner;
import 'package:design_system_examples/components/skeleton/hologram/load_file_details.dart'
    as hologram_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/hologram/pay_invoice.dart'
    as hologram_slide;
import 'package:design_system_examples/components/switch/hologram/set_reminders.dart'
    as hologram_switch;
import 'package:design_system_examples/components/segmented-control/hologram/choose_period.dart'
    as hologram_segments;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/components/accordion/hyper/read_questions.dart'
    as hyper_questions;
import 'package:design_system_examples/components/circular-progress/hyper/sync_folder.dart'
    as hyper_spinner;
import 'package:design_system_examples/components/skeleton/hyper/load_file_details.dart'
    as hyper_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/hyper/pay_invoice.dart'
    as hyper_slide;
import 'package:design_system_examples/components/switch/hyper/set_reminders.dart'
    as hyper_switch;
import 'package:design_system_examples/components/segmented-control/hyper/choose_period.dart'
    as hyper_segments;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/components/accordion/keycap/read_questions.dart'
    as keycap_questions;
import 'package:design_system_examples/components/circular-progress/keycap/sync_folder.dart'
    as keycap_spinner;
import 'package:design_system_examples/components/skeleton/keycap/load_file_details.dart'
    as keycap_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/keycap/pay_invoice.dart'
    as keycap_slide;
import 'package:design_system_examples/components/switch/keycap/set_reminders.dart'
    as keycap_switch;
import 'package:design_system_examples/components/segmented-control/keycap/choose_period.dart'
    as keycap_segments;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/components/accordion/lacquer/read_questions.dart'
    as lacquer_questions;
import 'package:design_system_examples/components/circular-progress/lacquer/sync_folder.dart'
    as lacquer_spinner;
import 'package:design_system_examples/components/skeleton/lacquer/load_file_details.dart'
    as lacquer_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/lacquer/pay_invoice.dart'
    as lacquer_slide;
import 'package:design_system_examples/components/switch/lacquer/set_reminders.dart'
    as lacquer_switch;
import 'package:design_system_examples/components/segmented-control/lacquer/choose_period.dart'
    as lacquer_segments;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
import 'package:design_system_examples/components/accordion/ledger/read_questions.dart'
    as ledger_questions;
import 'package:design_system_examples/components/circular-progress/ledger/sync_folder.dart'
    as ledger_spinner;
import 'package:design_system_examples/components/skeleton/ledger/load_file_details.dart'
    as ledger_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/ledger/pay_invoice.dart'
    as ledger_slide;
import 'package:design_system_examples/components/switch/ledger/set_reminders.dart'
    as ledger_switch;
import 'package:design_system_examples/components/segmented-control/ledger/choose_period.dart'
    as ledger_segments;
import 'package:design_system_examples/liquid_glass/theme.dart' as liquid_glass;
import 'package:design_system_examples/components/accordion/liquid_glass/read_questions.dart'
    as liquid_glass_questions;
import 'package:design_system_examples/components/circular-progress/liquid_glass/sync_folder.dart'
    as liquid_glass_spinner;
import 'package:design_system_examples/components/skeleton/liquid_glass/load_file_details.dart'
    as liquid_glass_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/liquid_glass/pay_invoice.dart'
    as liquid_glass_slide;
import 'package:design_system_examples/components/switch/liquid_glass/set_reminders.dart'
    as liquid_glass_switch;
import 'package:design_system_examples/components/segmented-control/liquid_glass/choose_period.dart'
    as liquid_glass_segments;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive;
import 'package:design_system_examples/components/accordion/material_expressive/read_questions.dart'
    as material_expressive_questions;
import 'package:design_system_examples/components/circular-progress/material_expressive/sync_folder.dart'
    as material_expressive_spinner;
import 'package:design_system_examples/components/skeleton/material_expressive/load_file_details.dart'
    as material_expressive_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/material_expressive/pay_invoice.dart'
    as material_expressive_slide;
import 'package:design_system_examples/components/switch/material_expressive/set_reminders.dart'
    as material_expressive_switch;
import 'package:design_system_examples/components/segmented-control/material_expressive/choose_period.dart'
    as material_expressive_segments;
import 'package:design_system_examples/minimal/theme.dart' as minimal;
import 'package:design_system_examples/components/accordion/minimal/read_questions.dart'
    as minimal_questions;
import 'package:design_system_examples/components/circular-progress/minimal/sync_folder.dart'
    as minimal_spinner;
import 'package:design_system_examples/components/skeleton/minimal/load_file_details.dart'
    as minimal_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/minimal/pay_invoice.dart'
    as minimal_slide;
import 'package:design_system_examples/components/switch/minimal/set_reminders.dart'
    as minimal_switch;
import 'package:design_system_examples/components/segmented-control/minimal/choose_period.dart'
    as minimal_segments;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/components/accordion/neumorphism/read_questions.dart'
    as neumorphism_questions;
import 'package:design_system_examples/components/circular-progress/neumorphism/sync_folder.dart'
    as neumorphism_spinner;
import 'package:design_system_examples/components/skeleton/neumorphism/load_file_details.dart'
    as neumorphism_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/neumorphism/pay_invoice.dart'
    as neumorphism_slide;
import 'package:design_system_examples/components/switch/neumorphism/set_reminders.dart'
    as neumorphism_switch;
import 'package:design_system_examples/components/segmented-control/neumorphism/choose_period.dart'
    as neumorphism_segments;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights;
import 'package:design_system_examples/components/accordion/northern_lights/read_questions.dart'
    as northern_lights_questions;
import 'package:design_system_examples/components/circular-progress/northern_lights/sync_folder.dart'
    as northern_lights_spinner;
import 'package:design_system_examples/components/skeleton/northern_lights/load_file_details.dart'
    as northern_lights_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/northern_lights/pay_invoice.dart'
    as northern_lights_slide;
import 'package:design_system_examples/components/switch/northern_lights/set_reminders.dart'
    as northern_lights_switch;
import 'package:design_system_examples/components/segmented-control/northern_lights/choose_period.dart'
    as northern_lights_segments;
import 'package:design_system_examples/nothing/theme.dart' as nothing;
import 'package:design_system_examples/components/accordion/nothing/read_questions.dart'
    as nothing_questions;
import 'package:design_system_examples/components/circular-progress/nothing/sync_folder.dart'
    as nothing_spinner;
import 'package:design_system_examples/components/skeleton/nothing/load_file_details.dart'
    as nothing_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/nothing/pay_invoice.dart'
    as nothing_slide;
import 'package:design_system_examples/components/switch/nothing/set_reminders.dart'
    as nothing_switch;
import 'package:design_system_examples/components/segmented-control/nothing/choose_period.dart'
    as nothing_segments;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui;
import 'package:design_system_examples/components/accordion/one_ui/read_questions.dart'
    as one_ui_questions;
import 'package:design_system_examples/components/circular-progress/one_ui/sync_folder.dart'
    as one_ui_spinner;
import 'package:design_system_examples/components/skeleton/one_ui/load_file_details.dart'
    as one_ui_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/one_ui/pay_invoice.dart'
    as one_ui_slide;
import 'package:design_system_examples/components/switch/one_ui/set_reminders.dart'
    as one_ui_switch;
import 'package:design_system_examples/components/segmented-control/one_ui/choose_period.dart'
    as one_ui_segments;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art;
import 'package:design_system_examples/components/accordion/pixel_art/read_questions.dart'
    as pixel_art_questions;
import 'package:design_system_examples/components/circular-progress/pixel_art/sync_folder.dart'
    as pixel_art_spinner;
import 'package:design_system_examples/components/skeleton/pixel_art/load_file_details.dart'
    as pixel_art_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/pixel_art/pay_invoice.dart'
    as pixel_art_slide;
import 'package:design_system_examples/components/switch/pixel_art/set_reminders.dart'
    as pixel_art_switch;
import 'package:design_system_examples/components/segmented-control/pixel_art/choose_period.dart'
    as pixel_art_segments;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/components/accordion/polariscope/read_questions.dart'
    as polariscope_questions;
import 'package:design_system_examples/components/circular-progress/polariscope/sync_folder.dart'
    as polariscope_spinner;
import 'package:design_system_examples/components/skeleton/polariscope/load_file_details.dart'
    as polariscope_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/polariscope/pay_invoice.dart'
    as polariscope_slide;
import 'package:design_system_examples/components/switch/polariscope/set_reminders.dart'
    as polariscope_switch;
import 'package:design_system_examples/components/segmented-control/polariscope/choose_period.dart'
    as polariscope_segments;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop;
import 'package:design_system_examples/components/accordion/retro_desktop/read_questions.dart'
    as retro_desktop_questions;
import 'package:design_system_examples/components/circular-progress/retro_desktop/sync_folder.dart'
    as retro_desktop_spinner;
import 'package:design_system_examples/components/skeleton/retro_desktop/load_file_details.dart'
    as retro_desktop_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/retro_desktop/pay_invoice.dart'
    as retro_desktop_slide;
import 'package:design_system_examples/components/switch/retro_desktop/set_reminders.dart'
    as retro_desktop_switch;
import 'package:design_system_examples/components/segmented-control/retro_desktop/choose_period.dart'
    as retro_desktop_segments;
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/components/accordion/sketch/read_questions.dart'
    as sketch_questions;
import 'package:design_system_examples/components/circular-progress/sketch/sync_folder.dart'
    as sketch_spinner;
import 'package:design_system_examples/components/skeleton/sketch/load_file_details.dart'
    as sketch_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/sketch/pay_invoice.dart'
    as sketch_slide;
import 'package:design_system_examples/components/switch/sketch/set_reminders.dart'
    as sketch_switch;
import 'package:design_system_examples/components/segmented-control/sketch/choose_period.dart'
    as sketch_segments;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/components/accordion/spectrum/read_questions.dart'
    as spectrum_questions;
import 'package:design_system_examples/components/accordion/mac_os_9/read_questions.dart'
    as mac_os_9_questions;
import 'package:design_system_examples/components/circular-progress/spectrum/sync_folder.dart'
    as spectrum_spinner;
import 'package:design_system_examples/components/circular-progress/mac_os_9/sync_folder.dart'
    as mac_os_9_spinner;
import 'package:design_system_examples/components/skeleton/spectrum/load_file_details.dart'
    as spectrum_skeleton;
import 'package:design_system_examples/components/skeleton/mac_os_9/load_file_details.dart'
    as mac_os_9_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/spectrum/pay_invoice.dart'
    as spectrum_slide;
import 'package:design_system_examples/components/slide-to-confirm/mac_os_9/pay_invoice.dart'
    as mac_os_9_slide;
import 'package:design_system_examples/components/switch/spectrum/set_reminders.dart'
    as spectrum_switch;
import 'package:design_system_examples/components/switch/mac_os_9/set_reminders.dart'
    as mac_os_9_switch;
import 'package:design_system_examples/components/segmented-control/spectrum/choose_period.dart'
    as spectrum_segments;
import 'package:design_system_examples/components/segmented-control/mac_os_9/choose_period.dart'
    as mac_os_9_segments;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/components/accordion/streamline/read_questions.dart'
    as streamline_questions;
import 'package:design_system_examples/components/circular-progress/streamline/sync_folder.dart'
    as streamline_spinner;
import 'package:design_system_examples/components/skeleton/streamline/load_file_details.dart'
    as streamline_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/streamline/pay_invoice.dart'
    as streamline_slide;
import 'package:design_system_examples/components/switch/streamline/set_reminders.dart'
    as streamline_switch;
import 'package:design_system_examples/components/segmented-control/streamline/choose_period.dart'
    as streamline_segments;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/components/accordion/studio/read_questions.dart'
    as studio_questions;
import 'package:design_system_examples/components/circular-progress/studio/sync_folder.dart'
    as studio_spinner;
import 'package:design_system_examples/components/skeleton/studio/load_file_details.dart'
    as studio_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/studio/pay_invoice.dart'
    as studio_slide;
import 'package:design_system_examples/components/switch/studio/set_reminders.dart'
    as studio_switch;
import 'package:design_system_examples/components/segmented-control/studio/choose_period.dart'
    as studio_segments;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/components/accordion/terminal/read_questions.dart'
    as terminal_questions;
import 'package:design_system_examples/components/circular-progress/terminal/sync_folder.dart'
    as terminal_spinner;
import 'package:design_system_examples/components/skeleton/terminal/load_file_details.dart'
    as terminal_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/terminal/pay_invoice.dart'
    as terminal_slide;
import 'package:design_system_examples/components/switch/terminal/set_reminders.dart'
    as terminal_switch;
import 'package:design_system_examples/components/segmented-control/terminal/choose_period.dart'
    as terminal_segments;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;
import 'package:design_system_examples/components/accordion/weui/read_questions.dart'
    as weui_questions;
import 'package:design_system_examples/components/accordion/windows_95/read_questions.dart'
    as windows_95_questions;
import 'package:design_system_examples/components/circular-progress/weui/sync_folder.dart'
    as weui_spinner;
import 'package:design_system_examples/components/circular-progress/windows_95/sync_folder.dart'
    as windows_95_spinner;
import 'package:design_system_examples/components/skeleton/weui/load_file_details.dart'
    as weui_skeleton;
import 'package:design_system_examples/components/skeleton/windows_95/load_file_details.dart'
    as windows_95_skeleton;
import 'package:design_system_examples/components/slide-to-confirm/weui/pay_invoice.dart'
    as weui_slide;
import 'package:design_system_examples/components/slide-to-confirm/windows_95/pay_invoice.dart'
    as windows_95_slide;
import 'package:design_system_examples/components/switch/weui/set_reminders.dart'
    as weui_switch;
import 'package:design_system_examples/components/switch/windows_95/set_reminders.dart'
    as windows_95_switch;
import 'package:design_system_examples/components/segmented-control/weui/choose_period.dart'
    as weui_segments;
import 'package:design_system_examples/components/segmented-control/windows_95/choose_period.dart'
    as windows_95_segments;

typedef _Wrap = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

const _looks =
    <String, (_Wrap, Widget, Widget, Widget, Widget, Widget, Widget)>{
      'ant': (
        ant.wrapLook,
        ant_questions.ReadQuestions(),
        ant_spinner.SyncFolder(),
        ant_skeleton.LoadFileDetails(),
        ant_slide.PayInvoice(),
        ant_switch.SetReminders(),
        ant_segments.ChoosePeriod(),
      ),
      'appliance': (
        appliance.wrapLook,
        appliance_questions.ReadQuestions(),
        appliance_spinner.SyncFolder(),
        appliance_skeleton.LoadFileDetails(),
        appliance_slide.PayInvoice(),
        appliance_switch.SetReminders(),
        appliance_segments.ChoosePeriod(),
      ),
      'brutal': (
        brutal.wrapLook,
        brutal_questions.ReadQuestions(),
        brutal_spinner.SyncFolder(),
        brutal_skeleton.LoadFileDetails(),
        brutal_slide.PayInvoice(),
        brutal_switch.SetReminders(),
        brutal_segments.ChoosePeriod(),
      ),
      'carbon': (
        carbon.wrapLook,
        carbon_questions.ReadQuestions(),
        carbon_spinner.SyncFolder(),
        carbon_skeleton.LoadFileDetails(),
        carbon_slide.PayInvoice(),
        carbon_switch.SetReminders(),
        carbon_segments.ChoosePeriod(),
      ),
      'civic': (
        civic.wrapLook,
        civic_questions.ReadQuestions(),
        civic_spinner.SyncFolder(),
        civic_skeleton.LoadFileDetails(),
        civic_slide.PayInvoice(),
        civic_switch.SetReminders(),
        civic_segments.ChoosePeriod(),
      ),
      'clay': (
        clay.wrapLook,
        clay_questions.ReadQuestions(),
        clay_spinner.SyncFolder(),
        clay_skeleton.LoadFileDetails(),
        clay_slide.PayInvoice(),
        clay_switch.SetReminders(),
        clay_segments.ChoosePeriod(),
      ),
      'comic': (
        comic.wrapLook,
        comic_questions.ReadQuestions(),
        comic_spinner.SyncFolder(),
        comic_skeleton.LoadFileDetails(),
        comic_slide.PayInvoice(),
        comic_switch.SetReminders(),
        comic_segments.ChoosePeriod(),
      ),
      'cyberdeck': (
        cyberdeck.wrapLook,
        cyberdeck_questions.ReadQuestions(),
        cyberdeck_spinner.SyncFolder(),
        cyberdeck_skeleton.LoadFileDetails(),
        cyberdeck_slide.PayInvoice(),
        cyberdeck_switch.SetReminders(),
        cyberdeck_segments.ChoosePeriod(),
      ),
      'fluent2': (
        fluent2.wrapLook,
        fluent2_questions.ReadQuestions(),
        fluent2_spinner.SyncFolder(),
        fluent2_skeleton.LoadFileDetails(),
        fluent2_slide.PayInvoice(),
        fluent2_switch.SetReminders(),
        fluent2_segments.ChoosePeriod(),
      ),
      'frosted': (
        frosted.wrapLook,
        frosted_questions.ReadQuestions(),
        frosted_spinner.SyncFolder(),
        frosted_skeleton.LoadFileDetails(),
        frosted_slide.PayInvoice(),
        frosted_switch.SetReminders(),
        frosted_segments.ChoosePeriod(),
      ),
      'gloss': (
        gloss.wrapLook,
        gloss_questions.ReadQuestions(),
        gloss_spinner.SyncFolder(),
        gloss_skeleton.LoadFileDetails(),
        gloss_slide.PayInvoice(),
        gloss_switch.SetReminders(),
        gloss_segments.ChoosePeriod(),
      ),
      'hologram': (
        hologram.wrapLook,
        hologram_questions.ReadQuestions(),
        hologram_spinner.SyncFolder(),
        hologram_skeleton.LoadFileDetails(),
        hologram_slide.PayInvoice(),
        hologram_switch.SetReminders(),
        hologram_segments.ChoosePeriod(),
      ),
      'hyper': (
        hyper.wrapLook,
        hyper_questions.ReadQuestions(),
        hyper_spinner.SyncFolder(),
        hyper_skeleton.LoadFileDetails(),
        hyper_slide.PayInvoice(),
        hyper_switch.SetReminders(),
        hyper_segments.ChoosePeriod(),
      ),
      'keycap': (
        keycap.wrapLook,
        keycap_questions.ReadQuestions(),
        keycap_spinner.SyncFolder(),
        keycap_skeleton.LoadFileDetails(),
        keycap_slide.PayInvoice(),
        keycap_switch.SetReminders(),
        keycap_segments.ChoosePeriod(),
      ),
      'lacquer': (
        lacquer.wrapLook,
        lacquer_questions.ReadQuestions(),
        lacquer_spinner.SyncFolder(),
        lacquer_skeleton.LoadFileDetails(),
        lacquer_slide.PayInvoice(),
        lacquer_switch.SetReminders(),
        lacquer_segments.ChoosePeriod(),
      ),
      'ledger': (
        ledger.wrapLook,
        ledger_questions.ReadQuestions(),
        ledger_spinner.SyncFolder(),
        ledger_skeleton.LoadFileDetails(),
        ledger_slide.PayInvoice(),
        ledger_switch.SetReminders(),
        ledger_segments.ChoosePeriod(),
      ),
      'liquid_glass': (
        liquid_glass.wrapLook,
        liquid_glass_questions.ReadQuestions(),
        liquid_glass_spinner.SyncFolder(),
        liquid_glass_skeleton.LoadFileDetails(),
        liquid_glass_slide.PayInvoice(),
        liquid_glass_switch.SetReminders(),
        liquid_glass_segments.ChoosePeriod(),
      ),
      'material_expressive': (
        material_expressive.wrapLook,
        material_expressive_questions.ReadQuestions(),
        material_expressive_spinner.SyncFolder(),
        material_expressive_skeleton.LoadFileDetails(),
        material_expressive_slide.PayInvoice(),
        material_expressive_switch.SetReminders(),
        material_expressive_segments.ChoosePeriod(),
      ),
      'minimal': (
        minimal.wrapLook,
        minimal_questions.ReadQuestions(),
        minimal_spinner.SyncFolder(),
        minimal_skeleton.LoadFileDetails(),
        minimal_slide.PayInvoice(),
        minimal_switch.SetReminders(),
        minimal_segments.ChoosePeriod(),
      ),
      'neumorphism': (
        neumorphism.wrapLook,
        neumorphism_questions.ReadQuestions(),
        neumorphism_spinner.SyncFolder(),
        neumorphism_skeleton.LoadFileDetails(),
        neumorphism_slide.PayInvoice(),
        neumorphism_switch.SetReminders(),
        neumorphism_segments.ChoosePeriod(),
      ),
      'northern_lights': (
        northern_lights.wrapLook,
        northern_lights_questions.ReadQuestions(),
        northern_lights_spinner.SyncFolder(),
        northern_lights_skeleton.LoadFileDetails(),
        northern_lights_slide.PayInvoice(),
        northern_lights_switch.SetReminders(),
        northern_lights_segments.ChoosePeriod(),
      ),
      'nothing': (
        nothing.wrapLook,
        nothing_questions.ReadQuestions(),
        nothing_spinner.SyncFolder(),
        nothing_skeleton.LoadFileDetails(),
        nothing_slide.PayInvoice(),
        nothing_switch.SetReminders(),
        nothing_segments.ChoosePeriod(),
      ),
      'one_ui': (
        one_ui.wrapLook,
        one_ui_questions.ReadQuestions(),
        one_ui_spinner.SyncFolder(),
        one_ui_skeleton.LoadFileDetails(),
        one_ui_slide.PayInvoice(),
        one_ui_switch.SetReminders(),
        one_ui_segments.ChoosePeriod(),
      ),
      'pixel_art': (
        pixel_art.wrapLook,
        pixel_art_questions.ReadQuestions(),
        pixel_art_spinner.SyncFolder(),
        pixel_art_skeleton.LoadFileDetails(),
        pixel_art_slide.PayInvoice(),
        pixel_art_switch.SetReminders(),
        pixel_art_segments.ChoosePeriod(),
      ),
      'polariscope': (
        polariscope.wrapLook,
        polariscope_questions.ReadQuestions(),
        polariscope_spinner.SyncFolder(),
        polariscope_skeleton.LoadFileDetails(),
        polariscope_slide.PayInvoice(),
        polariscope_switch.SetReminders(),
        polariscope_segments.ChoosePeriod(),
      ),
      'retro_desktop': (
        retro_desktop.wrapLook,
        retro_desktop_questions.ReadQuestions(),
        retro_desktop_spinner.SyncFolder(),
        retro_desktop_skeleton.LoadFileDetails(),
        retro_desktop_slide.PayInvoice(),
        retro_desktop_switch.SetReminders(),
        retro_desktop_segments.ChoosePeriod(),
      ),
      'sketch': (
        sketch.wrapLook,
        sketch_questions.ReadQuestions(),
        sketch_spinner.SyncFolder(),
        sketch_skeleton.LoadFileDetails(),
        sketch_slide.PayInvoice(),
        sketch_switch.SetReminders(),
        sketch_segments.ChoosePeriod(),
      ),
      'spectrum': (
        spectrum.wrapLook,
        spectrum_questions.ReadQuestions(),
        spectrum_spinner.SyncFolder(),
        spectrum_skeleton.LoadFileDetails(),
        spectrum_slide.PayInvoice(),
        spectrum_switch.SetReminders(),
        spectrum_segments.ChoosePeriod(),
      ),
      'mac_os_9': (
        mac_os_9.wrapLook,
        mac_os_9_questions.ReadQuestions(),
        mac_os_9_spinner.SyncFolder(),
        mac_os_9_skeleton.LoadFileDetails(),
        mac_os_9_slide.PayInvoice(),
        mac_os_9_switch.SetReminders(),
        mac_os_9_segments.ChoosePeriod(),
      ),
      'streamline': (
        streamline.wrapLook,
        streamline_questions.ReadQuestions(),
        streamline_spinner.SyncFolder(),
        streamline_skeleton.LoadFileDetails(),
        streamline_slide.PayInvoice(),
        streamline_switch.SetReminders(),
        streamline_segments.ChoosePeriod(),
      ),
      'studio': (
        studio.wrapLook,
        studio_questions.ReadQuestions(),
        studio_spinner.SyncFolder(),
        studio_skeleton.LoadFileDetails(),
        studio_slide.PayInvoice(),
        studio_switch.SetReminders(),
        studio_segments.ChoosePeriod(),
      ),
      'terminal': (
        terminal.wrapLook,
        terminal_questions.ReadQuestions(),
        terminal_spinner.SyncFolder(),
        terminal_skeleton.LoadFileDetails(),
        terminal_slide.PayInvoice(),
        terminal_switch.SetReminders(),
        terminal_segments.ChoosePeriod(),
      ),
      'weui': (
        weui.wrapLook,
        weui_questions.ReadQuestions(),
        weui_spinner.SyncFolder(),
        weui_skeleton.LoadFileDetails(),
        weui_slide.PayInvoice(),
        weui_switch.SetReminders(),
        weui_segments.ChoosePeriod(),
      ),
      'windows_95': (
        windows_95.wrapLook,
        windows_95_questions.ReadQuestions(),
        windows_95_spinner.SyncFolder(),
        windows_95_skeleton.LoadFileDetails(),
        windows_95_slide.PayInvoice(),
        windows_95_switch.SetReminders(),
        windows_95_segments.ChoosePeriod(),
      ),
    };

// A design system may write them in capitals.
Finder _words(String words) => find.textContaining(
  RegExp(RegExp.escape(words), caseSensitive: false),
  findRichText: true,
);

// What a spinner does with less motion in place of turning: Clay's ball breathes
// where it is, and Apple's own goes on turning.
const _spins = {'clay', 'liquid_glass'};

void main() {
  void setting(WidgetTester tester, FakeAccessibilityFeatures features) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = features;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Future<void> show(WidgetTester tester, _Wrap wrap, Widget part) async {
    tester.view
      ..physicalSize = const Size(500, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrap(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => child!,
        Align(alignment: Alignment.topCenter, child: part),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> away(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final MapEntry(
        key: look,
        value: (wrap, questions, spinner, skeleton, slide, reminders, period),
      )
      in _looks.entries) {
    for (final (name, features) in const [
      ("an iPhone's setting", FakeAccessibilityFeatures(reduceMotion: true)),
      ('any other', FakeAccessibilityFeatures(disableAnimations: true)),
    ]) {
      // With an iPhone's setting Apple's own sections go on moving, and so do
      // Liquid Glass's.
      if (look == 'liquid_glass' && features.reduceMotion) continue;
      testWidgets('$look: a section opens and shuts at once, with $name', (
        tester,
      ) async {
        setting(tester, features);
        await show(tester, wrap, questions);
        final last = _words('Payment').last;
        final answer = _words('within 30 days');
        final before = find.textContaining('Orders placed', findRichText: true);
        expect(before, findsWidgets);
        await tester.tap(_words('Returns').last);
        await tester.pump();
        await tester.pump();
        final at = tester.getRect(last), of = tester.getRect(answer.last);
        // Some leave the one that was open as it is.
        final open = before.evaluate().length;
        await tester.pump(const Duration(seconds: 1));
        expect(before.evaluate().length, open);
        expect(tester.getRect(last), at);
        expect(tester.getRect(answer.last), of);
        await away(tester);
      });
    }

    for (final (name, part, press) in [
      ('a switch', reminders, 'Reminders'),
      ('a segmented control', period, 'Month'),
    ]) {
      testWidgets('$look: $name takes no longer with less motion', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        // How long it moves once it is pressed, as a screen reader presses it.
        Future<int> moves(FakeAccessibilityFeatures features) async {
          setting(tester, features);
          await show(tester, wrap, part);
          tester.semantics.tap(
            find.semantics
                .byPredicate(
                  (node) =>
                      !node.isMergedIntoParent &&
                      node.getSemanticsData().hasAction(SemanticsAction.tap) &&
                      node.getSemanticsData().label.toLowerCase().contains(
                        press.toLowerCase(),
                      ),
                  describeMatch: (_) => press,
                )
                .first,
          );
          var frames = 0;
          do {
            await tester.pump(const Duration(milliseconds: 16));
            frames++;
          } while (tester.binding.hasScheduledFrame && frames < 200);
          await away(tester);
          return frames;
        }

        final full = await moves(const FakeAccessibilityFeatures());
        final less = await moves(
          const FakeAccessibilityFeatures(reduceMotion: true),
        );
        // A frame more is the frames' own grid.
        expect(less, lessThanOrEqualTo(full + 1));
        semantics.dispose();
      });
    }

    testWidgets('$look: a slide let go half-way is at its start at once', (
      tester,
    ) async {
      setting(tester, const FakeAccessibilityFeatures(reduceMotion: true));
      await show(tester, wrap, slide);
      final part = find.byType(RawSlideToConfirm);
      final track = tester.getRect(part);
      // Where all that it draws stands.
      List<Rect> places() => [
        for (final element
            in find
                .descendant(
                  of: part,
                  matching: find.bySubtype<RenderObjectWidget>(),
                )
                .evaluate())
          if (element.renderObject case final RenderBox box when box.hasSize)
            box.localToGlobal(Offset.zero) & box.size,
      ];
      final rest = places();
      final hand = await tester.startGesture(
        track.centerLeft + Offset(track.height / 2, 0),
      );
      for (var i = 0; i < 8; i++) {
        await hand.moveBy(Offset(track.width * .05, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(places(), isNot(rest));
      await hand.up();
      await tester.pump();
      await tester.pump();
      final after = places();
      await tester.pump(const Duration(seconds: 1));
      // A key that comes up again under the finger may still be on its way: 4 at
      // most, where the knob was half the track away.
      final settled = places();
      for (final box in after) {
        expect(
          settled.any(
            (there) =>
                (there.left - box.left).abs() <= 4 &&
                (there.right - box.right).abs() <= 4,
          ),
          isTrue,
          reason: '$box is nowhere once it has settled',
        );
      }
      await away(tester);
    });

    for (final (name, part) in [
      if (!_spins.contains(look)) ('a spinner', spinner),
      ('a skeleton', skeleton),
    ]) {
      testWidgets('$look: $name stops as an iPhone is set to less motion', (
        tester,
      ) async {
        setting(tester, const FakeAccessibilityFeatures());
        await show(tester, wrap, part);
        if (part == spinner) {
          await tester.tap(_words('Start sync').last);
        }
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        setting(tester, const FakeAccessibilityFeatures(reduceMotion: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.binding.hasScheduledFrame, isFalse);
        await away(tester);
      });
    }
  }
}
