import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'sheets/selection.dart';

void main() => runApp(const Gallery());

/// The gallery: `#/selection?night` style links choose the sheet and field.
class Gallery extends StatefulWidget {
  const Gallery({super.key});

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  late Brightness _brightness = Uri.base.fragment.contains('day')
      ? Brightness.light
      : Brightness.dark;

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
    home: Builder(
      builder: (context) => Column(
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
              _ => const SelectionSheet(),
            },
          ),
        ],
      ),
    ),
  );
}
