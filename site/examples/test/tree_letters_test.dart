// A typed letter goes to the row of a tree that starts with it, in every look that
// has a tree.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/typed_letters.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/tree-view/ant/browse_folders.dart'
    as ant_tree_view;
import 'package:design_system_examples/components/tree-view/appliance/browse_folders.dart'
    as appliance_tree_view;
import 'package:design_system_examples/components/tree-view/brutal/browse_folders.dart'
    as brutal_tree_view;
import 'package:design_system_examples/components/tree-view/carbon/browse_folders.dart'
    as carbon_tree_view;
import 'package:design_system_examples/components/tree-view/civic/browse_folders.dart'
    as civic_tree_view;
import 'package:design_system_examples/components/tree-view/clay/browse_folders.dart'
    as clay_tree_view;
import 'package:design_system_examples/components/tree-view/comic/browse_folders.dart'
    as comic_tree_view;
import 'package:design_system_examples/components/tree-view/cyberdeck/browse_folders.dart'
    as cyberdeck_tree_view;
import 'package:design_system_examples/components/tree-view/fluent2/browse_folders.dart'
    as fluent2_tree_view;
import 'package:design_system_examples/components/tree-view/frosted/browse_folders.dart'
    as frosted_tree_view;
import 'package:design_system_examples/components/tree-view/gloss/browse_folders.dart'
    as gloss_tree_view;
import 'package:design_system_examples/components/tree-view/hologram/browse_folders.dart'
    as hologram_tree_view;
import 'package:design_system_examples/components/tree-view/hyper/browse_folders.dart'
    as hyper_tree_view;
import 'package:design_system_examples/components/tree-view/keycap/browse_folders.dart'
    as keycap_tree_view;
import 'package:design_system_examples/components/tree-view/lacquer/browse_folders.dart'
    as lacquer_tree_view;
import 'package:design_system_examples/components/tree-view/minimal/browse_folders.dart'
    as minimal_tree_view;
import 'package:design_system_examples/components/tree-view/neumorphism/browse_folders.dart'
    as neumorphism_tree_view;
import 'package:design_system_examples/components/tree-view/northern_lights/browse_folders.dart'
    as northern_lights_tree_view;
import 'package:design_system_examples/components/tree-view/nothing/browse_folders.dart'
    as nothing_tree_view;
import 'package:design_system_examples/components/tree-view/one_ui/browse_folders.dart'
    as one_ui_tree_view;
import 'package:design_system_examples/components/tree-view/pixel_art/browse_folders.dart'
    as pixel_art_tree_view;
import 'package:design_system_examples/components/tree-view/polariscope/browse_folders.dart'
    as polariscope_tree_view;
import 'package:design_system_examples/components/tree-view/retro_desktop/browse_folders.dart'
    as retro_desktop_tree_view;
import 'package:design_system_examples/components/tree-view/sketch/browse_folders.dart'
    as sketch_tree_view;
import 'package:design_system_examples/components/tree-view/spectrum/browse_folders.dart'
    as spectrum_tree_view;
import 'package:design_system_examples/components/tree-view/mac_os_9/browse_folders.dart'
    as mac_os_9_tree_view;
import 'package:design_system_examples/components/tree-view/streamline/browse_folders.dart'
    as streamline_tree_view;
import 'package:design_system_examples/components/tree-view/studio/browse_folders.dart'
    as studio_tree_view;
import 'package:design_system_examples/components/tree-view/terminal/browse_folders.dart'
    as terminal_tree_view;
import 'package:design_system_examples/components/tree-view/weui/browse_folders.dart'
    as weui_tree_view;
import 'package:design_system_examples/components/tree-view/windows_95/browse_folders.dart'
    as windows_95_tree_view;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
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

final Map<String, (_Wrap, ValueGetter<Widget>)> _looks = {
  'ant': (ant.wrapLook, ant_tree_view.BrowseFolders.new),
  'appliance': (appliance.wrapLook, appliance_tree_view.BrowseFolders.new),
  'brutal': (brutal.wrapLook, brutal_tree_view.BrowseFolders.new),
  'carbon': (carbon.wrapLook, carbon_tree_view.BrowseFolders.new),
  'civic': (civic.wrapLook, civic_tree_view.BrowseFolders.new),
  'clay': (clay.wrapLook, clay_tree_view.BrowseFolders.new),
  'comic': (comic.wrapLook, comic_tree_view.BrowseFolders.new),
  'cyberdeck': (cyberdeck.wrapLook, cyberdeck_tree_view.BrowseFolders.new),
  'fluent2': (fluent2.wrapLook, fluent2_tree_view.BrowseFolders.new),
  'frosted': (frosted.wrapLook, frosted_tree_view.BrowseFolders.new),
  'gloss': (gloss.wrapLook, gloss_tree_view.BrowseFolders.new),
  'hologram': (hologram.wrapLook, hologram_tree_view.BrowseFolders.new),
  'hyper': (hyper.wrapLook, hyper_tree_view.BrowseFolders.new),
  'keycap': (keycap.wrapLook, keycap_tree_view.BrowseFolders.new),
  'lacquer': (lacquer.wrapLook, lacquer_tree_view.BrowseFolders.new),
  'minimal': (minimal.wrapLook, minimal_tree_view.BrowseFolders.new),
  'neumorphism': (
    neumorphism.wrapLook,
    neumorphism_tree_view.BrowseFolders.new,
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    northern_lights_tree_view.BrowseFolders.new,
  ),
  'nothing': (nothing.wrapLook, nothing_tree_view.BrowseFolders.new),
  'one_ui': (one_ui.wrapLook, one_ui_tree_view.BrowseFolders.new),
  'pixel_art': (pixel_art.wrapLook, pixel_art_tree_view.BrowseFolders.new),
  'polariscope': (
    polariscope.wrapLook,
    polariscope_tree_view.BrowseFolders.new,
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    retro_desktop_tree_view.BrowseFolders.new,
  ),
  'sketch': (sketch.wrapLook, sketch_tree_view.BrowseFolders.new),
  'spectrum': (spectrum.wrapLook, spectrum_tree_view.BrowseFolders.new),
  'mac_os_9': (mac_os_9.wrapLook, mac_os_9_tree_view.BrowseFolders.new),
  'streamline': (streamline.wrapLook, streamline_tree_view.BrowseFolders.new),
  'studio': (studio.wrapLook, studio_tree_view.BrowseFolders.new),
  'terminal': (terminal.wrapLook, terminal_tree_view.BrowseFolders.new),
  'weui': (weui.wrapLook, weui_tree_view.BrowseFolders.new),
  'windows_95': (windows_95.wrapLook, windows_95_tree_view.BrowseFolders.new),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, tree)) in _looks.entries) {
    group(look, () {
      testTreeLetters(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        // The example has the folders of the check.
        tree: (folder, inside) => tree(),
      );
    });
  }
}
