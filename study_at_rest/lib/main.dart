import 'package:flutter/scheduler.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
// ignore: implementation_imports
import 'package:polariscope_ui/src/material/resting.dart' show RestingView;
import 'package:polariscope_ui_example/sheets/charts.dart';
import 'package:polariscope_ui_example/sheets/forms.dart';
import 'package:polariscope_ui_example/sheets/lists.dart';
import 'package:polariscope_ui_example/sheets/overlays.dart';
import 'package:polariscope_ui_example/sheets/parts.dart';
import 'package:polariscope_ui_example/sheets/pickers.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_polariscope/design/theme.dart' as site;
import 'package:stint_polariscope/stint_polariscope.dart';

import 'filled.dart';
import 'panel.dart';

/// The study's page: Stint and the gallery's sheets, with the bands' settings
/// beside them. `?page=today|tasks|time|filled|controls|forms|lists|charts|pickers
/// &preset=vivid|standard|quiet|plain&bands=strength,cover,width,colors,shift
/// &dye=clear|amber|blue|green&theme=day|night&phone=1&bar=0&still=1&slow=8&rtl=1&text=1.5`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await polariscopeLoadFonts();
  final q = Uri.base.queryParameters;
  timeDilation = double.tryParse(q['slow'] ?? '') ?? 1;
  runApp(Study(q));
}

const _presets = {
  'vivid': PolariscopeEffects.vivid,
  'standard': PolariscopeEffects.standard,
  'quiet': PolariscopeEffects.quiet,
  'plain': PolariscopeEffects.plain,
};

const _dyes = {
  'clear': PolariscopeDye.clear,
  'amber': PolariscopeDye.amber,
  'blue': PolariscopeDye.blue,
  'green': PolariscopeDye(Color(0xFF2FB38A)),
};

class Study extends StatefulWidget {
  const Study(this.q, {super.key});
  final Map<String, String> q;
  @override
  State<Study> createState() => _StudyState();
}

class _StudyState extends State<Study> {
  late String page = widget.q['page'] ?? 'today';
  late bool day = widget.q['theme'] != 'night';
  late bool phone = widget.q['phone'] == '1';
  late String preset = _presets.containsKey(widget.q['preset'])
      ? widget.q['preset']!
      : 'standard';
  late String dye = _dyes.containsKey(widget.q['dye'])
      ? widget.q['dye']!
      : 'clear';
  late PolariscopeBands bands = _read(widget.q['bands']);
  late final bool bar = widget.q['bar'] != '0';
  late final bool still = widget.q['still'] == '1';

  PolariscopeBands _read(String? v) {
    final n = [
      for (final s in (v ?? '').split(',')) double.tryParse(s) ?? -1.0,
    ];
    final own = _presets[preset]!.bands;
    final drift = double.tryParse(widget.q['drift'] ?? '') ?? 0.0;
    if (n.length != 5 || n.any((x) => x < 0)) return own.copyWith(drift: drift);
    return PolariscopeBands(
      strength: n[0],
      cover: n[1],
      width: n[2],
      colors: n[3],
      shift: n[4],
      drift: drift,
    );
  }

  @override
  void initState() {
    super.initState();
    // ?step=<ms>: how long drifting bands stand between two steps, to compare.
    final step = int.tryParse(widget.q['step'] ?? '');
    if (step != null) RestingView.driftStep = Duration(milliseconds: step);
    site.studyTheme = (own) => own.copyWith(
      effects: _presets[preset]!.copyWith(bands: bands),
      dye: _dyes[dye],
    );
  }

  Widget _page() {
    final sheet = switch (page) {
      'controls' => const PartsSheet(),
      'forms' => const FormsSheet(),
      'lists' => const ListsSheet(),
      'charts' => const ChartsSheet(),
      'pickers' => const PickersSheet(),
      'filled' => const FilledSheet(),
      'cards' => const CardsSheet(),
      'touch' => const TouchSheet(),
      'menus' => const OverlaysSheet(),
      'blank' => const BlankSheet(),
      _ => null,
    };
    if (sheet != null) {
      return PolariscopeApp(
        key: ValueKey((page, phone)),
        theme: site.siteTheme(null, null, Brightness.light),
        darkTheme: site.siteTheme(null, null, Brightness.dark),
        brightness: day ? Brightness.light : Brightness.dark,
        debugShowCheckedModeBanner: false,
        home: sheet,
        builder: (context, child) => Directionality(
          textDirection: widget.q['rtl'] == '1'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child!,
        ),
      );
    }
    return StintPolariscope(
      key: ValueKey((page, day, phone)),
      launch: StintLaunch(
        place: Place.values.asNameMap()[page] ?? Place.today,
        appearance: day ? Appearance.day : Appearance.night,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = Builder(
      builder: (context) {
        final data = MediaQuery.of(context).copyWith(
          disableAnimations: still,
          textScaler: TextScaler.linear(
            double.tryParse(widget.q['text'] ?? '') ?? 1,
          ),
        );
        return Center(
          child: LayoutBuilder(
            builder: (context, box) {
              final size = phone
                  ? Size(
                      box.maxWidth.clamp(0, 390),
                      box.maxHeight.clamp(0, 844),
                    )
                  : box.biggest;
              return ClipRect(
                child: SizedBox.fromSize(
                  size: size,
                  child: MediaQuery(
                    data: data.copyWith(size: size),
                    child: _page(),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
    final panel = Panel(
      bands: bands,
      onBands: (b) => setState(() => bands = b),
      rows: [
        (
          'Page',
          page,
          {
            'today': 'Today',
            'tasks': 'Tasks',
            'time': 'Time',
            'filled': 'Filled pieces',
            'cards': 'Cards',
            'touch': 'Touch',
            'controls': 'Controls',
            'forms': 'Forms',
            'lists': 'Lists',
            'pickers': 'Pickers',
            'charts': 'Charts',
          },
          (v) => setState(() => page = v),
        ),
        (
          'Light',
          day ? 'day' : 'night',
          {'day': 'Day', 'night': 'Night'},
          (v) {
            setState(() => day = v == 'day');
          },
        ),
        (
          'Screen',
          phone ? 'phone' : 'desktop',
          {'desktop': 'Desktop', 'phone': 'Phone'},
          (v) => setState(() => phone = v == 'phone'),
        ),
        (
          'Dye',
          dye,
          {
            'clear': 'Clear',
            'amber': 'Amber',
            'blue': 'Blue',
            'green': 'Green',
          },
          (v) => setState(() => dye = v),
        ),
        (
          'Preset',
          preset,
          {
            'vivid': 'Vivid',
            'standard': 'Standard',
            'quiet': 'Quiet',
            'plain': 'Plain',
          },
          (v) {
            setState(() {
              preset = v;
              bands = _presets[v]!.bands.copyWith(drift: bands.drift);
            });
          },
        ),
      ],
      code: _code,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery.fromView(
        view: View.of(context),
        child: ColoredBox(
          color: const Color(0xFF2B2E33),
          child: !bar
              ? app
              : LayoutBuilder(
                  builder: (context, box) => box.maxWidth >= 900
                      ? Row(
                          children: [
                            Expanded(child: app),
                            SizedBox(width: 280, child: panel),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: app),
                            SizedBox(
                              height: box.maxHeight * 0.42,
                              child: panel,
                            ),
                          ],
                        ),
                ),
        ),
      ),
    );
  }

  String _code() {
    String n(double v) {
      final s = v.toStringAsFixed(2);
      return s.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    final own = _presets[preset]!;
    final tint = switch (dye) {
      'amber' => '\n  dye: PolariscopeDye.amber,',
      'blue' => '\n  dye: PolariscopeDye.blue,',
      'green' => '\n  dye: const PolariscopeDye(Color(0xFF2FB38A)),',
      _ => '',
    };
    final effects = bands == own.bands
        ? 'PolariscopeEffects.$preset'
        : 'PolariscopeEffects.$preset.copyWith(\n'
              '    bands: const PolariscopeBands(\n'
              '      strength: ${n(bands.strength)},\n'
              '      cover: ${n(bands.cover)},\n'
              '      width: ${n(bands.width)},\n'
              '      colors: ${n(bands.colors)},\n'
              '      shift: ${n(bands.shift)},\n'
              '      drift: ${n(bands.drift)},\n'
              '    ),\n'
              '  )';
    return 'PolariscopeThemeData.${day ? 'day' : 'night'}(\n'
        '  effects: $effects,$tint\n)';
  }
}
