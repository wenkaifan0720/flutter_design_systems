// What moves without an end, in every look: a spinner, a progress bar without a
// value and a skeleton ask for no frames while nobody sees them. The skeletons
// of Mac OS 9, Polariscope, Streamline and Windows 95 stand still, and nothing moves in Retro
// Desktop.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawRefreshIndicatorMode;
import 'package:ui_core_test/loops_rest.dart';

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
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;
import 'package:ant_design_ui/ant_design_ui.dart' as kit_ant;
import 'package:appliance_ui/appliance_ui.dart' as kit_appliance;
import 'package:brutal_ui/brutal_ui.dart' as kit_brutal;
import 'package:carbon_ui/carbon_ui.dart' as kit_carbon;
import 'package:civic_ui/civic_ui.dart' as kit_civic;
import 'package:clay_ui/clay_ui.dart' as kit_clay;
import 'package:comic_ui/comic_ui.dart' as kit_comic;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' as kit_cyberdeck;
import 'package:fluent2_design_ui/fluent2_design_ui.dart' as kit_fluent2;
import 'package:frosted_ui/frosted_ui.dart' as kit_frosted;
import 'package:gloss_ui/gloss_ui.dart' as kit_gloss;
import 'package:hologram_ui/hologram_ui.dart' as kit_hologram;
import 'package:hyper_design_ui/hyper_design_ui.dart' as kit_hyper;
import 'package:keycap_ui/keycap_ui.dart' as kit_keycap;
import 'package:lacquer_ui/lacquer_ui.dart' as kit_lacquer;
import 'package:ledger_ui/ledger_ui.dart' as kit_ledger;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    as kit_material_expressive;
import 'package:minimal_ui/minimal_ui.dart' as kit_minimal;
import 'package:neumorphism_ui/neumorphism_ui.dart' as kit_neumorphism;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    as kit_northern_lights;
import 'package:nothing_ui/nothing_ui.dart' as kit_nothing;
import 'package:one_design_ui/one_design_ui.dart' as kit_one_ui;
import 'package:pixel_art_ui/pixel_art_ui.dart' as kit_pixel_art;
import 'package:polariscope_ui/polariscope_ui.dart' as kit_polariscope;
import 'package:sketch_ui/sketch_ui.dart' as kit_sketch;
import 'package:spectrum_ui/spectrum_ui.dart' as kit_spectrum;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' as kit_mac_os_9;
import 'package:streamline_ui/streamline_ui.dart' as kit_streamline;
import 'package:studio_ui/studio_ui.dart' as kit_studio;
import 'package:terminal_ui/terminal_ui.dart' as kit_terminal;
import 'package:we_design_ui/we_design_ui.dart' as kit_weui;
import 'package:windows_95_ui/windows_95_ui.dart' as kit_windows_95;

typedef _Wrap = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

final Map<String, (_Wrap, Map<String, Widget Function()>)> _looks = {
  'ant': (
    ant.wrapLook,
    {
      'spinner': () => const kit_ant.AntSpin(),
      'skeleton': () => const kit_ant.AntSkeleton(),
      'loading button': () => kit_ant.AntButton(
        loading: true,
        onPressed: () {},
        child: const Text('Save'),
      ),
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'spinner': () => const kit_appliance.ApplianceProgressRing(),
      'progress bar': () => const kit_appliance.ApplianceProgressBar(),
      'skeleton': () => const kit_appliance.ApplianceSkeleton(height: 16),
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'spinner': () => const kit_brutal.BrutalSpinner(),
      'progress bar': () => const kit_brutal.BrutalProgressBar(),
      'skeleton': () => const kit_brutal.BrutalSkeleton(),
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'spinner': () => const kit_carbon.CarbonSpinner(),
      'small spinner': () => const kit_carbon.CarbonSpinner(size: 16),
      'skeleton': () => const kit_carbon.CarbonSkeleton(),
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'spinner': () => const kit_civic.CivicSpinner(),
      'progress bar': () =>
          const kit_civic.CivicProgressBar(label: Text('Loading')),
      'skeleton': () =>
          const kit_civic.CivicSkeleton(child: kit_civic.CivicSkeletonText()),
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'spinner': () => const kit_clay.ClaySpinner(),
      'skeleton': () => const kit_clay.ClaySkeleton(),
    },
  ),
  'comic': (
    comic.wrapLook,
    {
      'spinner': () => const kit_comic.ComicCircularProgressIndicator(),
      'progress bar': () => const kit_comic.ComicLinearProgressIndicator(),
      'skeleton': () => const kit_comic.ComicSkeleton(),
    },
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'spinner': () => const kit_cyberdeck.CyberdeckSpinner(),
      'skeleton': () => const kit_cyberdeck.CyberdeckSkeleton(),
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'spinner': () => const kit_fluent2.Fluent2Spinner(),
      'progress bar': () => const kit_fluent2.Fluent2ProgressBar(),
      'skeleton': () => const kit_fluent2.Fluent2Skeleton(
        child: kit_fluent2.Fluent2SkeletonItem(),
      ),
      'skeleton that pulses': () => const kit_fluent2.Fluent2Skeleton(
        animation: kit_fluent2.Fluent2SkeletonAnimation.pulse,
        child: kit_fluent2.Fluent2SkeletonItem(),
      ),
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'spinner': () => const kit_frosted.FrostedCircularProgressIndicator(),
      'progress bar': () =>
          const kit_frosted.FrostedLinearProgressIndicator(label: 'Loading'),
      'skeleton': () => const kit_frosted.FrostedSkeleton(),
      'loading page': () => const kit_frosted.FrostedLoadingState(),
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'spinner': () => const kit_gloss.GlossSpinner(),
      'progress bar': () => const kit_gloss.GlossProgressBar(),
      'skeleton': () => const kit_gloss.GlossSkeleton(),
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'spinner': () => const kit_hologram.HologramSpinner(),
      'progress bar': () => const kit_hologram.HologramProgress(),
      'skeleton': () => const kit_hologram.HologramSkeleton(),
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'spinner': () => const kit_hyper.HyperSpinner(),
      'progress bar': () => const kit_hyper.HyperProgressBar(value: null),
      'skeleton': () => const kit_hyper.HyperSkeleton(),
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'spinner': () => const kit_keycap.KeycapSpinner(),
      'progress bar': () => const kit_keycap.KeycapProgressBar(),
      'skeleton': () => const kit_keycap.KeycapSkeleton(),
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'spinner': () => const kit_lacquer.LacquerSpinner(),
      'progress bar': () => const kit_lacquer.LacquerProgressBar(),
      'skeleton': () => const kit_lacquer.LacquerSkeleton(),
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'spinner': () =>
          const kit_ledger.LedgerProgressRing(label: Text('Loading')),
      'progress bar': () =>
          const kit_ledger.LedgerProgressBar(label: Text('Loading')),
      'skeleton': () => const kit_ledger.LedgerSkeleton(),
      'loading page': () => const kit_ledger.LedgerLoadingState(),
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'spinner': () =>
          const kit_material_expressive.ExpressiveCircularProgressIndicator(),
      'loading indicator': () =>
          const kit_material_expressive.ExpressiveLoadingIndicator(),
      'progress bar': () =>
          const kit_material_expressive.ExpressiveLinearProgressIndicator(),
      'skeleton': () =>
          const kit_material_expressive.ExpressiveSkeleton(height: 16),
      'spinner with a wave': () =>
          const kit_material_expressive.ExpressiveCircularProgressIndicator(
            wavy: true,
          ),
      'progress bar with a wave': () =>
          const kit_material_expressive.ExpressiveLinearProgressIndicator(
            wavy: true,
          ),
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'spinner': () => const kit_minimal.MinimalCircularProgressIndicator(),
      'progress bar': () => const kit_minimal.MinimalLinearProgressIndicator(
        semanticLabel: 'Loading',
      ),
      'skeleton': () => const kit_minimal.MinimalSkeleton(),
      'loading page': () => const kit_minimal.MinimalLoadingState(),
      'busy button': () => kit_minimal.MinimalButton(
        busy: true,
        onPressed: () {},
        child: const Text('Save'),
      ),
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {
      'spinner': () =>
          const kit_neumorphism.NeumorphicCircularProgressIndicator(),
      'progress bar': () =>
          const kit_neumorphism.NeumorphicLinearProgressIndicator(
            label: Text('Loading'),
          ),
      'skeleton': () => const kit_neumorphism.NeumorphicSkeleton.lines(3),
    },
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'spinner': () => const kit_northern_lights.AuroraSpinner(),
      'progress bar': () =>
          const kit_northern_lights.AuroraProgressBar(value: null),
      'skeleton': () => const kit_northern_lights.AuroraSkeleton(),
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'spinner': () => const kit_nothing.NothingSpinner(),
      'progress bar': () => const kit_nothing.NothingProgressBar(value: null),
      'skeleton': () => const kit_nothing.NothingSkeleton(),
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'spinner': () => const kit_one_ui.OneSpinner(),
      'progress bar': () => const kit_one_ui.OneProgressBar(value: null),
      'skeleton': () => const kit_one_ui.OneSkeleton(),
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'spinner': () => const kit_pixel_art.PixelSpinner(),
      'progress bar': () => const kit_pixel_art.PixelProgressBar(value: null),
      'skeleton': () => const kit_pixel_art.PixelSkeleton(),
      'arriving text': () =>
          kit_pixel_art.PixelArrivingText('The first train', done: false),
      'refresh mark': () => const kit_pixel_art.PixelRefreshPips(
        mode: RawRefreshIndicatorMode.refresh,
        progress: 1,
      ),
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'spinner': () => const kit_polariscope.PolariscopeSpinner(),
      'progress bar': () => const kit_polariscope.PolariscopeProgressBar(),
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'spinner': () => const kit_sketch.SketchSpinner(),
      'skeleton': () => const kit_sketch.SketchSkeleton(),
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'spinner': () => const kit_spectrum.SpectrumProgressCircle(),
      'progress bar': () => const kit_spectrum.SpectrumProgressBar(value: null),
      'skeleton': () => const kit_spectrum.SpectrumSkeleton(),
      'pixel loader': () => const kit_spectrum.SpectrumPixelLoader(),
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'spinner': () => const kit_mac_os_9.MacOs9CircularProgressIndicator(),
      'progress bar': () => const kit_mac_os_9.MacOs9ProgressBar(value: null),
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'spinner': () => const kit_streamline.StreamlineSpinner(),
      'progress bar': () => const kit_streamline.StreamlineProgressBar(),
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'spinner': () => const kit_studio.StudioSpinner(),
      'progress bar': () => const kit_studio.StudioProgressBar(),
      'skeleton': () => const kit_studio.StudioSkeleton(),
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'spinner': () => const kit_terminal.TermSpinner(),
      'progress bar': () => const kit_terminal.TermProgressBar(value: null),
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'spinner': () => const kit_weui.WeSpinner(),
      'progress bar': () => const kit_weui.WeProgressBar(value: null),
      'skeleton': () => const kit_weui.WeSkeleton(),
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'spinner': () => const kit_windows_95.Win95CircularProgressIndicator(),
      'progress bar': () => const kit_windows_95.Win95ProgressBar(value: null),
    },
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, parts)) in _looks.entries) {
    group(look, () {
      testLoopsRest(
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
