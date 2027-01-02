// In every look, the list of a field, a dialog, an action sheet and a command palette go as they came: with a movement if
// they came with one, and without standing still first. Material's and Cupertino's are Flutter's own.
//
// Not here: Polariscope's combobox and field with tags. Their lists come and go at once; only the colours of the marked
// row settle after it has come. Nor Liquid Glass's field with tags, which opens its list only once something is typed, nor
// the lists and the action sheet of `windows_95`, which slide open and are gone at once, as on the computers it follows.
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
import 'package:design_system_examples/components/action-sheet/ant/file_actions.dart'
    as ant_action_sheet;
import 'package:design_system_examples/components/action-sheet/appliance/file_actions.dart'
    as appliance_action_sheet;
import 'package:design_system_examples/components/action-sheet/brutal/file_actions.dart'
    as brutal_action_sheet;
import 'package:design_system_examples/components/action-sheet/carbon/file_actions.dart'
    as carbon_action_sheet;
import 'package:design_system_examples/components/action-sheet/civic/file_actions.dart'
    as civic_action_sheet;
import 'package:design_system_examples/components/action-sheet/clay/file_actions.dart'
    as clay_action_sheet;
import 'package:design_system_examples/components/action-sheet/comic/file_actions.dart'
    as comic_action_sheet;
import 'package:design_system_examples/components/action-sheet/cyberdeck/file_actions.dart'
    as cyberdeck_action_sheet;
import 'package:design_system_examples/components/action-sheet/fluent2/file_actions.dart'
    as fluent2_action_sheet;
import 'package:design_system_examples/components/action-sheet/frosted/file_actions.dart'
    as frosted_action_sheet;
import 'package:design_system_examples/components/action-sheet/gloss/file_actions.dart'
    as gloss_action_sheet;
import 'package:design_system_examples/components/action-sheet/hologram/file_actions.dart'
    as hologram_action_sheet;
import 'package:design_system_examples/components/action-sheet/hyper/file_actions.dart'
    as hyper_action_sheet;
import 'package:design_system_examples/components/action-sheet/keycap/file_actions.dart'
    as keycap_action_sheet;
import 'package:design_system_examples/components/action-sheet/lacquer/file_actions.dart'
    as lacquer_action_sheet;
import 'package:design_system_examples/components/action-sheet/ledger/file_actions.dart'
    as ledger_action_sheet;
import 'package:design_system_examples/components/action-sheet/liquid_glass/file_actions.dart'
    as liquid_glass_action_sheet;
import 'package:design_system_examples/components/action-sheet/minimal/file_actions.dart'
    as minimal_action_sheet;
import 'package:design_system_examples/components/action-sheet/neumorphism/file_actions.dart'
    as neumorphism_action_sheet;
import 'package:design_system_examples/components/action-sheet/northern_lights/file_actions.dart'
    as northern_lights_action_sheet;
import 'package:design_system_examples/components/action-sheet/nothing/file_actions.dart'
    as nothing_action_sheet;
import 'package:design_system_examples/components/action-sheet/one_ui/file_actions.dart'
    as one_ui_action_sheet;
import 'package:design_system_examples/components/action-sheet/pixel_art/file_actions.dart'
    as pixel_art_action_sheet;
import 'package:design_system_examples/components/action-sheet/polariscope/file_actions.dart'
    as polariscope_action_sheet;
import 'package:design_system_examples/components/action-sheet/retro_desktop/file_actions.dart'
    as retro_desktop_action_sheet;
import 'package:design_system_examples/components/action-sheet/sketch/file_actions.dart'
    as sketch_action_sheet;
import 'package:design_system_examples/components/action-sheet/spectrum/file_actions.dart'
    as spectrum_action_sheet;
import 'package:design_system_examples/components/action-sheet/mac_os_9/file_actions.dart'
    as mac_os_9_action_sheet;
import 'package:design_system_examples/components/action-sheet/streamline/file_actions.dart'
    as streamline_action_sheet;
import 'package:design_system_examples/components/action-sheet/studio/file_actions.dart'
    as studio_action_sheet;
import 'package:design_system_examples/components/action-sheet/terminal/file_actions.dart'
    as terminal_action_sheet;
import 'package:design_system_examples/components/action-sheet/weui/file_actions.dart'
    as weui_action_sheet;
import 'package:design_system_examples/components/combobox/ant/find_city.dart'
    as ant_combobox;
import 'package:design_system_examples/components/combobox/appliance/find_city.dart'
    as appliance_combobox;
import 'package:design_system_examples/components/combobox/brutal/find_city.dart'
    as brutal_combobox;
import 'package:design_system_examples/components/combobox/carbon/find_city.dart'
    as carbon_combobox;
import 'package:design_system_examples/components/combobox/civic/find_city.dart'
    as civic_combobox;
import 'package:design_system_examples/components/combobox/clay/find_city.dart'
    as clay_combobox;
import 'package:design_system_examples/components/combobox/comic/find_city.dart'
    as comic_combobox;
import 'package:design_system_examples/components/combobox/cyberdeck/find_city.dart'
    as cyberdeck_combobox;
import 'package:design_system_examples/components/combobox/fluent2/find_city.dart'
    as fluent2_combobox;
import 'package:design_system_examples/components/combobox/frosted/find_city.dart'
    as frosted_combobox;
import 'package:design_system_examples/components/combobox/gloss/find_city.dart'
    as gloss_combobox;
import 'package:design_system_examples/components/combobox/hologram/find_city.dart'
    as hologram_combobox;
import 'package:design_system_examples/components/combobox/hyper/find_city.dart'
    as hyper_combobox;
import 'package:design_system_examples/components/combobox/keycap/find_city.dart'
    as keycap_combobox;
import 'package:design_system_examples/components/combobox/lacquer/find_city.dart'
    as lacquer_combobox;
import 'package:design_system_examples/components/combobox/ledger/find_city.dart'
    as ledger_combobox;
import 'package:design_system_examples/components/combobox/liquid_glass/find_city.dart'
    as liquid_glass_combobox;
import 'package:design_system_examples/components/combobox/material_expressive/find_city.dart'
    as material_expressive_combobox;
import 'package:design_system_examples/components/combobox/minimal/find_city.dart'
    as minimal_combobox;
import 'package:design_system_examples/components/combobox/neumorphism/find_city.dart'
    as neumorphism_combobox;
import 'package:design_system_examples/components/combobox/northern_lights/find_city.dart'
    as northern_lights_combobox;
import 'package:design_system_examples/components/combobox/nothing/find_city.dart'
    as nothing_combobox;
import 'package:design_system_examples/components/combobox/one_ui/find_city.dart'
    as one_ui_combobox;
import 'package:design_system_examples/components/combobox/pixel_art/find_city.dart'
    as pixel_art_combobox;
import 'package:design_system_examples/components/combobox/retro_desktop/find_city.dart'
    as retro_desktop_combobox;
import 'package:design_system_examples/components/combobox/sketch/find_city.dart'
    as sketch_combobox;
import 'package:design_system_examples/components/combobox/spectrum/find_city.dart'
    as spectrum_combobox;
import 'package:design_system_examples/components/combobox/mac_os_9/find_city.dart'
    as mac_os_9_combobox;
import 'package:design_system_examples/components/combobox/streamline/find_city.dart'
    as streamline_combobox;
import 'package:design_system_examples/components/combobox/studio/find_city.dart'
    as studio_combobox;
import 'package:design_system_examples/components/combobox/terminal/find_city.dart'
    as terminal_combobox;
import 'package:design_system_examples/components/combobox/weui/find_city.dart'
    as weui_combobox;
import 'package:design_system_examples/components/command-palette/ant/find_command.dart'
    as ant_command_palette;
import 'package:design_system_examples/components/command-palette/appliance/find_command.dart'
    as appliance_command_palette;
import 'package:design_system_examples/components/command-palette/brutal/find_command.dart'
    as brutal_command_palette;
import 'package:design_system_examples/components/command-palette/carbon/find_command.dart'
    as carbon_command_palette;
import 'package:design_system_examples/components/command-palette/civic/find_command.dart'
    as civic_command_palette;
import 'package:design_system_examples/components/command-palette/clay/find_command.dart'
    as clay_command_palette;
import 'package:design_system_examples/components/command-palette/comic/find_command.dart'
    as comic_command_palette;
import 'package:design_system_examples/components/command-palette/cyberdeck/find_command.dart'
    as cyberdeck_command_palette;
import 'package:design_system_examples/components/command-palette/frosted/find_command.dart'
    as frosted_command_palette;
import 'package:design_system_examples/components/command-palette/gloss/find_command.dart'
    as gloss_command_palette;
import 'package:design_system_examples/components/command-palette/hologram/find_command.dart'
    as hologram_command_palette;
import 'package:design_system_examples/components/command-palette/hyper/find_command.dart'
    as hyper_command_palette;
import 'package:design_system_examples/components/command-palette/keycap/find_command.dart'
    as keycap_command_palette;
import 'package:design_system_examples/components/command-palette/lacquer/find_command.dart'
    as lacquer_command_palette;
import 'package:design_system_examples/components/command-palette/ledger/find_command.dart'
    as ledger_command_palette;
import 'package:design_system_examples/components/command-palette/liquid_glass/find_command.dart'
    as liquid_glass_command_palette;
import 'package:design_system_examples/components/command-palette/minimal/find_command.dart'
    as minimal_command_palette;
import 'package:design_system_examples/components/command-palette/neumorphism/find_command.dart'
    as neumorphism_command_palette;
import 'package:design_system_examples/components/command-palette/northern_lights/find_command.dart'
    as northern_lights_command_palette;
import 'package:design_system_examples/components/command-palette/nothing/find_command.dart'
    as nothing_command_palette;
import 'package:design_system_examples/components/command-palette/one_ui/find_command.dart'
    as one_ui_command_palette;
import 'package:design_system_examples/components/command-palette/pixel_art/find_command.dart'
    as pixel_art_command_palette;
import 'package:design_system_examples/components/command-palette/polariscope/find_command.dart'
    as polariscope_command_palette;
import 'package:design_system_examples/components/command-palette/sketch/find_command.dart'
    as sketch_command_palette;
import 'package:design_system_examples/components/command-palette/spectrum/find_command.dart'
    as spectrum_command_palette;
import 'package:design_system_examples/components/command-palette/mac_os_9/find_command.dart'
    as mac_os_9_command_palette;
import 'package:design_system_examples/components/command-palette/streamline/find_command.dart'
    as streamline_command_palette;
import 'package:design_system_examples/components/command-palette/studio/find_command.dart'
    as studio_command_palette;
import 'package:design_system_examples/components/command-palette/terminal/find_command.dart'
    as terminal_command_palette;
import 'package:design_system_examples/components/command-palette/weui/find_command.dart'
    as weui_command_palette;
import 'package:design_system_examples/components/command-palette/windows_95/find_command.dart'
    as windows_95_command_palette;
import 'package:design_system_examples/components/dialog/ant/draft_details.dart'
    as ant_dialog;
import 'package:design_system_examples/components/dialog/appliance/draft_details.dart'
    as appliance_dialog;
import 'package:design_system_examples/components/dialog/brutal/draft_details.dart'
    as brutal_dialog;
import 'package:design_system_examples/components/dialog/carbon/draft_details.dart'
    as carbon_dialog;
import 'package:design_system_examples/components/dialog/civic/draft_details.dart'
    as civic_dialog;
import 'package:design_system_examples/components/dialog/clay/draft_details.dart'
    as clay_dialog;
import 'package:design_system_examples/components/dialog/comic/draft_details.dart'
    as comic_dialog;
import 'package:design_system_examples/components/dialog/cyberdeck/draft_details.dart'
    as cyberdeck_dialog;
import 'package:design_system_examples/components/dialog/fluent2/draft_details.dart'
    as fluent2_dialog;
import 'package:design_system_examples/components/dialog/frosted/draft_details.dart'
    as frosted_dialog;
import 'package:design_system_examples/components/dialog/gloss/draft_details.dart'
    as gloss_dialog;
import 'package:design_system_examples/components/dialog/hologram/draft_details.dart'
    as hologram_dialog;
import 'package:design_system_examples/components/dialog/hyper/draft_details.dart'
    as hyper_dialog;
import 'package:design_system_examples/components/dialog/keycap/draft_details.dart'
    as keycap_dialog;
import 'package:design_system_examples/components/dialog/lacquer/draft_details.dart'
    as lacquer_dialog;
import 'package:design_system_examples/components/dialog/ledger/draft_details.dart'
    as ledger_dialog;
import 'package:design_system_examples/components/dialog/liquid_glass/draft_details.dart'
    as liquid_glass_dialog;
import 'package:design_system_examples/components/dialog/material_expressive/draft_details.dart'
    as material_expressive_dialog;
import 'package:design_system_examples/components/dialog/minimal/draft_details.dart'
    as minimal_dialog;
import 'package:design_system_examples/components/dialog/neumorphism/draft_details.dart'
    as neumorphism_dialog;
import 'package:design_system_examples/components/dialog/northern_lights/draft_details.dart'
    as northern_lights_dialog;
import 'package:design_system_examples/components/dialog/nothing/draft_details.dart'
    as nothing_dialog;
import 'package:design_system_examples/components/dialog/one_ui/draft_details.dart'
    as one_ui_dialog;
import 'package:design_system_examples/components/dialog/pixel_art/draft_details.dart'
    as pixel_art_dialog;
import 'package:design_system_examples/components/dialog/polariscope/draft_details.dart'
    as polariscope_dialog;
import 'package:design_system_examples/components/dialog/retro_desktop/draft_details.dart'
    as retro_desktop_dialog;
import 'package:design_system_examples/components/dialog/sketch/draft_details.dart'
    as sketch_dialog;
import 'package:design_system_examples/components/dialog/spectrum/draft_details.dart'
    as spectrum_dialog;
import 'package:design_system_examples/components/dialog/mac_os_9/draft_details.dart'
    as mac_os_9_dialog;
import 'package:design_system_examples/components/dialog/streamline/draft_details.dart'
    as streamline_dialog;
import 'package:design_system_examples/components/dialog/studio/draft_details.dart'
    as studio_dialog;
import 'package:design_system_examples/components/dialog/terminal/draft_details.dart'
    as terminal_dialog;
import 'package:design_system_examples/components/dialog/weui/draft_details.dart'
    as weui_dialog;
import 'package:design_system_examples/components/dialog/windows_95/draft_details.dart'
    as windows_95_dialog;
import 'package:design_system_examples/components/multi-select/ant/tag_draft.dart'
    as ant_multi_select;
import 'package:design_system_examples/components/multi-select/appliance/tag_draft.dart'
    as appliance_multi_select;
import 'package:design_system_examples/components/multi-select/brutal/tag_draft.dart'
    as brutal_multi_select;
import 'package:design_system_examples/components/multi-select/carbon/tag_draft.dart'
    as carbon_multi_select;
import 'package:design_system_examples/components/multi-select/civic/tag_draft.dart'
    as civic_multi_select;
import 'package:design_system_examples/components/multi-select/clay/tag_draft.dart'
    as clay_multi_select;
import 'package:design_system_examples/components/multi-select/comic/tag_draft.dart'
    as comic_multi_select;
import 'package:design_system_examples/components/multi-select/cyberdeck/tag_draft.dart'
    as cyberdeck_multi_select;
import 'package:design_system_examples/components/multi-select/fluent2/tag_draft.dart'
    as fluent2_multi_select;
import 'package:design_system_examples/components/multi-select/frosted/tag_draft.dart'
    as frosted_multi_select;
import 'package:design_system_examples/components/multi-select/gloss/tag_draft.dart'
    as gloss_multi_select;
import 'package:design_system_examples/components/multi-select/hologram/tag_draft.dart'
    as hologram_multi_select;
import 'package:design_system_examples/components/multi-select/hyper/tag_draft.dart'
    as hyper_multi_select;
import 'package:design_system_examples/components/multi-select/keycap/tag_draft.dart'
    as keycap_multi_select;
import 'package:design_system_examples/components/multi-select/lacquer/tag_draft.dart'
    as lacquer_multi_select;
import 'package:design_system_examples/components/multi-select/ledger/tag_draft.dart'
    as ledger_multi_select;
import 'package:design_system_examples/components/multi-select/material_expressive/tag_draft.dart'
    as material_expressive_multi_select;
import 'package:design_system_examples/components/multi-select/minimal/tag_draft.dart'
    as minimal_multi_select;
import 'package:design_system_examples/components/multi-select/neumorphism/tag_draft.dart'
    as neumorphism_multi_select;
import 'package:design_system_examples/components/multi-select/northern_lights/tag_draft.dart'
    as northern_lights_multi_select;
import 'package:design_system_examples/components/multi-select/nothing/tag_draft.dart'
    as nothing_multi_select;
import 'package:design_system_examples/components/multi-select/one_ui/tag_draft.dart'
    as one_ui_multi_select;
import 'package:design_system_examples/components/multi-select/pixel_art/tag_draft.dart'
    as pixel_art_multi_select;
import 'package:design_system_examples/components/multi-select/sketch/tag_draft.dart'
    as sketch_multi_select;
import 'package:design_system_examples/components/multi-select/spectrum/tag_draft.dart'
    as spectrum_multi_select;
import 'package:design_system_examples/components/multi-select/mac_os_9/tag_draft.dart'
    as mac_os_9_multi_select;
import 'package:design_system_examples/components/multi-select/streamline/tag_draft.dart'
    as streamline_multi_select;
import 'package:design_system_examples/components/multi-select/studio/tag_draft.dart'
    as studio_multi_select;
import 'package:design_system_examples/components/multi-select/terminal/tag_draft.dart'
    as terminal_multi_select;
import 'package:design_system_examples/components/multi-select/weui/tag_draft.dart'
    as weui_multi_select;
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
      'a combobox': ant_combobox.FindCity.new,
      'a field with tags': ant_multi_select.TagDraft.new,
      'a dialog': ant_dialog.DraftDetails.new,
      'an action sheet': ant_action_sheet.FileActions.new,
      'a command palette': ant_command_palette.FindCommand.new,
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a combobox': appliance_combobox.FindCity.new,
      'a field with tags': appliance_multi_select.TagDraft.new,
      'a dialog': appliance_dialog.DraftDetails.new,
      'an action sheet': appliance_action_sheet.FileActions.new,
      'a command palette': appliance_command_palette.FindCommand.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a combobox': brutal_combobox.FindCity.new,
      'a field with tags': brutal_multi_select.TagDraft.new,
      'a dialog': brutal_dialog.DraftDetails.new,
      'an action sheet': brutal_action_sheet.FileActions.new,
      'a command palette': brutal_command_palette.FindCommand.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a combobox': carbon_combobox.FindCity.new,
      'a field with tags': carbon_multi_select.TagDraft.new,
      'a dialog': carbon_dialog.DraftDetails.new,
      'an action sheet': carbon_action_sheet.FileActions.new,
      'a command palette': carbon_command_palette.FindCommand.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a combobox': civic_combobox.FindCity.new,
      'a field with tags': civic_multi_select.TagDraft.new,
      'a dialog': civic_dialog.DraftDetails.new,
      'an action sheet': civic_action_sheet.FileActions.new,
      'a command palette': civic_command_palette.FindCommand.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a combobox': clay_combobox.FindCity.new,
      'a field with tags': clay_multi_select.TagDraft.new,
      'a dialog': clay_dialog.DraftDetails.new,
      'an action sheet': clay_action_sheet.FileActions.new,
      'a command palette': clay_command_palette.FindCommand.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'a combobox': comic_combobox.FindCity.new,
      'a field with tags': comic_multi_select.TagDraft.new,
      'a dialog': comic_dialog.DraftDetails.new,
      'an action sheet': comic_action_sheet.FileActions.new,
      'a command palette': comic_command_palette.FindCommand.new,
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a combobox': cyberdeck_combobox.FindCity.new,
      'a field with tags': cyberdeck_multi_select.TagDraft.new,
      'a dialog': cyberdeck_dialog.DraftDetails.new,
      'an action sheet': cyberdeck_action_sheet.FileActions.new,
      'a command palette': cyberdeck_command_palette.FindCommand.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a combobox': fluent2_combobox.FindCity.new,
      'a field with tags': fluent2_multi_select.TagDraft.new,
      'a dialog': fluent2_dialog.DraftDetails.new,
      'an action sheet': fluent2_action_sheet.FileActions.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a combobox': frosted_combobox.FindCity.new,
      'a field with tags': frosted_multi_select.TagDraft.new,
      'a dialog': frosted_dialog.DraftDetails.new,
      'an action sheet': frosted_action_sheet.FileActions.new,
      'a command palette': frosted_command_palette.FindCommand.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a combobox': gloss_combobox.FindCity.new,
      'a field with tags': gloss_multi_select.TagDraft.new,
      'a dialog': gloss_dialog.DraftDetails.new,
      'an action sheet': gloss_action_sheet.FileActions.new,
      'a command palette': gloss_command_palette.FindCommand.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a combobox': hologram_combobox.FindCity.new,
      'a field with tags': hologram_multi_select.TagDraft.new,
      'a dialog': hologram_dialog.DraftDetails.new,
      'an action sheet': hologram_action_sheet.FileActions.new,
      'a command palette': hologram_command_palette.FindCommand.new,
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a combobox': hyper_combobox.FindCity.new,
      'a field with tags': hyper_multi_select.TagDraft.new,
      'a dialog': hyper_dialog.DraftDetails.new,
      'an action sheet': hyper_action_sheet.FileActions.new,
      'a command palette': hyper_command_palette.FindCommand.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a combobox': keycap_combobox.FindCity.new,
      'a field with tags': keycap_multi_select.TagDraft.new,
      'a dialog': keycap_dialog.DraftDetails.new,
      'an action sheet': keycap_action_sheet.FileActions.new,
      'a command palette': keycap_command_palette.FindCommand.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a combobox': lacquer_combobox.FindCity.new,
      'a field with tags': lacquer_multi_select.TagDraft.new,
      'a dialog': lacquer_dialog.DraftDetails.new,
      'an action sheet': lacquer_action_sheet.FileActions.new,
      'a command palette': lacquer_command_palette.FindCommand.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a combobox': ledger_combobox.FindCity.new,
      'a field with tags': ledger_multi_select.TagDraft.new,
      'a dialog': ledger_dialog.DraftDetails.new,
      'an action sheet': ledger_action_sheet.FileActions.new,
      'a command palette': ledger_command_palette.FindCommand.new,
    },
  ),
  'liquid_glass': (
    liquid_glass.wrapLook,
    {
      'a combobox': liquid_glass_combobox.FindCity.new,
      'a dialog': liquid_glass_dialog.DraftDetails.new,
      'an action sheet': liquid_glass_action_sheet.FileActions.new,
      'a command palette': liquid_glass_command_palette.FindCommand.new,
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a combobox': material_expressive_combobox.FindCity.new,
      'a field with tags': material_expressive_multi_select.TagDraft.new,
      'a dialog': material_expressive_dialog.DraftDetails.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a combobox': minimal_combobox.FindCity.new,
      'a field with tags': minimal_multi_select.TagDraft.new,
      'a dialog': minimal_dialog.DraftDetails.new,
      'an action sheet': minimal_action_sheet.FileActions.new,
      'a command palette': minimal_command_palette.FindCommand.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a combobox': neumorphism_combobox.FindCity.new,
      'a field with tags': neumorphism_multi_select.TagDraft.new,
      'a dialog': neumorphism_dialog.DraftDetails.new,
      'an action sheet': neumorphism_action_sheet.FileActions.new,
      'a command palette': neumorphism_command_palette.FindCommand.new,
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a combobox': northern_lights_combobox.FindCity.new,
      'a field with tags': northern_lights_multi_select.TagDraft.new,
      'a dialog': northern_lights_dialog.DraftDetails.new,
      'an action sheet': northern_lights_action_sheet.FileActions.new,
      'a command palette': northern_lights_command_palette.FindCommand.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a combobox': nothing_combobox.FindCity.new,
      'a field with tags': nothing_multi_select.TagDraft.new,
      'a dialog': nothing_dialog.DraftDetails.new,
      'an action sheet': nothing_action_sheet.FileActions.new,
      'a command palette': nothing_command_palette.FindCommand.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a combobox': one_ui_combobox.FindCity.new,
      'a field with tags': one_ui_multi_select.TagDraft.new,
      'a dialog': one_ui_dialog.DraftDetails.new,
      'an action sheet': one_ui_action_sheet.FileActions.new,
      'a command palette': one_ui_command_palette.FindCommand.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a combobox': pixel_art_combobox.FindCity.new,
      'a field with tags': pixel_art_multi_select.TagDraft.new,
      'a dialog': pixel_art_dialog.DraftDetails.new,
      'an action sheet': pixel_art_action_sheet.FileActions.new,
      'a command palette': pixel_art_command_palette.FindCommand.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a dialog': polariscope_dialog.DraftDetails.new,
      'an action sheet': polariscope_action_sheet.FileActions.new,
      'a command palette': polariscope_command_palette.FindCommand.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a combobox': retro_desktop_combobox.FindCity.new,
      'a dialog': retro_desktop_dialog.DraftDetails.new,
      'an action sheet': retro_desktop_action_sheet.FileActions.new,
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a combobox': sketch_combobox.FindCity.new,
      'a field with tags': sketch_multi_select.TagDraft.new,
      'a dialog': sketch_dialog.DraftDetails.new,
      'an action sheet': sketch_action_sheet.FileActions.new,
      'a command palette': sketch_command_palette.FindCommand.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a combobox': spectrum_combobox.FindCity.new,
      'a field with tags': spectrum_multi_select.TagDraft.new,
      'a dialog': spectrum_dialog.DraftDetails.new,
      'an action sheet': spectrum_action_sheet.FileActions.new,
      'a command palette': spectrum_command_palette.FindCommand.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a combobox': mac_os_9_combobox.FindCity.new,
      'a field with tags': mac_os_9_multi_select.TagDraft.new,
      'a dialog': mac_os_9_dialog.DraftDetails.new,
      'an action sheet': mac_os_9_action_sheet.FileActions.new,
      'a command palette': mac_os_9_command_palette.FindCommand.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a combobox': streamline_combobox.FindCity.new,
      'a field with tags': streamline_multi_select.TagDraft.new,
      'a dialog': streamline_dialog.DraftDetails.new,
      'an action sheet': streamline_action_sheet.FileActions.new,
      'a command palette': streamline_command_palette.FindCommand.new,
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'a combobox': studio_combobox.FindCity.new,
      'a field with tags': studio_multi_select.TagDraft.new,
      'a dialog': studio_dialog.DraftDetails.new,
      'an action sheet': studio_action_sheet.FileActions.new,
      'a command palette': studio_command_palette.FindCommand.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a combobox': terminal_combobox.FindCity.new,
      'a field with tags': terminal_multi_select.TagDraft.new,
      'a dialog': terminal_dialog.DraftDetails.new,
      'an action sheet': terminal_action_sheet.FileActions.new,
      'a command palette': terminal_command_palette.FindCommand.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a combobox': weui_combobox.FindCity.new,
      'a field with tags': weui_multi_select.TagDraft.new,
      'a dialog': weui_dialog.DraftDetails.new,
      'an action sheet': weui_action_sheet.FileActions.new,
      'a command palette': weui_command_palette.FindCommand.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a dialog': windows_95_dialog.DraftDetails.new,
      'a command palette': windows_95_command_palette.FindCommand.new,
    },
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
