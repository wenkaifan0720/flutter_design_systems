// A screen reader knows what opens by its name, in every look: a dialog, a sheet
// from the bottom and from the side, a popover and the sheet of a few actions.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/opens_heard.dart';
import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/components/dialog/ant/draft_details.dart'
    as ant_dialog;
import 'package:design_system_examples/components/bottom-sheet/ant/read_delivery_note.dart'
    as ant_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/ant/inspect_file.dart'
    as ant_side_sheet;
import 'package:design_system_examples/components/popover/ant/read_sharing_details.dart'
    as ant_popover;
import 'package:design_system_examples/components/action-sheet/ant/file_actions.dart'
    as ant_action_sheet;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/components/dialog/appliance/draft_details.dart'
    as appliance_dialog;
import 'package:design_system_examples/components/bottom-sheet/appliance/read_delivery_note.dart'
    as appliance_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/appliance/inspect_file.dart'
    as appliance_side_sheet;
import 'package:design_system_examples/components/popover/appliance/read_sharing_details.dart'
    as appliance_popover;
import 'package:design_system_examples/components/action-sheet/appliance/file_actions.dart'
    as appliance_action_sheet;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/components/dialog/brutal/draft_details.dart'
    as brutal_dialog;
import 'package:design_system_examples/components/bottom-sheet/brutal/read_delivery_note.dart'
    as brutal_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/brutal/inspect_file.dart'
    as brutal_side_sheet;
import 'package:design_system_examples/components/popover/brutal/read_sharing_details.dart'
    as brutal_popover;
import 'package:design_system_examples/components/action-sheet/brutal/file_actions.dart'
    as brutal_action_sheet;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/components/dialog/carbon/draft_details.dart'
    as carbon_dialog;
import 'package:design_system_examples/components/bottom-sheet/carbon/read_delivery_note.dart'
    as carbon_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/carbon/inspect_file.dart'
    as carbon_side_sheet;
import 'package:design_system_examples/components/popover/carbon/read_sharing_details.dart'
    as carbon_popover;
import 'package:design_system_examples/components/action-sheet/carbon/file_actions.dart'
    as carbon_action_sheet;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/components/dialog/civic/draft_details.dart'
    as civic_dialog;
import 'package:design_system_examples/components/bottom-sheet/civic/read_delivery_note.dart'
    as civic_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/civic/inspect_file.dart'
    as civic_side_sheet;
import 'package:design_system_examples/components/popover/civic/read_sharing_details.dart'
    as civic_popover;
import 'package:design_system_examples/components/action-sheet/civic/file_actions.dart'
    as civic_action_sheet;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/components/dialog/clay/draft_details.dart'
    as clay_dialog;
import 'package:design_system_examples/components/bottom-sheet/clay/read_delivery_note.dart'
    as clay_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/clay/inspect_file.dart'
    as clay_side_sheet;
import 'package:design_system_examples/components/popover/clay/read_sharing_details.dart'
    as clay_popover;
import 'package:design_system_examples/components/action-sheet/clay/file_actions.dart'
    as clay_action_sheet;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/dialog/comic/draft_details.dart'
    as comic_dialog;
import 'package:design_system_examples/components/bottom-sheet/comic/read_delivery_note.dart'
    as comic_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/comic/inspect_file.dart'
    as comic_side_sheet;
import 'package:design_system_examples/components/popover/comic/read_sharing_details.dart'
    as comic_popover;
import 'package:design_system_examples/components/action-sheet/comic/file_actions.dart'
    as comic_action_sheet;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/components/dialog/cyberdeck/draft_details.dart'
    as cyberdeck_dialog;
import 'package:design_system_examples/components/bottom-sheet/cyberdeck/read_delivery_note.dart'
    as cyberdeck_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/cyberdeck/inspect_file.dart'
    as cyberdeck_side_sheet;
import 'package:design_system_examples/components/popover/cyberdeck/read_sharing_details.dart'
    as cyberdeck_popover;
import 'package:design_system_examples/components/action-sheet/cyberdeck/file_actions.dart'
    as cyberdeck_action_sheet;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/components/dialog/fluent2/draft_details.dart'
    as fluent2_dialog;
import 'package:design_system_examples/components/bottom-sheet/fluent2/read_delivery_note.dart'
    as fluent2_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/fluent2/inspect_file.dart'
    as fluent2_side_sheet;
import 'package:design_system_examples/components/popover/fluent2/read_sharing_details.dart'
    as fluent2_popover;
import 'package:design_system_examples/components/action-sheet/fluent2/file_actions.dart'
    as fluent2_action_sheet;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/components/dialog/frosted/draft_details.dart'
    as frosted_dialog;
import 'package:design_system_examples/components/bottom-sheet/frosted/read_delivery_note.dart'
    as frosted_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/frosted/inspect_file.dart'
    as frosted_side_sheet;
import 'package:design_system_examples/components/popover/frosted/read_sharing_details.dart'
    as frosted_popover;
import 'package:design_system_examples/components/action-sheet/frosted/file_actions.dart'
    as frosted_action_sheet;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/components/dialog/gloss/draft_details.dart'
    as gloss_dialog;
import 'package:design_system_examples/components/bottom-sheet/gloss/read_delivery_note.dart'
    as gloss_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/gloss/inspect_file.dart'
    as gloss_side_sheet;
import 'package:design_system_examples/components/popover/gloss/read_sharing_details.dart'
    as gloss_popover;
import 'package:design_system_examples/components/action-sheet/gloss/file_actions.dart'
    as gloss_action_sheet;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/components/dialog/hologram/draft_details.dart'
    as hologram_dialog;
import 'package:design_system_examples/components/bottom-sheet/hologram/read_delivery_note.dart'
    as hologram_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/hologram/inspect_file.dart'
    as hologram_side_sheet;
import 'package:design_system_examples/components/popover/hologram/read_sharing_details.dart'
    as hologram_popover;
import 'package:design_system_examples/components/action-sheet/hologram/file_actions.dart'
    as hologram_action_sheet;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/components/dialog/hyper/draft_details.dart'
    as hyper_dialog;
import 'package:design_system_examples/components/bottom-sheet/hyper/read_delivery_note.dart'
    as hyper_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/hyper/inspect_file.dart'
    as hyper_side_sheet;
import 'package:design_system_examples/components/popover/hyper/read_sharing_details.dart'
    as hyper_popover;
import 'package:design_system_examples/components/action-sheet/hyper/file_actions.dart'
    as hyper_action_sheet;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/components/dialog/keycap/draft_details.dart'
    as keycap_dialog;
import 'package:design_system_examples/components/bottom-sheet/keycap/read_delivery_note.dart'
    as keycap_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/keycap/inspect_file.dart'
    as keycap_side_sheet;
import 'package:design_system_examples/components/popover/keycap/read_sharing_details.dart'
    as keycap_popover;
import 'package:design_system_examples/components/action-sheet/keycap/file_actions.dart'
    as keycap_action_sheet;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/components/dialog/lacquer/draft_details.dart'
    as lacquer_dialog;
import 'package:design_system_examples/components/bottom-sheet/lacquer/read_delivery_note.dart'
    as lacquer_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/lacquer/inspect_file.dart'
    as lacquer_side_sheet;
import 'package:design_system_examples/components/popover/lacquer/read_sharing_details.dart'
    as lacquer_popover;
import 'package:design_system_examples/components/action-sheet/lacquer/file_actions.dart'
    as lacquer_action_sheet;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
import 'package:design_system_examples/components/dialog/ledger/draft_details.dart'
    as ledger_dialog;
import 'package:design_system_examples/components/bottom-sheet/ledger/read_delivery_note.dart'
    as ledger_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/ledger/inspect_file.dart'
    as ledger_side_sheet;
import 'package:design_system_examples/components/popover/ledger/read_sharing_details.dart'
    as ledger_popover;
import 'package:design_system_examples/components/action-sheet/ledger/file_actions.dart'
    as ledger_action_sheet;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive;
import 'package:design_system_examples/components/dialog/material_expressive/draft_details.dart'
    as material_expressive_dialog;
import 'package:design_system_examples/components/bottom-sheet/material_expressive/read_delivery_note.dart'
    as material_expressive_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/material_expressive/inspect_file.dart'
    as material_expressive_side_sheet;
import 'package:design_system_examples/components/popover/material_expressive/read_sharing_details.dart'
    as material_expressive_popover;
import 'package:design_system_examples/minimal/theme.dart' as minimal;
import 'package:design_system_examples/components/dialog/minimal/draft_details.dart'
    as minimal_dialog;
import 'package:design_system_examples/components/bottom-sheet/minimal/read_delivery_note.dart'
    as minimal_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/minimal/inspect_file.dart'
    as minimal_side_sheet;
import 'package:design_system_examples/components/popover/minimal/read_sharing_details.dart'
    as minimal_popover;
import 'package:design_system_examples/components/action-sheet/minimal/file_actions.dart'
    as minimal_action_sheet;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/components/dialog/neumorphism/draft_details.dart'
    as neumorphism_dialog;
import 'package:design_system_examples/components/bottom-sheet/neumorphism/read_delivery_note.dart'
    as neumorphism_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/neumorphism/inspect_file.dart'
    as neumorphism_side_sheet;
import 'package:design_system_examples/components/popover/neumorphism/read_sharing_details.dart'
    as neumorphism_popover;
import 'package:design_system_examples/components/action-sheet/neumorphism/file_actions.dart'
    as neumorphism_action_sheet;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights;
import 'package:design_system_examples/components/dialog/northern_lights/draft_details.dart'
    as northern_lights_dialog;
import 'package:design_system_examples/components/bottom-sheet/northern_lights/read_delivery_note.dart'
    as northern_lights_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/northern_lights/inspect_file.dart'
    as northern_lights_side_sheet;
import 'package:design_system_examples/components/popover/northern_lights/read_sharing_details.dart'
    as northern_lights_popover;
import 'package:design_system_examples/components/action-sheet/northern_lights/file_actions.dart'
    as northern_lights_action_sheet;
import 'package:design_system_examples/nothing/theme.dart' as nothing;
import 'package:design_system_examples/components/dialog/nothing/draft_details.dart'
    as nothing_dialog;
import 'package:design_system_examples/components/bottom-sheet/nothing/read_delivery_note.dart'
    as nothing_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/nothing/inspect_file.dart'
    as nothing_side_sheet;
import 'package:design_system_examples/components/popover/nothing/read_sharing_details.dart'
    as nothing_popover;
import 'package:design_system_examples/components/action-sheet/nothing/file_actions.dart'
    as nothing_action_sheet;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui;
import 'package:design_system_examples/components/dialog/one_ui/draft_details.dart'
    as one_ui_dialog;
import 'package:design_system_examples/components/bottom-sheet/one_ui/read_delivery_note.dart'
    as one_ui_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/one_ui/inspect_file.dart'
    as one_ui_side_sheet;
import 'package:design_system_examples/components/popover/one_ui/read_sharing_details.dart'
    as one_ui_popover;
import 'package:design_system_examples/components/action-sheet/one_ui/file_actions.dart'
    as one_ui_action_sheet;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art;
import 'package:design_system_examples/components/dialog/pixel_art/draft_details.dart'
    as pixel_art_dialog;
import 'package:design_system_examples/components/bottom-sheet/pixel_art/read_delivery_note.dart'
    as pixel_art_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/pixel_art/inspect_file.dart'
    as pixel_art_side_sheet;
import 'package:design_system_examples/components/popover/pixel_art/read_sharing_details.dart'
    as pixel_art_popover;
import 'package:design_system_examples/components/action-sheet/pixel_art/file_actions.dart'
    as pixel_art_action_sheet;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/components/dialog/polariscope/draft_details.dart'
    as polariscope_dialog;
import 'package:design_system_examples/components/bottom-sheet/polariscope/read_delivery_note.dart'
    as polariscope_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/polariscope/inspect_file.dart'
    as polariscope_side_sheet;
import 'package:design_system_examples/components/popover/polariscope/read_sharing_details.dart'
    as polariscope_popover;
import 'package:design_system_examples/components/action-sheet/polariscope/file_actions.dart'
    as polariscope_action_sheet;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop;
import 'package:design_system_examples/components/dialog/retro_desktop/draft_details.dart'
    as retro_desktop_dialog;
import 'package:design_system_examples/components/bottom-sheet/retro_desktop/read_delivery_note.dart'
    as retro_desktop_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/retro_desktop/inspect_file.dart'
    as retro_desktop_side_sheet;
import 'package:design_system_examples/components/popover/retro_desktop/read_sharing_details.dart'
    as retro_desktop_popover;
import 'package:design_system_examples/components/action-sheet/retro_desktop/file_actions.dart'
    as retro_desktop_action_sheet;
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/components/dialog/sketch/draft_details.dart'
    as sketch_dialog;
import 'package:design_system_examples/components/bottom-sheet/sketch/read_delivery_note.dart'
    as sketch_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/sketch/inspect_file.dart'
    as sketch_side_sheet;
import 'package:design_system_examples/components/popover/sketch/read_sharing_details.dart'
    as sketch_popover;
import 'package:design_system_examples/components/action-sheet/sketch/file_actions.dart'
    as sketch_action_sheet;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/components/dialog/spectrum/draft_details.dart'
    as spectrum_dialog;
import 'package:design_system_examples/components/dialog/mac_os_9/draft_details.dart'
    as mac_os_9_dialog;
import 'package:design_system_examples/components/bottom-sheet/spectrum/read_delivery_note.dart'
    as spectrum_bottom_sheet;
import 'package:design_system_examples/components/bottom-sheet/mac_os_9/read_delivery_note.dart'
    as mac_os_9_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/spectrum/inspect_file.dart'
    as spectrum_side_sheet;
import 'package:design_system_examples/components/side-sheet/mac_os_9/inspect_file.dart'
    as mac_os_9_side_sheet;
import 'package:design_system_examples/components/popover/spectrum/read_sharing_details.dart'
    as spectrum_popover;
import 'package:design_system_examples/components/popover/mac_os_9/read_sharing_details.dart'
    as mac_os_9_popover;
import 'package:design_system_examples/components/action-sheet/spectrum/file_actions.dart'
    as spectrum_action_sheet;
import 'package:design_system_examples/components/action-sheet/mac_os_9/file_actions.dart'
    as mac_os_9_action_sheet;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/components/dialog/streamline/draft_details.dart'
    as streamline_dialog;
import 'package:design_system_examples/components/bottom-sheet/streamline/read_delivery_note.dart'
    as streamline_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/streamline/inspect_file.dart'
    as streamline_side_sheet;
import 'package:design_system_examples/components/popover/streamline/read_sharing_details.dart'
    as streamline_popover;
import 'package:design_system_examples/components/action-sheet/streamline/file_actions.dart'
    as streamline_action_sheet;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/components/dialog/studio/draft_details.dart'
    as studio_dialog;
import 'package:design_system_examples/components/bottom-sheet/studio/read_delivery_note.dart'
    as studio_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/studio/inspect_file.dart'
    as studio_side_sheet;
import 'package:design_system_examples/components/popover/studio/read_sharing_details.dart'
    as studio_popover;
import 'package:design_system_examples/components/action-sheet/studio/file_actions.dart'
    as studio_action_sheet;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/components/dialog/terminal/draft_details.dart'
    as terminal_dialog;
import 'package:design_system_examples/components/bottom-sheet/terminal/read_delivery_note.dart'
    as terminal_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/terminal/inspect_file.dart'
    as terminal_side_sheet;
import 'package:design_system_examples/components/popover/terminal/read_sharing_details.dart'
    as terminal_popover;
import 'package:design_system_examples/components/action-sheet/terminal/file_actions.dart'
    as terminal_action_sheet;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;
import 'package:design_system_examples/components/dialog/weui/draft_details.dart'
    as weui_dialog;
import 'package:design_system_examples/components/dialog/windows_95/draft_details.dart'
    as windows_95_dialog;
import 'package:design_system_examples/components/bottom-sheet/weui/read_delivery_note.dart'
    as weui_bottom_sheet;
import 'package:design_system_examples/components/bottom-sheet/windows_95/read_delivery_note.dart'
    as windows_95_bottom_sheet;
import 'package:design_system_examples/components/side-sheet/weui/inspect_file.dart'
    as weui_side_sheet;
import 'package:design_system_examples/components/side-sheet/windows_95/inspect_file.dart'
    as windows_95_side_sheet;
import 'package:design_system_examples/components/popover/weui/read_sharing_details.dart'
    as weui_popover;
import 'package:design_system_examples/components/popover/windows_95/read_sharing_details.dart'
    as windows_95_popover;
import 'package:design_system_examples/components/action-sheet/weui/file_actions.dart'
    as weui_action_sheet;
import 'package:design_system_examples/components/action-sheet/windows_95/file_actions.dart'
    as windows_95_action_sheet;

final _looks = {
  'ant': (
    ant.wrapLook,
    {
      'a dialog': ant_dialog.DraftDetails.new,
      'a bottom sheet': ant_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': ant_side_sheet.InspectFile.new,
      'a popover': ant_popover.ReadSharingDetails.new,
      'an action sheet': ant_action_sheet.FileActions.new,
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a dialog': appliance_dialog.DraftDetails.new,
      'a bottom sheet': appliance_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': appliance_side_sheet.InspectFile.new,
      'a popover': appliance_popover.ReadSharingDetails.new,
      'an action sheet': appliance_action_sheet.FileActions.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a dialog': brutal_dialog.DraftDetails.new,
      'a bottom sheet': brutal_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': brutal_side_sheet.InspectFile.new,
      'a popover': brutal_popover.ReadSharingDetails.new,
      'an action sheet': brutal_action_sheet.FileActions.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a dialog': carbon_dialog.DraftDetails.new,
      'a bottom sheet': carbon_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': carbon_side_sheet.InspectFile.new,
      'a popover': carbon_popover.ReadSharingDetails.new,
      'an action sheet': carbon_action_sheet.FileActions.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a dialog': civic_dialog.DraftDetails.new,
      'a bottom sheet': civic_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': civic_side_sheet.InspectFile.new,
      'a popover': civic_popover.ReadSharingDetails.new,
      'an action sheet': civic_action_sheet.FileActions.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a dialog': clay_dialog.DraftDetails.new,
      'a bottom sheet': clay_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': clay_side_sheet.InspectFile.new,
      'a popover': clay_popover.ReadSharingDetails.new,
      'an action sheet': clay_action_sheet.FileActions.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'a dialog': comic_dialog.DraftDetails.new,
      'a bottom sheet': comic_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': comic_side_sheet.InspectFile.new,
      'a popover': comic_popover.ReadSharingDetails.new,
      'an action sheet': comic_action_sheet.FileActions.new,
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a dialog': cyberdeck_dialog.DraftDetails.new,
      'a bottom sheet': cyberdeck_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': cyberdeck_side_sheet.InspectFile.new,
      'a popover': cyberdeck_popover.ReadSharingDetails.new,
      'an action sheet': cyberdeck_action_sheet.FileActions.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a dialog': fluent2_dialog.DraftDetails.new,
      'a bottom sheet': fluent2_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': fluent2_side_sheet.InspectFile.new,
      'a popover': fluent2_popover.ReadSharingDetails.new,
      'an action sheet': fluent2_action_sheet.FileActions.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a dialog': frosted_dialog.DraftDetails.new,
      'a bottom sheet': frosted_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': frosted_side_sheet.InspectFile.new,
      'a popover': frosted_popover.ReadSharingDetails.new,
      'an action sheet': frosted_action_sheet.FileActions.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a dialog': gloss_dialog.DraftDetails.new,
      'a bottom sheet': gloss_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': gloss_side_sheet.InspectFile.new,
      'a popover': gloss_popover.ReadSharingDetails.new,
      'an action sheet': gloss_action_sheet.FileActions.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a dialog': hologram_dialog.DraftDetails.new,
      'a bottom sheet': hologram_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': hologram_side_sheet.InspectFile.new,
      'a popover': hologram_popover.ReadSharingDetails.new,
      'an action sheet': hologram_action_sheet.FileActions.new,
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a dialog': hyper_dialog.DraftDetails.new,
      'a bottom sheet': hyper_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': hyper_side_sheet.InspectFile.new,
      'a popover': hyper_popover.ReadSharingDetails.new,
      'an action sheet': hyper_action_sheet.FileActions.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a dialog': keycap_dialog.DraftDetails.new,
      'a bottom sheet': keycap_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': keycap_side_sheet.InspectFile.new,
      'a popover': keycap_popover.ReadSharingDetails.new,
      'an action sheet': keycap_action_sheet.FileActions.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a dialog': lacquer_dialog.DraftDetails.new,
      'a bottom sheet': lacquer_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': lacquer_side_sheet.InspectFile.new,
      'a popover': lacquer_popover.ReadSharingDetails.new,
      'an action sheet': lacquer_action_sheet.FileActions.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a dialog': ledger_dialog.DraftDetails.new,
      'a bottom sheet': ledger_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': ledger_side_sheet.InspectFile.new,
      'a popover': ledger_popover.ReadSharingDetails.new,
      'an action sheet': ledger_action_sheet.FileActions.new,
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a dialog': material_expressive_dialog.DraftDetails.new,
      'a bottom sheet': material_expressive_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': material_expressive_side_sheet.InspectFile.new,
      'a popover': material_expressive_popover.ReadSharingDetails.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a dialog': minimal_dialog.DraftDetails.new,
      'a bottom sheet': minimal_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': minimal_side_sheet.InspectFile.new,
      'a popover': minimal_popover.ReadSharingDetails.new,
      'an action sheet': minimal_action_sheet.FileActions.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a dialog': neumorphism_dialog.DraftDetails.new,
      'a bottom sheet': neumorphism_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': neumorphism_side_sheet.InspectFile.new,
      'a popover': neumorphism_popover.ReadSharingDetails.new,
      'an action sheet': neumorphism_action_sheet.FileActions.new,
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a dialog': northern_lights_dialog.DraftDetails.new,
      'a bottom sheet': northern_lights_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': northern_lights_side_sheet.InspectFile.new,
      'a popover': northern_lights_popover.ReadSharingDetails.new,
      'an action sheet': northern_lights_action_sheet.FileActions.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a dialog': nothing_dialog.DraftDetails.new,
      'a bottom sheet': nothing_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': nothing_side_sheet.InspectFile.new,
      'a popover': nothing_popover.ReadSharingDetails.new,
      'an action sheet': nothing_action_sheet.FileActions.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a dialog': one_ui_dialog.DraftDetails.new,
      'a bottom sheet': one_ui_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': one_ui_side_sheet.InspectFile.new,
      'a popover': one_ui_popover.ReadSharingDetails.new,
      'an action sheet': one_ui_action_sheet.FileActions.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a dialog': pixel_art_dialog.DraftDetails.new,
      'a bottom sheet': pixel_art_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': pixel_art_side_sheet.InspectFile.new,
      'a popover': pixel_art_popover.ReadSharingDetails.new,
      'an action sheet': pixel_art_action_sheet.FileActions.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a dialog': polariscope_dialog.DraftDetails.new,
      'a bottom sheet': polariscope_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': polariscope_side_sheet.InspectFile.new,
      'a popover': polariscope_popover.ReadSharingDetails.new,
      'an action sheet': polariscope_action_sheet.FileActions.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a dialog': retro_desktop_dialog.DraftDetails.new,
      'a bottom sheet': retro_desktop_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': retro_desktop_side_sheet.InspectFile.new,
      'a popover': retro_desktop_popover.ReadSharingDetails.new,
      'an action sheet': retro_desktop_action_sheet.FileActions.new,
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a dialog': sketch_dialog.DraftDetails.new,
      'a bottom sheet': sketch_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': sketch_side_sheet.InspectFile.new,
      'a popover': sketch_popover.ReadSharingDetails.new,
      'an action sheet': sketch_action_sheet.FileActions.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a dialog': spectrum_dialog.DraftDetails.new,
      'a bottom sheet': spectrum_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': spectrum_side_sheet.InspectFile.new,
      'a popover': spectrum_popover.ReadSharingDetails.new,
      'an action sheet': spectrum_action_sheet.FileActions.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a dialog': mac_os_9_dialog.DraftDetails.new,
      'a bottom sheet': mac_os_9_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': mac_os_9_side_sheet.InspectFile.new,
      'a popover': mac_os_9_popover.ReadSharingDetails.new,
      'an action sheet': mac_os_9_action_sheet.FileActions.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a dialog': streamline_dialog.DraftDetails.new,
      'a bottom sheet': streamline_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': streamline_side_sheet.InspectFile.new,
      'a popover': streamline_popover.ReadSharingDetails.new,
      'an action sheet': streamline_action_sheet.FileActions.new,
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'a dialog': studio_dialog.DraftDetails.new,
      'a bottom sheet': studio_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': studio_side_sheet.InspectFile.new,
      'a popover': studio_popover.ReadSharingDetails.new,
      'an action sheet': studio_action_sheet.FileActions.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a dialog': terminal_dialog.DraftDetails.new,
      'a bottom sheet': terminal_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': terminal_side_sheet.InspectFile.new,
      'a popover': terminal_popover.ReadSharingDetails.new,
      'an action sheet': terminal_action_sheet.FileActions.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a dialog': weui_dialog.DraftDetails.new,
      'a bottom sheet': weui_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': weui_side_sheet.InspectFile.new,
      'a popover': weui_popover.ReadSharingDetails.new,
      'an action sheet': weui_action_sheet.FileActions.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a dialog': windows_95_dialog.DraftDetails.new,
      'a bottom sheet': windows_95_bottom_sheet.ReadDeliveryNote.new,
      'a side sheet': windows_95_side_sheet.InspectFile.new,
      'a popover': windows_95_popover.ReadSharingDetails.new,
      'an action sheet': windows_95_action_sheet.FileActions.new,
    },
  ),
};

const _names = {
  'a dialog': 'Draft details',
  'a bottom sheet': 'Delivery note',
  'a side sheet': 'File details',
  'a popover': 'Sharing details',
  'an action sheet': 'File actions',
};

void main() {
  for (final MapEntry(key: look, value: (wrap, parts)) in _looks.entries) {
    group(look, () {
      testOpensHeard(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        opens: {
          for (final MapEntry(key: what, value: part) in parts.entries)
            // Expressive's takes no title, and says what it is, as Material's.
            what: (
              part,
              look == 'material_expressive' && what == 'a bottom sheet'
                  ? 'Bottom Sheet'
                  : _names[what]!,
            ),
        },
        // WeUI's is a menu there.
        onPhones: look == 'weui' ? const {'an action sheet'} : const {},
      );
    });
  }
}
