import 'package:flutter/scheduler.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'sheets/charts.dart';
import 'sheets/feedback.dart';
import 'sheets/forms.dart';
import 'sheets/gate.dart';
import 'sheets/gate_m2.dart';
import 'sheets/gate_more.dart';
import 'sheets/langs.dart';
import 'sheets/lists.dart';
import 'sheets/material.dart';
import 'sheets/navigation.dart';
import 'sheets/overlays.dart';
import 'sheets/parts.dart';
import 'sheets/pickers.dart';
import 'stint/today.dart';

void main() => runApp(const Gallery());

/// The gallery: `#/parts?night` style links choose the sheet and field.
class Gallery extends StatefulWidget {
  const Gallery({super.key});

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  @override
  void initState() {
    super.initState();
    // `slow` in the query runs every animation ten times slower, to shoot
    // motion frame by frame.
    if (_query.split('&').contains('slow')) timeDilation = 10;
  }

  late Brightness _brightness = _query.contains('day')
      ? Brightness.light
      : Brightness.dark;

  static String get _query {
    final f = Uri.base.fragment;
    final q = f.indexOf('?');
    return q < 0 ? '' : f.substring(q + 1);
  }

  late String _sheet = () {
    final f = Uri.base.fragment;
    final q = f.indexOf('?');
    final s = (q < 0 ? f : f.substring(0, q)).replaceAll('/', '');
    return s.isEmpty ? 'parts' : s;
  }();

  late PolariscopeEffects _effects = switch (_query.split('&')) {
    final q when q.contains('vivid') => PolariscopeEffects.vivid,
    final q when q.contains('quiet') => PolariscopeEffects.quiet,
    final q when q.contains('plain') => PolariscopeEffects.plain,
    _ => PolariscopeEffects.standard,
  };
  late bool _big = _query.split('&').contains('big');

  // `accent=amber` or `accent=blue` in the query dyes the plastic.
  late PolariscopeDye _dye = switch (_query.split('&')) {
    final q when q.contains('accent=amber') => PolariscopeDye.amber,
    final q when q.contains('accent=blue') => PolariscopeDye.blue,
    _ => PolariscopeDye.clear,
  };
  late bool _rtl = _query.split('&').contains('rtl');

  static const _sheets = {
    'parts': 'Parts',
    'forms': 'Forms',
    'pickers': 'Pickers',
    'lists': 'Lists and data',
    'navigation': 'Navigation',
    'overlays': 'Overlays',
    'feedback': 'Feedback',
    'charts': 'Charts',
    'material': 'The material',
    'langs': 'Languages',
    'today': 'Stint: today',
  };

  Widget _bar() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
    child: Wrap(
      spacing: 20,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Polariscope'),
        SizedBox(
          width: 220,
          child: PolariscopeSelect<String>(
            label: 'Sheet',
            value: _sheets.containsKey(_sheet) ? _sheet : 'parts',
            onChanged: (v) => setState(() => _sheet = v),
            items: [
              for (final e in _sheets.entries)
                PolariscopeSelectItem(value: e.key, label: e.value),
            ],
          ),
        ),
        PolariscopeSegmented<PolariscopeEffects>(
          semanticLabel: 'Effects',
          options: const [
            PolariscopeToggleOption(
              value: PolariscopeEffects.vivid,
              label: 'Vivid',
            ),
            PolariscopeToggleOption(
              value: PolariscopeEffects.standard,
              label: 'Standard',
            ),
            PolariscopeToggleOption(
              value: PolariscopeEffects.quiet,
              label: 'Quiet',
            ),
            PolariscopeToggleOption(
              value: PolariscopeEffects.plain,
              label: 'Plain',
            ),
          ],
          value: _effects,
          onChanged: (v) => setState(() => _effects = v),
        ),
        PolariscopeSegmented<PolariscopeDye>(
          semanticLabel: 'Accent',
          options: const [
            PolariscopeToggleOption(
              value: PolariscopeDye.clear,
              label: 'Clear',
            ),
            PolariscopeToggleOption(
              value: PolariscopeDye.amber,
              label: 'Amber',
            ),
            PolariscopeToggleOption(value: PolariscopeDye.blue, label: 'Blue'),
          ],
          value: _dye,
          onChanged: (v) => setState(() => _dye = v),
        ),
        PolariscopeSwitch(
          label: const Text('Night'),
          value: _brightness == Brightness.dark,
          onChanged: (v) => setState(
            () => _brightness = v ? Brightness.dark : Brightness.light,
          ),
        ),
        PolariscopeSwitch(
          label: const Text('200% text'),
          value: _big,
          onChanged: (v) => setState(() => _big = v),
        ),
        PolariscopeSwitch(
          label: const Text('Right to left'),
          value: _rtl,
          onChanged: (v) => setState(() => _rtl = v),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => PolariscopeApp(
    title: 'Polariscope',
    brightness: _brightness,
    theme: PolariscopeThemeData.day(dye: _dye),
    darkTheme: PolariscopeThemeData.night(dye: _dye),
    effects: _effects,
    debugShowCheckedModeBanner: false,
    // `rtl`, `big` (200% text) and `still` (Reduce Motion) in the query
    // walk the gallery in those settings.
    builder: (context, child) {
      final q = _query.split('&');
      Widget c = child!;
      if (_rtl) {
        c = Directionality(textDirection: TextDirection.rtl, child: c);
      }
      if (_big || q.contains('still')) {
        final m = MediaQuery.of(context);
        c = MediaQuery(
          data: m.copyWith(
            textScaler: _big ? const TextScaler.linear(2) : null,
            disableAnimations: q.contains('still') ? true : null,
          ),
          child: c,
        );
      }
      return c;
    },
    home: Builder(
      builder: (context) => _sheet == 'gate'
          ? const GateSheet()
          : _sheet == 'gate-more'
          ? const GateMoreSheet()
          : _sheet == 'gate-m2'
          ? const GateM2Sheet()
          : Column(
              children: [
                // `bare` in the query shows the sheet alone, without the bar.
                if (!_query.split('&').contains('bare')) _bar(),
                Expanded(
                  child: switch (_sheet) {
                    'forms' => const FormsSheet(),
                    'lists' => const ListsSheet(),
                    'material' => const MaterialSheet(),
                    'pickers' => const PickersSheet(),
                    'navigation' => const NavigationSheet(),
                    'overlays' => const OverlaysSheet(),
                    'feedback' => const FeedbackSheet(),
                    'charts' => const ChartsSheet(),
                    'langs' => const LangsSheet(),
                    'today' => const StintToday(),
                    _ => const PartsSheet(),
                  },
                ),
              ],
            ),
    ),
  );
}
