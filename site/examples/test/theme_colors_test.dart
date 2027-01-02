// New colours given to a theme (copyWith(colors:)) colour its text, so that it
// reads on them, and leave the type an app set as it is: in every look whose
// text theme is an app's to set and is made of the theme's colours. Each look's
// own test asks the same of more of its styles.
import 'package:appliance_ui/appliance_ui.dart' show ApplianceThemeData;
import 'package:brutal_ui/brutal_ui.dart' show BrutalThemeData;
import 'package:carbon_ui/carbon_ui.dart' show CarbonThemeData;
import 'package:clay_ui/clay_ui.dart' show ClayThemeData;
import 'package:cyberdeck_ui/cyberdeck_ui.dart'
    show CyberdeckTextTheme, CyberdeckThemeData;
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart' show GlossThemeData;
import 'package:hologram_ui/hologram_ui.dart'
    show HologramTextTheme, HologramThemeData;
import 'package:hyper_design_ui/hyper_design_ui.dart' show HyperThemeData;
import 'package:keycap_ui/keycap_ui.dart' show KeycapThemeData;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerThemeData;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    show AuroraTextTheme, AuroraThemeData;
import 'package:nothing_ui/nothing_ui.dart' show NothingThemeData;
import 'package:one_design_ui/one_design_ui.dart' show OneThemeData;
import 'package:pixel_art_ui/pixel_art_ui.dart' show PixelThemeData;
import 'package:polariscope_ui/polariscope_ui.dart'
    show PolariscopeTextTheme, PolariscopeThemeData;
import 'package:sketch_ui/sketch_ui.dart' show SketchTextTheme, SketchThemeData;
import 'package:spectrum_ui/spectrum_ui.dart' show SpectrumThemeData;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' show MacOs9ThemeData;
import 'package:streamline_ui/streamline_ui.dart' show StreamlineThemeData;
import 'package:studio_ui/studio_ui.dart' show StudioThemeData;
import 'package:ui_core/ui_core.dart' show RawTypeface;
import 'package:we_design_ui/we_design_ui.dart' show WeThemeData;
import 'package:windows_95_ui/windows_95_ui.dart' show Win95ThemeData;

/// The type an app sets.
const _own = TextStyle(fontSize: 21, fontWeight: FontWeight.w800);

/// And where a look's text is set as a whole.
const _typeface = RawTypeface(family: 'Inter', capHeight: 0.728);

void main() {
  // An app's own body, that body once the theme has the dark look's colours, and
  // the dark look's.
  final bodies = <String, (TextStyle, TextStyle, TextStyle) Function()>{
    'appliance': () {
      final light = ApplianceThemeData.light(),
          dark = ApplianceThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'brutal': () {
      final light = BrutalThemeData.light(), dark = BrutalThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'carbon': () {
      final light = CarbonThemeData.light(), dark = CarbonThemeData.dark();
      final own = light.textTheme.copyWith(
        body01: light.textTheme.body01.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body01, now.textTheme.body01, dark.textTheme.body01);
    },
    'clay': () {
      final light = ClayThemeData.light(), dark = ClayThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'cyberdeck': () {
      final light = CyberdeckThemeData.light(),
          dark = CyberdeckThemeData.dark();
      final own = CyberdeckTextTheme.from(light.colors, typeface: _typeface);
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'gloss': () {
      final light = GlossThemeData.light(), dark = GlossThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'hologram': () {
      final light = HologramThemeData.light(), dark = HologramThemeData.dark();
      final own = HologramTextTheme.from(light.colors, typeface: _typeface);
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'hyper_design': () {
      final light = HyperThemeData.light(), dark = HyperThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'keycap': () {
      final light = KeycapThemeData.light(), dark = KeycapThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'lacquer': () {
      final light = LacquerThemeData.light(), dark = LacquerThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'northern_lights': () {
      final light = AuroraThemeData.light(), dark = AuroraThemeData.dark();
      final own = AuroraTextTheme.from(light.colors, typeface: _typeface);
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'nothing': () {
      final light = NothingThemeData.light(), dark = NothingThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'one_design': () {
      final light = OneThemeData.light(), dark = OneThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'pixel_art': () {
      final light = PixelThemeData.light(), dark = PixelThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'polariscope': () {
      final light = PolariscopeThemeData.light();
      final dark = PolariscopeThemeData.dark();
      final own = PolariscopeTextTheme.from(light.colors, fontFamily: 'Inter');
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'sketch': () {
      final light = SketchThemeData.light(), dark = SketchThemeData.dark();
      final own = SketchTextTheme.from(light.colors, typeface: _typeface);
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'spectrum': () {
      final light = SpectrumThemeData.light(), dark = SpectrumThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.map((style) => style.merge(_own)),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body.m, now.textTheme.body.m, dark.textTheme.body.m);
    },
    'mac_os_9': () {
      final light = MacOs9ThemeData.light(), dark = MacOs9ThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'streamline': () {
      final light = StreamlineThemeData.light(),
          dark = StreamlineThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'studio': () {
      final light = StudioThemeData.light(), dark = StudioThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'we_design': () {
      final light = WeThemeData.light(), dark = WeThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
    'windows_95': () {
      final light = Win95ThemeData.light(), dark = Win95ThemeData.dark();
      final own = light.textTheme.copyWith(
        body: light.textTheme.body.merge(_own),
      );
      final now = light.copyWith(textTheme: own).copyWith(colors: dark.colors);
      return (own.body, now.textTheme.body, dark.textTheme.body);
    },
  };

  for (final MapEntry(key: look, value: body) in bodies.entries) {
    test('$look: new colours change the text\'s colour and nothing else', () {
      final (own, now, dark) = body();
      expect(now.color, dark.color);
      expect(now, own.copyWith(color: dark.color));
    });
  }
}
