import 'package:brutal_ui/brutal_ui.dart';

import '../kit.dart';
import 'navigation.dart' show kitSpecimenAppShell;

/// The app frame: a page, and the app's places and act round a root.
Widget kitAppDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'App frame',
  sections: [
    KitSection(
      title: 'A page',
      note:
          'The bar with its way back, the body in the page margins, the one '
          'action fixed at the foot on a rule.',
      children: [_Framed(height: 420, child: kitSpecimenScreen())],
    ),
    KitSection(
      title: 'Places and the act',
      note:
          'The bar of places on a phone (a rail on a tablet, the side list on '
          'a desktop); the act is the signal square over the page, which '
          'keeps it clear.',
      children: [_Framed(height: 480, child: kitSpecimenAppShell())],
    ),
  ],
);

/// A whole screen drawn in a box of the page, in its rule.
class _Framed extends StatelessWidget {
  const _Framed({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: context.brutalTheme.colors.paper,
        border: context.brutalTheme.colors.foreground,
        foreground: context.brutalTheme.colors.foreground,
      ),
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: ClipRect(child: child),
      ),
    ),
  );
}

Widget kitSpecimenScreen() => Builder(
  builder: (context) {
    final t = context.brutalTheme.textTheme;
    return BrutalScreen(
      topBar: BrutalAppBar(
        title: const Text('Low Tide'),
        onBack: () => kitFeedback(context, 'Back to Events.'),
      ),
      footer: BrutalButton.filled(
        onPressed: () => kitFeedback(context, 'Two tickets held.'),
        child: const Text('Buy tickets'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Sat 21 Nov · Hall 4', style: t.secondary),
          const SizedBox(height: BrutalSpacing.small),
          Text('Low Tide', style: t.headline),
          const SizedBox(height: BrutalSpacing.regular),
          Text(
            'Doors at 19:00, the band at 20:00. Standing only; the bar '
            'closes at 23:30.',
            style: t.body,
          ),
        ],
      ),
    );
  },
);
