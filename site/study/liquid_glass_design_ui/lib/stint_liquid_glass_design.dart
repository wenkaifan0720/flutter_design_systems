import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/rendering.dart' show OpacityLayer, RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawAnimatedRowBuilder,
        RawBesideOrUnder,
        RawButton,
        RawCarousel,
        RawChipGroup,
        RawListSelection,
        RawListSelectionItem,
        RawListSelectionItemDetails,
        RawPlatformScope,
        RawSwapBuilder,
        rawLoadFonts,
        rawReduceMotionOf;

import 'design/settings.dart';
import 'design/theme.dart';

part 'src/files.dart';
part 'src/forms.dart';
part 'src/kit.dart';
part 'src/lists.dart';
part 'src/marks.dart';
part 'src/page.dart';
part 'src/photograph.dart';
part 'src/projects.dart';
part 'src/sheets.dart';
part 'src/talk.dart';
part 'src/time.dart';
part 'src/timer.dart';
part 'src/today.dart';
part 'src/wide.dart';
part 'src/workspace.dart';

/// Stint in the Liquid Glass look, opened from [launch]. Loads the glass and the edition's faces first, so the first frame has them.
Future<Widget> openStintLiquidGlassDesign(StintLaunch launch) async {
  await Future.wait([loadGlass(), _loadFonts()]);
  studioGradient = GlassLinearGradient.new;
  if (launch.photograph) await rootBundle.load(_asset(_meadow));
  return StintLiquidGlassDesign(launch: launch);
}

// Whether another app has the edition in it, as the documentation site does: its assets are under the package's name there.
bool _embedded = false;
String _asset(String path) => _embedded ? 'packages/stint_liquid_glass_design/$path' : path;

// The faces the edition's text asks for by name, Roboto and Noto Sans Arabic, from its own assets.
Future<void> _loadFonts() async {
  final listed = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets();
  _embedded = listed.contains('packages/stint_liquid_glass_design/assets/fonts/Roboto-Regular.ttf');
  String asset(String file) => _asset('assets/fonts/$file');

  await rawLoadFonts({
    'Roboto': [
      for (final face in const ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) asset('Roboto-$face.ttf'),
    ],
    'NotoSansArabic': [
      for (final weight in const [400, 700]) asset('NotoSansArabic-$weight.ttf'),
    ],
  });
}

/// Stint, the team planner, as an app of Apple's: the day's work lies on plain lists as in Reminders, a talk is one of Messages, and the timer
/// that runs plays over the five places as a song does in Music. Glass is only what floats over the page.
class StintLiquidGlassDesign extends StatefulWidget {
  const StintLiquidGlassDesign({this.launch = const StintLaunch(), this.repository, super.key});

  /// What the link asked for: the page, the language, light or dark.
  final StintLaunch launch;

  /// Where the workspace comes from; the launch's when null.
  final StintRepository? repository;

  @override
  State<StintLiquidGlassDesign> createState() => _AppState();
}

/// Blue, the look's own, then the five more of Apple's accent colours, for a host's palette menu.
final _palettes = [for (final palette in sitePalettes) StintPalette(palette.id, palette.swatches.first, label: palette.label)];

class _AppState extends State<StintLiquidGlassDesign> {
  late final c = StintController(widget.repository ?? widget.launch.createRepository(), launch: widget.launch, palettes: _palettes)..refresh();
  final workspace = GlobalKey<_WorkspaceState>();

  // The site's Style chips choose the glass too: the launch's preset, then each one they set. A link's `glass` wins at launch.
  String? _preset;

  @override
  void initState() {
    super.initState();
    if (Uri.base.queryParameters['glass'] != null) _preset = c.settings.preset;
    c.settings.addListener(_followPreset);
    _followPreset();
  }

  void _followPreset() {
    final preset = c.settings.preset;
    if (preset == _preset) return;
    _preset = preset;
    if (_styleNamed(preset) case final name?) glassStyle.value = name;
  }

  @override
  void dispose() {
    c.settings.removeListener(_followPreset);
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([c.settings, glassStyle, glassAmount]),
    builder: (context, _) {
      final s = c.settings, platform = RawPlatformScope.of(context);
      final tint = siteSettings.on(context, glassAmount.value);
      final asked = switch (s.appearance) {
        Appearance.dark => Brightness.dark,
        Appearance.light => Brightness.light,
        Appearance.system => null,
      };
      return WidgetsApp(
        title: 'Stint · Liquid Glass',
        color: const Color(0xFF0088FF),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        supportedLocales: StintLanguage.locales,
        locale: s.language.locale,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => GlassPageRoute<T>(settings: settings, builder: builder),
        builder: (context, child) {
          // Stint is an iPhone and iPad app wherever it runs: in a browser on a Mac or a PC, phone or wide, it keeps iOS's rules (its touch
          // menus, a press's lens, its scrolling and indicator), and nothing marks a part before a press. Its sizes, and with them its menus,
          // are a Mac's in a desktop's wide window ([_Sizes]).
          return RawPlatformScope(
            platform: TargetPlatform.iOS,
            // The look's scrolling, by the platform in force: a plain WidgetsApp's reads the device's.
            child: ScrollConfiguration(
              behavior: const GlassScrollBehavior(),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  platformBrightness: asked,
                  // Stint writes its times on the 24-hour clock.
                  alwaysUse24HourFormat: true,
                  textScaler: s.scale == null ? MediaQuery.textScalerOf(context) : TextScaler.linear(s.scale!),
                ),
                child: _Sizes(
                  platform: platform,
                  child: Builder(builder: (context) => GlassHost(
                    brightness: asked,
                    accent: siteAccent(s.accent),
                    style: glassStyles[glassStyle.value],
                    tintAmount: tint,
                    pageColor: _Ink.ground.at(context),
                    textStyle: const TextStyle(fontFamily: 'Roboto', fontFamilyFallback: ['NotoSansArabic']),
                    child: StintTapTargets(
                      settings: s,
                      child: CallbackShortcuts(
                        bindings: {
                          // On a Mac Control-K is the field's: it deletes to the end of the line.
                          stintKey(LogicalKeyboardKey.keyK): () => workspace.currentState?.openSearch(),
                          stintKey(LogicalKeyboardKey.keyS): () => workspace.currentState?.save(),
                        },
                        child: StudioScope(crew: c.crew, host: workspace, child: child!),
                      ),
                    ),
                  )),
                ),
              ),
            ),
          );
        },
        home: _Workspace(c, photograph: widget.launch.photograph, key: workspace),
      );
    },
  );
}

/// A Mac's sizes in a desktop's window with room for the sidebar, over the app's routes too; a phone's and an iPad's elsewhere.
class _Sizes extends StatelessWidget {
  const _Sizes({required this.platform, required this.child});

  /// What it runs on.
  final TargetPlatform platform;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (platform) {
    TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux when MediaQuery.sizeOf(context).width >= 1024 => GlassDeviceScope(device: GlassDevice.desktop, child: child),
    _ => GlassDeviceScope(device: GlassDevice.mobile, child: child),
  };
}

/// The glass styles by name, from the loosest to the most rigid.
const glassStyles = {'Soap bubble': GlassStyle.soapBubble, 'Default': GlassStyle.standard, 'Ice': GlassStyle.ice};

/// How tinted all glass is, from -1 to 1 as [GlassHost.tintAmount]: the link's `amount`, Apple's Tint Amount slider in per cent (50 its
/// default), else 0.
final glassAmount = ValueNotifier<double>(switch (double.tryParse(Uri.base.queryParameters['amount'] ?? '')) {
  final percent? => percent.clamp(0, 100) / 50 - 1,
  null => 0,
});

/// The style in force: the link's `glass` (`?glass=soap`, say: a name of [glassStyles] or the start of one), else the site's preset, else
/// Default.
final glassStyle = ValueNotifier(_styleNamed(Uri.base.queryParameters['glass']) ?? 'Default');

// Among [glassStyles], the one [asked] names: the same letters, else the only one that starts with them.
String? _styleNamed(String? asked) {
  final want = _letters(asked ?? '');
  if (want.isEmpty) return null;
  final starts = [
    for (final k in glassStyles.keys)
      if (_letters(k).startsWith(want)) k,
  ];
  return starts.where((k) => _letters(k) == want).firstOrNull ?? (starts.length == 1 ? starts.single : null);
}

String _letters(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

/// This edition's own words: the glass styles to try, and what is said of a question put off.
extension _OwnWords on StintWords {
  String _say(String en, String ar, String zh, String es) => switch (language) {
    StintLanguage.en => en,
    StintLanguage.ar => ar,
    StintLanguage.zh => zh,
    StintLanguage.es => es,
  };

  String get glass => _say('Glass', 'الزجاج', '玻璃', 'Vidrio');

  /// A style of [glassStyles] by its name there.
  String glassStyleName(String name) => switch (name) {
    'Ice' => _say('Ice', 'جليد', '冰', 'Hielo'),
    'Soap bubble' => _say('Soap bubble', 'فقاعة صابون', '肥皂泡', 'Burbuja'),
    _ => _say('Default', 'افتراضي', '默认', 'Estándar'),
  };

  /// What is said of the questions put off.
  String putOff(int count) => _say('For later: ${number(count)}', 'لوقت لاحق: ${number(count)}', '稍后处理：${number(count)}', 'Para más tarde: ${number(count)}');
  String get role => _say('Role', 'الدور', '职责', 'Función');
  String get bringBack => _say('Show', 'إظهار', '显示', 'Mostrar');
}

/// A colour in light and dark mode, and a Mac's where that is another.
@immutable
class _Pair {
  const _Pair(this.light, this.dark, {this.mac, this.strong});
  final Color light, dark;

  /// What it is with a Mac's sizes, and where more contrast is asked for.
  final _Pair? mac, strong;
  Color at(BuildContext context) => switch ((mac, strong)) {
    (final mac?, _) when GlassDevice.of(context) == GlassDevice.desktop => mac.at(context),
    (_, final strong?) when GlassScope.highContrastOf(context) => strong.at(context),
    _ => _dark(context) ? dark : light,
  };
}

bool _dark(BuildContext context) => MediaQuery.platformBrightnessOf(context) == Brightness.dark;

/// The colours of the page and of what lies on it, from Apple's published system colours.
abstract final class _Ink {
  static const _window = _Pair(Color(0xFFFFFFFF), Color(0xFF1E1E1E));
  static const ground = _Pair(Color(0xFFF2F2F7), Color(0xFF000000), mac: _window);

  /// The page of a talk, and a card on it.
  static const talk = _Pair(Color(0xFFFFFFFF), Color(0xFF000000), mac: _window);
  static const onTalk = _Pair(Color(0xFFF2F2F7), Color(0xFF1C1C1E), mac: _Pair(Color(0xFFF7F7F7), Color(0xFF252525)));

  static const label = _Pair(Color(0xFF000000), Color(0xFFFFFFFF));
  static const secondary = _Pair(Color(0x993C3C43), Color(0x99EBEBF5), strong: _Pair(Color(0xCC3C3C43), Color(0xB3EBEBF5)));
  static const line = _Pair(Color(0x4A3C3C43), Color(0x99545458));
  static const fill = _Pair(Color(0x1F767680), Color(0x3D767680), strong: _Pair(Color(0x33767680), Color(0x52767680)));
  static const red = _Pair(Color(0xFFFF383C), Color(0xFFFF4245), strong: _Pair(Color(0xFFE9152D), Color(0xFFFF6165)));
  static const orange = _Pair(Color(0xFFFF8D28), Color(0xFFFF9230), strong: _Pair(Color(0xFFC55300), Color(0xFFFFA056)));
  static const green = _Pair(Color(0xFF34C759), Color(0xFF30D158), strong: _Pair(Color(0xFF008932), Color(0xFF4AD968)));

  static Color accent(BuildContext context) => GlassScope.accentOf(context);
}
