// In every look, style and palette, in light and dark: two shares of a pie, two
// bars or two lines of one chart never have the same colour, or nearly.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawChartPoint, RawChartSeries, RawPieChart, RawPieSlice;
import 'package:ant_design_ui/ant_design_ui.dart'
    show AntBarChart, AntLineChart, AntPieChart;
import 'package:appliance_ui/appliance_ui.dart'
    show
        ApplianceBarChart,
        ApplianceChartSeries,
        ApplianceDonutChart,
        ApplianceLineChart;
import 'package:brutal_ui/brutal_ui.dart'
    show
        BrutalBarChart,
        BrutalLineChart,
        BrutalPieChart,
        BrutalSeries,
        BrutalSlice;
import 'package:carbon_ui/carbon_ui.dart'
    show CarbonBarChart, CarbonLineChart, CarbonPieChart;
import 'package:civic_ui/civic_ui.dart'
    show
        CivicBarChart,
        CivicChartSeries,
        CivicLineChart,
        CivicPieChart,
        CivicPieSlice;
import 'package:clay_ui/clay_ui.dart'
    show ClayBarChart, ClayLineChart, ClayPieChart;
import 'package:comic_ui/comic_ui.dart'
    show
        ComicChart,
        ComicChartSeries,
        ComicChartType,
        ComicLineChart,
        ComicPieChart,
        ComicSlice;
import 'package:cyberdeck_ui/cyberdeck_ui.dart'
    show CyberdeckBarChart, CyberdeckDonutChart, CyberdeckLineChart;
import 'package:fluent2_design_ui/fluent2_design_ui.dart'
    show Fluent2ChartSeries, Fluent2LineChart, Fluent2PieChart, Fluent2PieSlice;
import 'package:frosted_ui/frosted_ui.dart'
    show
        FrostedBarChart,
        FrostedChartSeries,
        FrostedLineChart,
        FrostedPieChart,
        FrostedPieSlice;
import 'package:gloss_ui/gloss_ui.dart'
    show GlossBarChart, GlossLineChart, GlossPieChart, GlossSeries, GlossSlice;
import 'package:hologram_ui/hologram_ui.dart'
    show
        HologramBarChart,
        HologramChartSeries,
        HologramChartSlice,
        HologramDonutChart,
        HologramLineChart;
import 'package:hyper_design_ui/hyper_design_ui.dart'
    show HyperBarChart, HyperDonutChart, HyperLineChart;
import 'package:keycap_ui/keycap_ui.dart'
    show KeycapBarChart, KeycapChartSeries, KeycapDonutChart, KeycapLineChart;
import 'package:lacquer_ui/lacquer_ui.dart'
    show LacquerBarChart, LacquerLineChart, LacquerPieChart;
import 'package:ledger_ui/ledger_ui.dart' show LedgerPieChart, LedgerShare;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show
        GlassBarChart,
        GlassChartSeries,
        GlassLineChart,
        GlassPieChart,
        GlassPieSlice;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    show ExpressiveChartPoint, ExpressivePieChart;
import 'package:minimal_ui/minimal_ui.dart'
    show
        MinimalChartSeries,
        MinimalChartSlice,
        MinimalLineChart,
        MinimalPieChart;
import 'package:neumorphism_ui/neumorphism_ui.dart'
    show
        NeumorphicBarChart,
        NeumorphicChartSeries,
        NeumorphicLineChart,
        NeumorphicPieChart,
        NeumorphicPieSlice;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    show AuroraBarChart, AuroraDonutChart, AuroraLineChart;
import 'package:nothing_ui/nothing_ui.dart'
    show NothingBarChart, NothingDonutChart, NothingLineChart;
import 'package:one_design_ui/one_design_ui.dart'
    show OneBarChart, OneDonutChart, OneLineChart;
import 'package:pixel_art_ui/pixel_art_ui.dart'
    show
        PixelBarChart,
        PixelChartSeries,
        PixelChartSlice,
        PixelDonutChart,
        PixelLineChart;
import 'package:polariscope_ui/polariscope_ui.dart'
    show PolariscopeBarChart, PolariscopeDonutChart, PolariscopeLineChart;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show
        RetroDesktopBarChart,
        RetroDesktopChartSeries,
        RetroDesktopLineChart,
        RetroDesktopPieChart;
import 'package:sketch_ui/sketch_ui.dart'
    show SketchBarChart, SketchLineChart, SketchPieChart;
import 'package:spectrum_ui/spectrum_ui.dart'
    show SpectrumBarChart, SpectrumDonutChart, SpectrumLineChart;
import 'package:mac_os_9_ui/mac_os_9_ui.dart'
    show MacOs9LineChart, MacOs9PieChart;
import 'package:streamline_ui/streamline_ui.dart'
    show StreamlineBarChart, StreamlineDonutChart, StreamlineLineChart;
import 'package:studio_ui/studio_ui.dart'
    show
        StudioBarChart,
        StudioLineChart,
        StudioPieChart,
        StudioSeries,
        StudioSlice;
import 'package:terminal_ui/terminal_ui.dart' show TermLineChart, TermSeries;
import 'package:we_design_ui/we_design_ui.dart'
    show WeBarChart, WeDonutChart, WeLineChart;
import 'package:windows_95_ui/windows_95_ui.dart'
    show Win95LineChart, Win95PieChart;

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

import '../tool/site_swatches.dart' as site show looks;

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
);

typedef _Look = ({
  _Wrap wrap,
  Widget Function(List<double> shares)? pie,
  Widget Function(List<List<double>> series)? bars,
  Widget Function(List<List<double>> series)? lines,
});

List<String> _names(List<double> values) => [
  for (final (i, _) in values.indexed) 'Item $i',
];

List<RawPieSlice> _slices(List<double> shares) => [
  for (final (i, v) in shares.indexed) RawPieSlice(label: 'Share $i', value: v),
];

List<RawChartSeries> _raw(List<List<double>> series) => [
  for (final (i, values) in series.indexed)
    RawChartSeries(
      label: 'Series $i',
      points: [
        for (final (x, y) in values.indexed) RawChartPoint(x.toDouble(), y),
      ],
    ),
];

List<T> _each<T>(
  List<double> values,
  T Function(String name, double value) of,
) => [for (final (i, v) in values.indexed) of('Share $i', v)];

List<T> _of<T>(
  List<List<double>> series,
  T Function(String name, List<double> values) of,
) => [for (final (i, v) in series.indexed) of('Series $i', v)];

final Map<String, _Look> _looks = {
  'ant': (
    wrap: ant.wrapLook,
    pie: (shares) =>
        AntPieChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => AntBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => AntLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'appliance': (
    wrap: appliance.wrapLook,
    pie: (shares) => ApplianceDonutChart(
      semanticLabel: 'Spent',
      slices: [for (final (i, v) in shares.indexed) ('Share $i', v)],
    ),
    bars: (series) => ApplianceBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, ApplianceChartSeries.new),
    ),
    lines: (series) => ApplianceLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, ApplianceChartSeries.new),
    ),
  ),
  'brutal': (
    wrap: brutal.wrapLook,
    pie: (shares) => BrutalPieChart(
      semanticLabel: 'Spent',
      slices: _each(shares, BrutalSlice.new),
    ),
    bars: (series) => BrutalBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, BrutalSeries.new),
    ),
    lines: (series) => BrutalLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, BrutalSeries.new),
    ),
  ),
  'carbon': (
    wrap: carbon.wrapLook,
    pie: (shares) =>
        CarbonPieChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => CarbonBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => CarbonLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'civic': (
    wrap: civic.wrapLook,
    pie: (shares) => CivicPieChart(
      title: const Text('Spent'),
      slices: _each(shares, CivicPieSlice.new),
    ),
    bars: (series) => CivicBarChart(
      title: const Text('Visits'),
      labels: _names(series.first),
      series: _of(series, CivicChartSeries.new),
    ),
    lines: (series) => CivicLineChart(
      title: const Text('Visits'),
      labels: _names(series.first),
      series: _of(series, CivicChartSeries.new),
    ),
  ),
  'clay': (
    wrap: clay.wrapLook,
    pie: (shares) =>
        ClayPieChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => ClayBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => ClayLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'comic': (
    wrap: comic.wrapLook,
    pie: (shares) => ComicPieChart(
      centre: '',
      unit: '',
      slices: _each(shares, ComicSlice.new),
    ),
    bars: (series) => ComicChart(
      type: ComicChartType.bar,
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, ComicChartSeries.new),
    ),
    lines: (series) => ComicLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, ComicChartSeries.new),
    ),
  ),
  'cyberdeck': (
    wrap: cyberdeck.wrapLook,
    pie: (shares) =>
        CyberdeckDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => CyberdeckBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => CyberdeckLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'fluent2': (
    wrap: fluent2.wrapLook,
    pie: (shares) => Fluent2PieChart(
      semanticLabel: 'Spent',
      slices: _each(shares, Fluent2PieSlice.new),
    ),
    bars: null,
    lines: (series) => Fluent2LineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, Fluent2ChartSeries.new),
    ),
  ),
  'frosted': (
    wrap: frosted.wrapLook,
    pie: (shares) => FrostedPieChart(
      label: 'Spent',
      slices: _each(shares, FrostedPieSlice.new),
    ),
    bars: (series) => FrostedBarChart(
      label: 'Visits',
      labels: _names(series.first),
      series: _of(series, FrostedChartSeries.new),
    ),
    lines: (series) => FrostedLineChart(
      label: 'Visits',
      labels: _names(series.first),
      series: _of(series, FrostedChartSeries.new),
    ),
  ),
  'gloss': (
    wrap: gloss.wrapLook,
    pie: (shares) => GlossPieChart(
      semanticLabel: 'Spent',
      slices: _each(shares, GlossSlice.new),
    ),
    bars: (series) => GlossBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, GlossSeries.new),
    ),
    lines: (series) => GlossLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, GlossSeries.new),
    ),
  ),
  'hologram': (
    wrap: hologram.wrapLook,
    pie: (shares) => HologramDonutChart(
      semanticLabel: 'Spent',
      slices: _each(shares, HologramChartSlice.new),
    ),
    bars: (series) => HologramBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, HologramChartSeries.new),
    ),
    lines: (series) => HologramLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, HologramChartSeries.new),
    ),
  ),
  'hyper': (
    wrap: hyper.wrapLook,
    pie: (shares) =>
        HyperDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => HyperBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => HyperLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'keycap': (
    wrap: keycap.wrapLook,
    pie: (shares) => KeycapDonutChart(
      semanticLabel: 'Spent',
      slices: [for (final (i, v) in shares.indexed) ('Share $i', v)],
    ),
    bars: (series) => KeycapBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, KeycapChartSeries.new),
    ),
    lines: (series) => KeycapLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, KeycapChartSeries.new),
    ),
  ),
  'lacquer': (
    wrap: lacquer.wrapLook,
    pie: (shares) =>
        LacquerPieChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => LacquerBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => LacquerLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'ledger': (
    wrap: ledger.wrapLook,
    pie: (shares) => LedgerPieChart(
      label: const Text('Spent'),
      shares: _each(shares, LedgerShare.new),
    ),
    bars: null,
    lines: null,
  ),
  'liquid_glass': (
    wrap: liquid_glass.wrapLook,
    pie: (shares) => GlassPieChart(
      semanticLabel: 'Spent',
      slices: [
        for (final (i, v) in shares.indexed)
          GlassPieSlice(label: 'Share $i', value: v),
      ],
    ),
    bars: (series) => GlassBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: [
        for (final (i, v) in series.indexed)
          GlassChartSeries(label: 'Series $i', values: v),
      ],
    ),
    lines: (series) => GlassLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: [
        for (final (i, v) in series.indexed)
          GlassChartSeries(label: 'Series $i', values: v),
      ],
    ),
  ),
  'material_expressive': (
    wrap: material_expressive.wrapLook,
    pie: (shares) => ExpressivePieChart(
      semanticLabel: 'Spent',
      points: _each(shares, ExpressiveChartPoint.new),
    ),
    bars: null,
    lines: null,
  ),
  'minimal': (
    wrap: minimal.wrapLook,
    pie: (shares) => MinimalPieChart(
      semanticLabel: 'Spent',
      slices: _each(shares, MinimalChartSlice.new),
    ),
    bars: null,
    lines: (series) => MinimalLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, MinimalChartSeries.new),
    ),
  ),
  'neumorphism': (
    wrap: neumorphism.wrapLook,
    pie: (shares) => NeumorphicPieChart(
      semanticLabel: 'Spent',
      slices: _each(shares, NeumorphicPieSlice.new),
    ),
    bars: (series) => NeumorphicBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, NeumorphicChartSeries.new),
    ),
    lines: (series) => NeumorphicLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, NeumorphicChartSeries.new),
    ),
  ),
  'northern_lights': (
    wrap: northern_lights.wrapLook,
    pie: (shares) =>
        AuroraDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => AuroraBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => AuroraLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'nothing': (
    wrap: nothing.wrapLook,
    pie: (shares) =>
        NothingDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => NothingBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => NothingLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'one_ui': (
    wrap: one_ui.wrapLook,
    pie: (shares) =>
        OneDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => OneBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => OneLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'pixel_art': (
    wrap: pixel_art.wrapLook,
    pie: (shares) => PixelDonutChart(
      semanticLabel: 'Spent',
      slices: _each(shares, PixelChartSlice.new),
    ),
    bars: (series) => PixelBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, PixelChartSeries.new),
    ),
    lines: (series) => PixelLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, PixelChartSeries.new),
    ),
  ),
  'polariscope': (
    wrap: polariscope.wrapLook,
    pie: (shares) =>
        PolariscopeDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => PolariscopeBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => PolariscopeLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'retro_desktop': (
    wrap: retro_desktop.wrapLook,
    pie: (shares) => RetroDesktopPieChart(
      semanticLabel: 'Spent',
      labels: _names(shares),
      series: [RetroDesktopChartSeries('Spent', shares)],
    ),
    bars: (series) => RetroDesktopBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, RetroDesktopChartSeries.new),
    ),
    lines: (series) => RetroDesktopLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, RetroDesktopChartSeries.new),
    ),
  ),
  'sketch': (
    wrap: sketch.wrapLook,
    pie: (shares) =>
        SketchPieChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => SketchBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => SketchLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'spectrum': (
    wrap: spectrum.wrapLook,
    pie: (shares) =>
        SpectrumDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => SpectrumBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => SpectrumLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'mac_os_9': (
    wrap: mac_os_9.wrapLook,
    pie: (shares) =>
        MacOs9PieChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: null,
    lines: (series) => MacOs9LineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'streamline': (
    wrap: streamline.wrapLook,
    pie: (shares) =>
        StreamlineDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => StreamlineBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => StreamlineLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'studio': (
    wrap: studio.wrapLook,
    pie: (shares) => StudioPieChart(
      semanticLabel: 'Spent',
      slices: _each(shares, StudioSlice.new),
    ),
    bars: (series) => StudioBarChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, StudioSeries.new),
    ),
    lines: (series) => StudioLineChart(
      semanticLabel: 'Visits',
      labels: _names(series.first),
      series: _of(series, StudioSeries.new),
    ),
  ),
  'terminal': (
    wrap: terminal.wrapLook,
    pie: null,
    bars: null,
    lines: (series) => TermLineChart(
      series: [
        for (final (i, v) in series.indexed)
          TermSeries(label: 'Series $i', values: v),
      ],
    ),
  ),
  'weui': (
    wrap: weui.wrapLook,
    pie: (shares) =>
        WeDonutChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: (series) => WeBarChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
    lines: (series) => WeLineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
  'windows_95': (
    wrap: windows_95.wrapLook,
    pie: (shares) =>
        Win95PieChart(semanticLabel: 'Spent', slices: _slices(shares)),
    bars: null,
    lines: (series) => Win95LineChart(
      semanticLabel: 'Visits',
      categories: _names(series.first),
      series: _raw(series),
    ),
  ),
};

// How many shares and how many series a chart is asked for.
const _shares = 5, _series = 3;

// The size of a chart's cell.
const _cell = Size(360, 420);

// Colours nearer to each other than this look alike, in OKLab, where black and
// white are 100 apart.
const _alike = 5.0;

// These draw in one ink on purpose. Their bars and shares are told apart by a
// pattern, and their lines by dashes or by the marks at their points.
const _byPattern = {
  'retro_desktop/one-bit',
  'pixel_art/handheld',
  'pixel_art/one_ink',
};

typedef _Lab = ({double l, double a, double b});

/// How a share, a bar or a line looks: its colour within, that of what stands
/// out most from the ground, as an outline or a hatching does, and how light it
/// is from place to place.
typedef _Mark = ({_Lab within, _Lab ink, List<double> pattern});

double _apart(_Lab one, _Lab other) =>
    100 *
    math.sqrt(
      math.pow(one.l - other.l, 2) +
          math.pow(one.a - other.a, 2) +
          math.pow(one.b - other.b, 2),
    );

double _differ(_Mark one, _Mark other, {required bool byPattern}) {
  if (!byPattern) {
    return math.max(
      _apart(one.within, other.within),
      _apart(one.ink, other.ink),
    );
  }
  final n = math.min(one.pattern.length, other.pattern.length);
  var sum = 0.0;
  for (var i = 0; i < n; i++) {
    sum += (one.pattern[i] - other.pattern[i]).abs();
  }
  return 100 * sum / n;
}

double _linear(double v) =>
    v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

_Lab _lab(double red, double green, double blue) {
  final r = _linear(red / 255), g = _linear(green / 255);
  final b = _linear(blue / 255);
  double root(double v) => math.pow(v, 1 / 3).toDouble();
  final l = root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

/// A picture of the page.
class _Picture {
  _Picture(this.pixels, this.width);

  final Uint8List pixels;
  final int width;

  int at(int x, int y) => 4 * (y * width + x);

  /// How far two places are apart in colour, from 0 to 765.
  int differ(int one, int other) {
    var sum = 0;
    for (var c = 0; c < 3; c++) {
      sum += (pixels[one + c] - pixels[other + c]).abs();
    }
    return sum;
  }

  /// The colour of [places] together.
  _Lab colour(List<int> places) {
    var red = 0.0, green = 0.0, blue = 0.0;
    for (final i in places) {
      red += pixels[i];
      green += pixels[i + 1];
      blue += pixels[i + 2];
    }
    final n = places.length;
    return _lab(red / n, green / n, blue / n);
  }

  /// The mark with the places [within] it and [around] it, on the ground whose
  /// colour is at [ground] of a place.
  _Mark mark(List<int> within, List<int> around, int Function(int at) ground) {
    final far = [for (final i in around) differ(i, ground(i))];
    final most = far.reduce(math.max);
    return (
      within: colour(within),
      ink: colour([
        for (final (k, i) in around.indexed)
          if (far[k] * 4 >= most * 3) i,
      ]),
      pattern: [
        for (final i in within)
          _lab(
            pixels[i].toDouble(),
            pixels[i + 1].toDouble(),
            pixels[i + 2].toDouble(),
          ).l,
      ],
    );
  }

  /// The one share of [pie], which is at [rect].
  _Mark share(RawPieChart pie, Rect rect) {
    final room = pie.padding.resolve(TextDirection.ltr).deflateRect(rect);
    final radius = room.shortestSide / 2, hole = radius * pie.holeRadius;
    final band = radius - hole;
    final x = room.center.dx.round(), y = room.center.dy.round();
    List<int> ring(double from, double to) => [
      for (var dy = -radius.ceil() - 2; dy < radius + 2; dy++)
        for (var dx = -radius.ceil() - 2; dx < radius + 2; dx++)
          if (Offset(dx + 0.5, dy + 0.5).distance case final d
              when d > from && d < to)
            at(x + dx, y + dy),
    ];
    final corner = at(x + (radius * 0.95).round(), y + (radius * 0.95).round());
    return mark(
      ring(hole + band / 4, radius - band / 4),
      ring(hole - 2, radius + 2),
      (_) => corner,
    );
  }

  /// The bar or the line that cell [i] of the row at [top] has more than its
  /// first cell, or null if there is none.
  _Mark? added(int i, int top, {required bool line}) {
    final dx = _cell.width.round();
    int base(int place) => place - 4 * i * dx;
    final far = <(int, int), int>{};
    var most = 0;
    for (var y = top; y < top + _cell.height; y++) {
      for (var x = i * dx; x < (i + 1) * dx; x++) {
        final by = differ(at(x, y), at(x - i * dx, y));
        if (by > 24) far[(x, y)] = by;
        most = math.max(most, by);
      }
    }
    // A plot's own ground may change a little with the values.
    far.removeWhere((_, by) => by * 3 < most);
    if (far.isEmpty) return null;
    final xs = [for (final (x, _) in far.keys) x];
    final ys = [for (final (_, y) in far.keys) y];
    final left = xs.reduce(math.min), foot = ys.reduce(math.max);
    final wide = xs.reduce(math.max) - left, head = ys.reduce(math.min);
    final high = foot - head;
    List<int> part(double from, double to, double down, double end) => [
      for (var y = (head + high * down).ceil(); y <= head + high * end; y++)
        for (var x = (left + wide * from).ceil(); x <= left + wide * to; x++)
          at(x, y),
    ];
    // Of a line what is between its first two points; of a bar the upper half,
    // for its colour without the outline.
    if (!line) return mark(part(0.3, 0.7, 0.15, 0.5), part(0, 1, 0, 0.5), base);
    final between = part(0.08, 0.25, 0, 0.5);
    final drawn = mark(between, between, base);
    return (within: drawn.ink, ink: drawn.ink, pattern: drawn.pattern);
  }
}

/// The charts of [look]: five pies of one whole share each; three bars and then
/// three lines, each alone in its chart, after a chart without it.
List<({String kind, List<Widget> charts})> _charts(_Look look) => [
  if (look.pie case final pie?)
    (
      kind: 'shares',
      charts: [
        for (var i = 0; i < _shares; i++)
          pie([for (var k = 0; k < _shares; k++) k == i ? 10 : 0]),
      ],
    ),
  for (final (kind, chart, high) in [
    ('bars', look.bars, 1),
    ('lines', look.lines, 3),
  ])
    if (chart != null)
      (
        kind: kind,
        charts: [
          for (var i = -1; i < _series; i++)
            chart([
              for (var k = 0; k < _series; k++)
                // The last value is the same in all, so that their axes are.
                [for (var n = 0; n < high; n++) k == i ? 10 : 0, 10],
            ]),
        ],
      ),
];

void main() {
  for (final MapEntry(key: name, value: look) in _looks.entries) {
    testWidgets('$name draws no two alike', (tester) async {
      final rows = _charts(look);
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(
          _cell.width * _shares,
          _cell.height * rows.length,
        );
      addTearDown(tester.view.reset);
      const shot = ValueKey('shot');
      final alike = <String>[];
      final swatches = site.looks[name]!;
      for (final (style, palette) in [
        for (final style in swatches.styles.keys) (style, null),
        for (final palette in swatches.palettes) (null, palette.id),
      ]) {
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            RepaintBoundary(
              key: shot,
              child: look.wrap(
                brightness,
                style,
                palette,
                GlobalKey<NavigatorState>(),
                (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: true),
                  child: child!,
                ),
                Column(
                  children: [
                    for (final row in rows)
                      SizedBox(
                        height: _cell.height,
                        child: Row(
                          children: [
                            for (final chart in row.charts)
                              SizedBox.fromSize(
                                size: _cell,
                                child: ClipRect(
                                  child: OverflowBox(
                                    maxHeight: double.infinity,
                                    alignment: Alignment.topCenter,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: chart,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 2));
          await tester.pump(const Duration(seconds: 2));
          final picture = await tester.runAsync(() async {
            final image = await tester
                .renderObject<RenderRepaintBoundary>(find.byKey(shot))
                .toImage();
            final data = await image.toByteData();
            final width = image.width;
            image.dispose();
            return _Picture(data!.buffer.asUint8List(), width);
          });
          final pies = find.byType(RawPieChart);
          final byPattern = _byPattern.contains('$name/$style');
          for (final (r, row) in rows.indexed) {
            if (byPattern && row.kind == 'lines') continue;
            final marks = [
              if (row.kind == 'shares')
                for (var i = 0; i < _shares; i++)
                  picture!.share(
                    tester.widget(pies.at(i)),
                    tester.getRect(pies.at(i)),
                  )
              else
                for (var i = 1; i <= _series; i++)
                  picture!.added(
                    i,
                    (r * _cell.height).round(),
                    line: row.kind == 'lines',
                  ),
            ];
            for (final (i, one) in marks.indexed) {
              for (final (k, other) in marks.indexed.skip(i + 1)) {
                final by = one == null || other == null
                    ? 0.0
                    : _differ(one, other, byPattern: byPattern);
                if (by >= _alike) continue;
                alike.add(
                  '${row.kind} ${i + 1} and ${k + 1} in '
                  '${style ?? palette}, ${brightness.name}: '
                  '${by.toStringAsFixed(1)}',
                );
              }
            }
          }
        }
      }
      expect(alike, isEmpty);
    });
  }
}
