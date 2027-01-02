// A range slider says its values as the page writes them: prices in dollars.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/range-slider/ant/choose_price_range.dart'
    as ant_choose_price_range;
import 'package:design_system_examples/components/range-slider/ant/show_prices.dart'
    as ant_show_prices;
import 'package:design_system_examples/components/range-slider/appliance/choose_price_range.dart'
    as appliance_choose_price_range;
import 'package:design_system_examples/components/range-slider/appliance/show_prices.dart'
    as appliance_show_prices;
import 'package:design_system_examples/components/range-slider/brutal/choose_price_range.dart'
    as brutal_choose_price_range;
import 'package:design_system_examples/components/range-slider/brutal/show_prices.dart'
    as brutal_show_prices;
import 'package:design_system_examples/components/range-slider/carbon/choose_price_range.dart'
    as carbon_choose_price_range;
import 'package:design_system_examples/components/range-slider/carbon/show_prices.dart'
    as carbon_show_prices;
import 'package:design_system_examples/components/range-slider/civic/choose_price_range.dart'
    as civic_choose_price_range;
import 'package:design_system_examples/components/range-slider/civic/show_prices.dart'
    as civic_show_prices;
import 'package:design_system_examples/components/range-slider/clay/choose_price_range.dart'
    as clay_choose_price_range;
import 'package:design_system_examples/components/range-slider/clay/show_prices.dart'
    as clay_show_prices;
import 'package:design_system_examples/components/range-slider/comic/choose_price_range.dart'
    as comic_choose_price_range;
import 'package:design_system_examples/components/range-slider/comic/show_prices.dart'
    as comic_show_prices;
import 'package:design_system_examples/components/range-slider/cyberdeck/choose_price_range.dart'
    as cyberdeck_choose_price_range;
import 'package:design_system_examples/components/range-slider/cyberdeck/show_prices.dart'
    as cyberdeck_show_prices;
import 'package:design_system_examples/components/range-slider/fluent2/choose_price_range.dart'
    as fluent2_choose_price_range;
import 'package:design_system_examples/components/range-slider/fluent2/show_prices.dart'
    as fluent2_show_prices;
import 'package:design_system_examples/components/range-slider/frosted/choose_price_range.dart'
    as frosted_choose_price_range;
import 'package:design_system_examples/components/range-slider/frosted/show_prices.dart'
    as frosted_show_prices;
import 'package:design_system_examples/components/range-slider/gloss/choose_price_range.dart'
    as gloss_choose_price_range;
import 'package:design_system_examples/components/range-slider/gloss/show_prices.dart'
    as gloss_show_prices;
import 'package:design_system_examples/components/range-slider/hologram/choose_price_range.dart'
    as hologram_choose_price_range;
import 'package:design_system_examples/components/range-slider/hologram/show_prices.dart'
    as hologram_show_prices;
import 'package:design_system_examples/components/range-slider/hyper/choose_price_range.dart'
    as hyper_choose_price_range;
import 'package:design_system_examples/components/range-slider/hyper/show_prices.dart'
    as hyper_show_prices;
import 'package:design_system_examples/components/range-slider/keycap/choose_price_range.dart'
    as keycap_choose_price_range;
import 'package:design_system_examples/components/range-slider/keycap/show_prices.dart'
    as keycap_show_prices;
import 'package:design_system_examples/components/range-slider/lacquer/choose_price_range.dart'
    as lacquer_choose_price_range;
import 'package:design_system_examples/components/range-slider/lacquer/show_prices.dart'
    as lacquer_show_prices;
import 'package:design_system_examples/components/range-slider/ledger/choose_price_range.dart'
    as ledger_choose_price_range;
import 'package:design_system_examples/components/range-slider/ledger/show_prices.dart'
    as ledger_show_prices;
import 'package:design_system_examples/components/range-slider/liquid_glass/choose_price_range.dart'
    as liquid_glass_choose_price_range;
import 'package:design_system_examples/components/range-slider/liquid_glass/show_prices.dart'
    as liquid_glass_show_prices;
import 'package:design_system_examples/components/range-slider/material_expressive/choose_price_range.dart'
    as material_expressive_choose_price_range;
import 'package:design_system_examples/components/range-slider/material_expressive/show_prices.dart'
    as material_expressive_show_prices;
import 'package:design_system_examples/components/range-slider/minimal/choose_price_range.dart'
    as minimal_choose_price_range;
import 'package:design_system_examples/components/range-slider/minimal/show_prices.dart'
    as minimal_show_prices;
import 'package:design_system_examples/components/range-slider/neumorphism/choose_price_range.dart'
    as neumorphism_choose_price_range;
import 'package:design_system_examples/components/range-slider/neumorphism/show_prices.dart'
    as neumorphism_show_prices;
import 'package:design_system_examples/components/range-slider/northern_lights/choose_price_range.dart'
    as northern_lights_choose_price_range;
import 'package:design_system_examples/components/range-slider/northern_lights/show_prices.dart'
    as northern_lights_show_prices;
import 'package:design_system_examples/components/range-slider/nothing/choose_price_range.dart'
    as nothing_choose_price_range;
import 'package:design_system_examples/components/range-slider/nothing/show_prices.dart'
    as nothing_show_prices;
import 'package:design_system_examples/components/range-slider/one_ui/choose_price_range.dart'
    as one_ui_choose_price_range;
import 'package:design_system_examples/components/range-slider/one_ui/show_prices.dart'
    as one_ui_show_prices;
import 'package:design_system_examples/components/range-slider/pixel_art/choose_price_range.dart'
    as pixel_art_choose_price_range;
import 'package:design_system_examples/components/range-slider/pixel_art/show_prices.dart'
    as pixel_art_show_prices;
import 'package:design_system_examples/components/range-slider/polariscope/choose_price_range.dart'
    as polariscope_choose_price_range;
import 'package:design_system_examples/components/range-slider/polariscope/show_prices.dart'
    as polariscope_show_prices;
import 'package:design_system_examples/components/range-slider/retro_desktop/choose_price_range.dart'
    as retro_desktop_choose_price_range;
import 'package:design_system_examples/components/range-slider/retro_desktop/show_prices.dart'
    as retro_desktop_show_prices;
import 'package:design_system_examples/components/range-slider/sketch/choose_price_range.dart'
    as sketch_choose_price_range;
import 'package:design_system_examples/components/range-slider/sketch/show_prices.dart'
    as sketch_show_prices;
import 'package:design_system_examples/components/range-slider/spectrum/choose_price_range.dart'
    as spectrum_choose_price_range;
import 'package:design_system_examples/components/range-slider/mac_os_9/choose_price_range.dart'
    as mac_os_9_choose_price_range;
import 'package:design_system_examples/components/range-slider/spectrum/show_prices.dart'
    as spectrum_show_prices;
import 'package:design_system_examples/components/range-slider/mac_os_9/show_prices.dart'
    as mac_os_9_show_prices;
import 'package:design_system_examples/components/range-slider/streamline/choose_price_range.dart'
    as streamline_choose_price_range;
import 'package:design_system_examples/components/range-slider/streamline/show_prices.dart'
    as streamline_show_prices;
import 'package:design_system_examples/components/range-slider/studio/choose_price_range.dart'
    as studio_choose_price_range;
import 'package:design_system_examples/components/range-slider/studio/show_prices.dart'
    as studio_show_prices;
import 'package:design_system_examples/components/range-slider/terminal/choose_price_range.dart'
    as terminal_choose_price_range;
import 'package:design_system_examples/components/range-slider/terminal/show_prices.dart'
    as terminal_show_prices;
import 'package:design_system_examples/components/range-slider/weui/choose_price_range.dart'
    as weui_choose_price_range;
import 'package:design_system_examples/components/range-slider/windows_95/choose_price_range.dart'
    as windows_95_choose_price_range;
import 'package:design_system_examples/components/range-slider/weui/show_prices.dart'
    as weui_show_prices;
import 'package:design_system_examples/components/range-slider/windows_95/show_prices.dart'
    as windows_95_show_prices;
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
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, List<Widget>)> _looks = {
  'ant': (
    ant.wrapLook,
    const [
      ant_choose_price_range.ChoosePriceRange(),
      ant_show_prices.ShowPrices(),
    ],
  ),
  'appliance': (
    appliance.wrapLook,
    const [
      appliance_choose_price_range.ChoosePriceRange(),
      appliance_show_prices.ShowPrices(),
    ],
  ),
  'brutal': (
    brutal.wrapLook,
    const [
      brutal_choose_price_range.ChoosePriceRange(),
      brutal_show_prices.ShowPrices(),
    ],
  ),
  'carbon': (
    carbon.wrapLook,
    const [
      carbon_choose_price_range.ChoosePriceRange(),
      carbon_show_prices.ShowPrices(),
    ],
  ),
  'civic': (
    civic.wrapLook,
    const [
      civic_choose_price_range.ChoosePriceRange(),
      civic_show_prices.ShowPrices(),
    ],
  ),
  'clay': (
    clay.wrapLook,
    const [
      clay_choose_price_range.ChoosePriceRange(),
      clay_show_prices.ShowPrices(),
    ],
  ),
  'comic': (
    comic.wrapLook,
    const [
      comic_choose_price_range.ChoosePriceRange(),
      comic_show_prices.ShowPrices(),
    ],
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    const [
      cyberdeck_choose_price_range.ChoosePriceRange(),
      cyberdeck_show_prices.ShowPrices(),
    ],
  ),
  'fluent2': (
    fluent2.wrapLook,
    const [
      fluent2_choose_price_range.ChoosePriceRange(),
      fluent2_show_prices.ShowPrices(),
    ],
  ),
  'frosted': (
    frosted.wrapLook,
    const [
      frosted_choose_price_range.ChoosePriceRange(),
      frosted_show_prices.ShowPrices(),
    ],
  ),
  'gloss': (
    gloss.wrapLook,
    const [
      gloss_choose_price_range.ChoosePriceRange(),
      gloss_show_prices.ShowPrices(),
    ],
  ),
  'hologram': (
    hologram.wrapLook,
    const [
      hologram_choose_price_range.ChoosePriceRange(),
      hologram_show_prices.ShowPrices(),
    ],
  ),
  'hyper': (
    hyper.wrapLook,
    const [
      hyper_choose_price_range.ChoosePriceRange(),
      hyper_show_prices.ShowPrices(),
    ],
  ),
  'keycap': (
    keycap.wrapLook,
    const [
      keycap_choose_price_range.ChoosePriceRange(),
      keycap_show_prices.ShowPrices(),
    ],
  ),
  'lacquer': (
    lacquer.wrapLook,
    const [
      lacquer_choose_price_range.ChoosePriceRange(),
      lacquer_show_prices.ShowPrices(),
    ],
  ),
  'ledger': (
    ledger.wrapLook,
    const [
      ledger_choose_price_range.ChoosePriceRange(),
      ledger_show_prices.ShowPrices(),
    ],
  ),
  'liquid_glass': (
    liquid_glass.wrapLook,
    const [
      liquid_glass_choose_price_range.ChoosePriceRange(),
      liquid_glass_show_prices.ShowPrices(),
    ],
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    const [
      material_expressive_choose_price_range.ChoosePriceRange(),
      material_expressive_show_prices.ShowPrices(),
    ],
  ),
  'minimal': (
    minimal.wrapLook,
    const [
      minimal_choose_price_range.ChoosePriceRange(),
      minimal_show_prices.ShowPrices(),
    ],
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    const [
      neumorphism_choose_price_range.ChoosePriceRange(),
      neumorphism_show_prices.ShowPrices(),
    ],
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    const [
      northern_lights_choose_price_range.ChoosePriceRange(),
      northern_lights_show_prices.ShowPrices(),
    ],
  ),
  'nothing': (
    nothing.wrapLook,
    const [
      nothing_choose_price_range.ChoosePriceRange(),
      nothing_show_prices.ShowPrices(),
    ],
  ),
  'one_ui': (
    one_ui.wrapLook,
    const [
      one_ui_choose_price_range.ChoosePriceRange(),
      one_ui_show_prices.ShowPrices(),
    ],
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    const [
      pixel_art_choose_price_range.ChoosePriceRange(),
      pixel_art_show_prices.ShowPrices(),
    ],
  ),
  'polariscope': (
    polariscope.wrapLook,
    const [
      polariscope_choose_price_range.ChoosePriceRange(),
      polariscope_show_prices.ShowPrices(),
    ],
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    const [
      retro_desktop_choose_price_range.ChoosePriceRange(),
      retro_desktop_show_prices.ShowPrices(),
    ],
  ),
  'sketch': (
    sketch.wrapLook,
    const [
      sketch_choose_price_range.ChoosePriceRange(),
      sketch_show_prices.ShowPrices(),
    ],
  ),
  'spectrum': (
    spectrum.wrapLook,
    const [
      spectrum_choose_price_range.ChoosePriceRange(),
      spectrum_show_prices.ShowPrices(),
    ],
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    const [
      mac_os_9_choose_price_range.ChoosePriceRange(),
      mac_os_9_show_prices.ShowPrices(),
    ],
  ),
  'streamline': (
    streamline.wrapLook,
    const [
      streamline_choose_price_range.ChoosePriceRange(),
      streamline_show_prices.ShowPrices(),
    ],
  ),
  'studio': (
    studio.wrapLook,
    const [
      studio_choose_price_range.ChoosePriceRange(),
      studio_show_prices.ShowPrices(),
    ],
  ),
  'terminal': (
    terminal.wrapLook,
    const [
      terminal_choose_price_range.ChoosePriceRange(),
      terminal_show_prices.ShowPrices(),
    ],
  ),
  'weui': (
    weui.wrapLook,
    const [
      weui_choose_price_range.ChoosePriceRange(),
      weui_show_prices.ShowPrices(),
    ],
  ),
  'windows_95': (
    windows_95.wrapLook,
    const [
      windows_95_choose_price_range.ChoosePriceRange(),
      windows_95_show_prices.ShowPrices(),
    ],
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, examples)) in _looks.entries) {
    for (final example in examples) {
      testWidgets('$look: ${example.runtimeType}', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          wrap(
            Brightness.light,
            null,
            null,
            GlobalKey<NavigatorState>(),
            (context, child) => child!,
            example,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final ends = find.semantics.byPredicate(
          (node) => node.getSemanticsData().flagsCollection.isSlider,
          describeMatch: (_) => 'the two ends',
        );
        expect(ends, findsExactly(2));
        for (final end in ends.evaluate()) {
          expect(end.getSemanticsData().value, matches(RegExp(r'\$\d')));
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 6));
        semantics.dispose();
      });
    }
  }
}
