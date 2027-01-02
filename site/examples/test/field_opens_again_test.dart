// A press on a field opens its list again after Escape, in every look: a combobox
// and a field for tags, with a finger and with a mouse. The field says whether the
// list is open. Material's is Flutter's own.
// The tags of Hologram and Streamline have no text field, and Liquid Glass's list
// opens as words are typed.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/escape.dart';
import 'package:ui_core_test/open_closed.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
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
import 'package:design_system_examples/components/combobox/polariscope/find_city.dart'
    as polariscope_combobox;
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
import 'package:design_system_examples/components/combobox/windows_95/find_city.dart'
    as windows_95_combobox;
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
import 'package:design_system_examples/components/multi-select/polariscope/tag_draft.dart'
    as polariscope_multi_select;
import 'package:design_system_examples/components/multi-select/sketch/tag_draft.dart'
    as sketch_multi_select;
import 'package:design_system_examples/components/multi-select/spectrum/tag_draft.dart'
    as spectrum_multi_select;
import 'package:design_system_examples/components/multi-select/mac_os_9/tag_draft.dart'
    as mac_os_9_multi_select;
import 'package:design_system_examples/components/multi-select/studio/tag_draft.dart'
    as studio_multi_select;
import 'package:design_system_examples/components/multi-select/terminal/tag_draft.dart'
    as terminal_multi_select;
import 'package:design_system_examples/components/multi-select/weui/tag_draft.dart'
    as weui_multi_select;
import 'package:design_system_examples/components/multi-select/windows_95/tag_draft.dart'
    as windows_95_multi_select;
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
      'a field for tags': ant_multi_select.TagDraft.new,
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a combobox': appliance_combobox.FindCity.new,
      'a field for tags': appliance_multi_select.TagDraft.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a combobox': brutal_combobox.FindCity.new,
      'a field for tags': brutal_multi_select.TagDraft.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a combobox': carbon_combobox.FindCity.new,
      'a field for tags': carbon_multi_select.TagDraft.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a combobox': civic_combobox.FindCity.new,
      'a field for tags': civic_multi_select.TagDraft.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a combobox': clay_combobox.FindCity.new,
      'a field for tags': clay_multi_select.TagDraft.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'a combobox': comic_combobox.FindCity.new,
      'a field for tags': comic_multi_select.TagDraft.new,
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a combobox': cyberdeck_combobox.FindCity.new,
      'a field for tags': cyberdeck_multi_select.TagDraft.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a combobox': fluent2_combobox.FindCity.new,
      'a field for tags': fluent2_multi_select.TagDraft.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a combobox': frosted_combobox.FindCity.new,
      'a field for tags': frosted_multi_select.TagDraft.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a combobox': gloss_combobox.FindCity.new,
      'a field for tags': gloss_multi_select.TagDraft.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {'a combobox': hologram_combobox.FindCity.new},
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a combobox': hyper_combobox.FindCity.new,
      'a field for tags': hyper_multi_select.TagDraft.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a combobox': keycap_combobox.FindCity.new,
      'a field for tags': keycap_multi_select.TagDraft.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a combobox': lacquer_combobox.FindCity.new,
      'a field for tags': lacquer_multi_select.TagDraft.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a combobox': ledger_combobox.FindCity.new,
      'a field for tags': ledger_multi_select.TagDraft.new,
    },
  ),
  'liquid_glass': (
    liquid_glass.wrapLook,
    {'a combobox': liquid_glass_combobox.FindCity.new},
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a combobox': material_expressive_combobox.FindCity.new,
      'a field for tags': material_expressive_multi_select.TagDraft.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a combobox': minimal_combobox.FindCity.new,
      'a field for tags': minimal_multi_select.TagDraft.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'a combobox': neumorphism_combobox.FindCity.new,
      'a field for tags': neumorphism_multi_select.TagDraft.new,
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a combobox': northern_lights_combobox.FindCity.new,
      'a field for tags': northern_lights_multi_select.TagDraft.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a combobox': nothing_combobox.FindCity.new,
      'a field for tags': nothing_multi_select.TagDraft.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a combobox': one_ui_combobox.FindCity.new,
      'a field for tags': one_ui_multi_select.TagDraft.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a combobox': pixel_art_combobox.FindCity.new,
      'a field for tags': pixel_art_multi_select.TagDraft.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a combobox': polariscope_combobox.FindCity.new,
      'a field for tags': polariscope_multi_select.TagDraft.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {'a combobox': retro_desktop_combobox.FindCity.new},
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a combobox': sketch_combobox.FindCity.new,
      'a field for tags': sketch_multi_select.TagDraft.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a combobox': spectrum_combobox.FindCity.new,
      'a field for tags': spectrum_multi_select.TagDraft.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a combobox': mac_os_9_combobox.FindCity.new,
      'a field for tags': mac_os_9_multi_select.TagDraft.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {'a combobox': streamline_combobox.FindCity.new},
  ),
  'studio': (
    studio.wrapLook,
    {
      'a combobox': studio_combobox.FindCity.new,
      'a field for tags': studio_multi_select.TagDraft.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a combobox': terminal_combobox.FindCity.new,
      'a field for tags': terminal_multi_select.TagDraft.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a combobox': weui_combobox.FindCity.new,
      'a field for tags': weui_multi_select.TagDraft.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a combobox': windows_95_combobox.FindCity.new,
      'a field for tags': windows_95_multi_select.TagDraft.new,
    },
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, fields)) in _looks.entries) {
    group(look, () {
      Widget app(Widget home) => wrap(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => child!,
        home,
      );
      testFieldOpensAgain(app: app, fields: fields);
      testFieldOpenAndClosed(app: app, fields: fields);
    });
  }
}
