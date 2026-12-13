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

  String get _sheet {
    final f = Uri.base.fragment;
    final q = f.indexOf('?');
    return (q < 0 ? f : f.substring(0, q)).replaceAll('/', '');
  }

  @override
  Widget build(BuildContext context) => PolariscopeApp(
    title: 'Polariscope',
    brightness: _brightness,
    debugShowCheckedModeBanner: false,
    // `rtl`, `big` (200% text) and `still` (Reduce Motion) in the query
    // walk the gallery in those settings.
    builder: (context, child) {
      final q = _query.split('&');
      Widget c = child!;
      if (q.contains('rtl')) {
        c = Directionality(textDirection: TextDirection.rtl, child: c);
      }
      if (q.contains('big') || q.contains('still')) {
        final m = MediaQuery.of(context);
        c = MediaQuery(
          data: m.copyWith(
            textScaler: q.contains('big') ? const TextScaler.linear(2) : null,
            disableAnimations: q.contains('still') ? true : null,
          ),
          child: c,
        );
      }
      return c;
    },
    home: Builder(
      builder: (context) => _sheet == 'today'
          ? const StintToday()
          : _sheet == 'gate'
          ? const GateSheet()
          : _sheet == 'gate-more'
          ? const GateMoreSheet()
          : _sheet == 'gate-m2'
          ? const GateM2Sheet()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Polariscope')),
                      PolariscopeIconButton(
                        icon: PolariscopeIcon(
                          _brightness == Brightness.dark
                              ? PolariscopeIcons.sun
                              : PolariscopeIcons.moon,
                        ),
                        semanticLabel: _brightness == Brightness.dark
                            ? 'Day'
                            : 'Night',
                        onPressed: () => setState(
                          () => _brightness = _brightness == Brightness.dark
                              ? Brightness.light
                              : Brightness.dark,
                        ),
                      ),
                    ],
                  ),
                ),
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
                    _ => const PartsSheet(),
                  },
                ),
              ],
            ),
    ),
  );
}
