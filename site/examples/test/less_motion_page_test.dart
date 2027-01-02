// With less motion a page opens and closes where it stands, in every look: with the
// setting of Android and the web, and with an iPhone's, which Flutter hands over
// apart from it. With an iPhone's Apple's own pages go on coming in from the side,
// and so do Liquid Glass's.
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
import 'package:design_system_examples/liquid_glass/theme.dart' as liquid_glass;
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
import 'package:ant_design_ui/ant_design_ui.dart' show AntPageRoute;
import 'package:appliance_ui/appliance_ui.dart' show AppliancePageRoute;
import 'package:brutal_ui/brutal_ui.dart' show BrutalPageRoute;
import 'package:carbon_ui/carbon_ui.dart' show CarbonPageRoute;
import 'package:civic_ui/civic_ui.dart' show CivicPageRoute;
import 'package:clay_ui/clay_ui.dart' show ClayPageRoute;
import 'package:comic_ui/comic_ui.dart' show ComicPageRoute;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' show CyberdeckPageRoute;
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2PageRoute;
import 'package:frosted_ui/frosted_ui.dart' show FrostedPageRoute;
import 'package:gloss_ui/gloss_ui.dart' show GlossPageRoute;
import 'package:hologram_ui/hologram_ui.dart' show HologramPageRoute;
import 'package:hyper_design_ui/hyper_design_ui.dart' show HyperPageRoute;
import 'package:keycap_ui/keycap_ui.dart' show KeycapPageRoute;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerPageRoute;
import 'package:ledger_ui/ledger_ui.dart' show LedgerPageRoute;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show GlassPageRoute;
import 'package:minimal_ui/minimal_ui.dart' show MinimalPageRoute;
import 'package:neumorphism_ui/neumorphism_ui.dart' show NeumorphicPageRoute;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    show AuroraPageRoute;
import 'package:nothing_ui/nothing_ui.dart' show NothingPageRoute;
import 'package:one_design_ui/one_design_ui.dart' show OnePageRoute;
import 'package:pixel_art_ui/pixel_art_ui.dart' show PixelPageRoute;
import 'package:polariscope_ui/polariscope_ui.dart' show PolariscopePageRoute;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show RetroDesktopPageRoute;
import 'package:sketch_ui/sketch_ui.dart' show SketchPageRoute;
import 'package:spectrum_ui/spectrum_ui.dart' show SpectrumPageRoute;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' show MacOs9PageRoute;
import 'package:streamline_ui/streamline_ui.dart' show StreamlinePageRoute;
import 'package:studio_ui/studio_ui.dart' show StudioPageRoute;
import 'package:terminal_ui/terminal_ui.dart' show TermPageRoute;
import 'package:we_design_ui/we_design_ui.dart' show WePageRoute;
import 'package:windows_95_ui/windows_95_ui.dart' show Win95PageRoute;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

typedef Look = ({
  Widget Function(
    Brightness,
    String?,
    String?,
    GlobalKey<NavigatorState>,
    TransitionBuilder,
    Widget,
  )
  app,
  Route<void> Function(WidgetBuilder) route,
});

/// Each look's own app and its page. Material, Material 3 Expressive and Cupertino
/// change pages as their platforms do.
final looks = <String, Look>{
  'ant': (app: ant.wrapLook, route: (page) => AntPageRoute(builder: page)),
  'appliance': (
    app: appliance.wrapLook,
    route: (page) => AppliancePageRoute(builder: page),
  ),
  'brutal': (
    app: brutal.wrapLook,
    route: (page) => BrutalPageRoute(builder: page),
  ),
  'carbon': (
    app: carbon.wrapLook,
    route: (page) => CarbonPageRoute(builder: page),
  ),
  'civic': (
    app: civic.wrapLook,
    route: (page) => CivicPageRoute(builder: page),
  ),
  'clay': (app: clay.wrapLook, route: (page) => ClayPageRoute(builder: page)),
  'comic': (
    app: comic.wrapLook,
    route: (page) => ComicPageRoute(builder: page),
  ),
  'cyberdeck': (
    app: cyberdeck.wrapLook,
    route: (page) => CyberdeckPageRoute(builder: page),
  ),
  'fluent2': (
    app: fluent2.wrapLook,
    route: (page) => Fluent2PageRoute(builder: page),
  ),
  'frosted': (
    app: frosted.wrapLook,
    route: (page) => FrostedPageRoute(builder: page),
  ),
  'gloss': (
    app: gloss.wrapLook,
    route: (page) => GlossPageRoute(builder: page),
  ),
  'hologram': (
    app: hologram.wrapLook,
    route: (page) => HologramPageRoute(builder: page),
  ),
  'hyper': (
    app: hyper.wrapLook,
    route: (page) => HyperPageRoute(builder: page),
  ),
  'keycap': (
    app: keycap.wrapLook,
    route: (page) => KeycapPageRoute(builder: page),
  ),
  'lacquer': (
    app: lacquer.wrapLook,
    route: (page) => LacquerPageRoute(builder: page),
  ),
  'ledger': (
    app: ledger.wrapLook,
    route: (page) => LedgerPageRoute(builder: page),
  ),
  'liquid_glass': (
    app: liquid_glass.wrapLook,
    route: (page) => GlassPageRoute(builder: page),
  ),
  'minimal': (
    app: minimal.wrapLook,
    route: (page) => MinimalPageRoute(builder: page),
  ),
  'neumorphism': (
    app: neumorphism.wrapLook,
    route: (page) => NeumorphicPageRoute(builder: page),
  ),
  'northern_lights': (
    app: northern_lights.wrapLook,
    route: (page) => AuroraPageRoute(builder: page),
  ),
  'nothing': (
    app: nothing.wrapLook,
    route: (page) => NothingPageRoute(builder: page),
  ),
  'one_ui': (
    app: one_ui.wrapLook,
    route: (page) => OnePageRoute(builder: page),
  ),
  'pixel_art': (
    app: pixel_art.wrapLook,
    route: (page) => PixelPageRoute(builder: page),
  ),
  'polariscope': (
    app: polariscope.wrapLook,
    route: (page) => PolariscopePageRoute(builder: page),
  ),
  'retro_desktop': (
    app: retro_desktop.wrapLook,
    route: (page) => RetroDesktopPageRoute(builder: page),
  ),
  'sketch': (
    app: sketch.wrapLook,
    route: (page) => SketchPageRoute(builder: page),
  ),
  'spectrum': (
    app: spectrum.wrapLook,
    route: (page) => SpectrumPageRoute(builder: page),
  ),
  'mac_os_9': (
    app: mac_os_9.wrapLook,
    route: (page) => MacOs9PageRoute(builder: page),
  ),
  'streamline': (
    app: streamline.wrapLook,
    route: (page) => StreamlinePageRoute(builder: page),
  ),
  'studio': (
    app: studio.wrapLook,
    route: (page) => StudioPageRoute(builder: page),
  ),
  'terminal': (
    app: terminal.wrapLook,
    route: (page) => TermPageRoute(builder: page),
  ),
  'weui': (app: weui.wrapLook, route: (page) => WePageRoute(builder: page)),
  'windows_95': (
    app: windows_95.wrapLook,
    route: (page) => Win95PageRoute(builder: page),
  ),
};

void main() {
  for (final MapEntry(key: look, value: (:app, :route)) in looks.entries) {
    for (final (setting, features) in const [
      ("an iPhone's setting", FakeAccessibilityFeatures(reduceMotion: true)),
      ('any other', FakeAccessibilityFeatures(disableAnimations: true)),
    ]) {
      if (look == 'liquid_glass' && features.reduceMotion) continue;
      testWidgets('$look: a page opens and closes in its place, with '
          '$setting', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = features;
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        const home = ValueKey('home'), page = ValueKey('page');
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          app(
            Brightness.light,
            null,
            null,
            navigator,
            (context, child) => child!,
            const SizedBox.expand(key: home),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final whole = tester.getRect(find.byKey(home));

        Future<void> stands(String when) async {
          var time = 0;
          for (final wait in [0, 16, 50, 100, 200]) {
            await tester.pump(Duration(milliseconds: wait));
            time += wait;
            for (final key in [home, page]) {
              final part = find.byKey(key);
              if (part.evaluate().isEmpty) continue;
              expect(
                tester.getRect(part),
                whole,
                reason: '${key.value} $time ms after it $when',
              );
            }
          }
        }

        navigator.currentState!
            .push(route((_) => const SizedBox.expand(key: page)))
            .ignore();
        await stands('opened');
        await tester.pump(const Duration(seconds: 1));
        navigator.currentState!.pop();
        await stands('closed');
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
