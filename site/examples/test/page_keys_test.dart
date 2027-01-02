// Page Up, Page Down, Home and End scroll a page of every look, on iOS the arrow
// keys too. Material's and Cupertino's pages are Flutter's own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/page_keys.dart';

import 'package:appliance_ui/appliance_ui.dart' show ApplianceScreen;
import 'package:brutal_ui/brutal_ui.dart' show BrutalScreen;
import 'package:carbon_ui/carbon_ui.dart' show CarbonScreen;
import 'package:civic_ui/civic_ui.dart' show CivicScaffold;
import 'package:clay_ui/clay_ui.dart' show ClayScreen;
import 'package:comic_ui/comic_ui.dart' show ComicScaffold;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' show CyberdeckScreen;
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2Scaffold;
import 'package:frosted_ui/frosted_ui.dart' show FrostedScaffold;
import 'package:gloss_ui/gloss_ui.dart' show GlossScreen;
import 'package:keycap_ui/keycap_ui.dart' show KeycapScreen;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerScreen;
import 'package:ledger_ui/ledger_ui.dart' show LedgerScreen;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    show ExpressiveScaffold;
import 'package:minimal_ui/minimal_ui.dart' show MinimalScaffold;
import 'package:neumorphism_ui/neumorphism_ui.dart' show NeumorphicScaffold;
import 'package:one_design_ui/one_design_ui.dart' show OneScreen;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show RetroDesktopScaffold;
import 'package:sketch_ui/sketch_ui.dart' show SketchScreen;
import 'package:studio_ui/studio_ui.dart' show StudioScreen;
import 'package:terminal_ui/terminal_ui.dart' show TermScreen;

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);
typedef _Page = Widget Function(Widget content);

// The looks whose app or page route has the keys, under any page.
Widget _plain(Widget content) => SingleChildScrollView(child: content);

final Map<String, (_Wrap, _Page)> _looks = {
  'ant': (ant.wrapLook, _plain),
  'appliance': (
    appliance.wrapLook,
    (content) => ApplianceScreen(body: content),
  ),
  'brutal': (brutal.wrapLook, (content) => BrutalScreen(body: content)),
  'carbon': (carbon.wrapLook, (content) => CarbonScreen(body: content)),
  'civic': (civic.wrapLook, (content) => CivicScaffold(body: _plain(content))),
  'clay': (clay.wrapLook, (content) => ClayScreen(body: content)),
  'comic': (comic.wrapLook, (content) => ComicScaffold(body: content)),
  'cyberdeck': (
    cyberdeck.wrapLook,
    (content) => CyberdeckScreen(body: content),
  ),
  'fluent2': (fluent2.wrapLook, (content) => Fluent2Scaffold(body: content)),
  'frosted': (frosted.wrapLook, (content) => FrostedScaffold(body: content)),
  'gloss': (gloss.wrapLook, (content) => GlossScreen(body: content)),
  'hologram': (hologram.wrapLook, _plain),
  'hyper': (hyper.wrapLook, _plain),
  'keycap': (keycap.wrapLook, (content) => KeycapScreen(body: content)),
  'lacquer': (lacquer.wrapLook, (content) => LacquerScreen(body: content)),
  'ledger': (ledger.wrapLook, (content) => LedgerScreen(body: content)),
  'material_expressive': (
    material_expressive.wrapLook,
    (content) => ExpressiveScaffold(body: content),
  ),
  'minimal': (minimal.wrapLook, (content) => MinimalScaffold(body: content)),
  'neumorphism': (
    neumorphism.wrapLook,
    (content) => NeumorphicScaffold(body: content),
  ),
  'northern_lights': (northern_lights.wrapLook, _plain),
  'nothing': (nothing.wrapLook, _plain),
  'one_ui': (
    one_ui.wrapLook,
    (content) => OneScreen(slivers: [SliverToBoxAdapter(child: content)]),
  ),
  'pixel_art': (pixel_art.wrapLook, _plain),
  'polariscope': (polariscope.wrapLook, _plain),
  'retro_desktop': (
    retro_desktop.wrapLook,
    (content) => RetroDesktopScaffold(body: content),
  ),
  'sketch': (sketch.wrapLook, (content) => SketchScreen(body: content)),
  'spectrum': (spectrum.wrapLook, _plain),
  'mac_os_9': (mac_os_9.wrapLook, _plain),
  'streamline': (streamline.wrapLook, _plain),
  'studio': (studio.wrapLook, (content) => StudioScreen(body: content)),
  'terminal': (
    terminal.wrapLook,
    (content) => TermScreen(title: const Text('Tides'), body: content),
  ),
  'weui': (weui.wrapLook, _plain),
  'windows_95': (windows_95.wrapLook, _plain),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, page)) in _looks.entries) {
    group(look, () {
      testPageKeys(
        app: (home) => wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          home,
        ),
        page: page,
      );
    });
  }
}
