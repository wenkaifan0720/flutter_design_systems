// The app frame: the host, the screen and the page change, a block cut in
// from the reading end.
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The app frame page.
Widget kitAppDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'App frame',
  sections: const [_Frame()],
);

class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) {
    final t = context.cyberdeckTheme.textTheme;
    return KitSection(
      title: 'Host and page change',
      note: 'CyberdeckHost once over the navigator; CyberdeckScreen per page.',
      children: [
        Text(
          'A pushed page is cut in from the reading end, its leading edge a '
          'line of the fill ink; back reverses it.',
          style: t.body,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CyberdeckButton(
            icon: Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? LucideIcons.arrowLeft
                  : LucideIcons.arrowRight,
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => CyberdeckScreen(
                  topBar: CyberdeckAppBar(
                    title: 'Pushed',
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  body: CyberdeckCard(
                    child: Text('A page, cut in.', style: t.body),
                  ),
                ),
              ),
            ),
            child: const Text('Push a page'),
          ),
        ),
      ],
    );
  }
}
