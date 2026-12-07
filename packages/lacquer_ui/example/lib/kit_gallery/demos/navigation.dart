/// Lacquer's chrome: the top bar, and the places at a phone's foot, down a
/// rail and in a side column, the current one on the tabs' lacquer plaque.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The navigation page.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Bars, tabs and navigation',
  sections: [
    KitSection(
      title: 'Top bar',
      children: [
        _Framed(
          height: LacquerAppBar.height + LacquerZigzagBand.height,
          child: LacquerAppBar(
            title: Text('Library'),
            actions: [
              LacquerIconButton(
                icon: const Icon(LucideIcons.plus),
                semanticLabel: 'Add a book',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ],
    ),
    const KitSection(
      title: 'Places',
      note: 'The current place on the tabs’ red lacquer plaque, at a phone’s foot, on a rail and in a side column.',
      children: [
        _Places(width: 390),
        _Places(width: 720),
        _Places(width: 1100),
      ],
    ),
    KitSection(
      title: 'A host in the other light',
      note: 'LacquerHost installs the look in one widget: here the page’s lacquer in the other light.',
      children: [
        LacquerHost(
          theme: kitTheme(Brightness.light),
          darkTheme: kitTheme(Brightness.dark),
          brightness: brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          // The other light's own lacquer under its caption and frame.
          child: Builder(
            builder: (context) => ColoredBox(
              color: context.lacquerTheme.colors.background,
              child: const Padding(
                padding: EdgeInsets.all(LacquerSpacing.medium),
                child: _Places(width: 390),
              ),
            ),
          ),
        ),
      ],
    ),
  ],
);

// [child] in a hairline frame at least [height] tall, taller when its words
// grow.
class _Framed extends StatelessWidget {
  const _Framed({required this.child, required this.height});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colors.line, width: theme.stroke),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: child,
      ),
    );
  }
}

class _Places extends StatefulWidget {
  const _Places({required this.width});

  final double width;

  @override
  State<_Places> createState() => _PlacesState();
}

class _PlacesState extends State<_Places> {
  int _at = 0;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = (box.maxWidth / widget.width).clamp(0.0, 1.0);
        // The window grows with the words, so every place shows at any size.
        final tall = MediaQuery.textScalerOf(context).scale(220);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'At ${widget.width.round()} wide',
              style: theme.textTheme.secondary,
            ),
            const SizedBox(height: LacquerSpacing.small),
            ExcludeSemantics(
              child: SizedBox(
                width: widget.width * scale,
                height: tall * scale,
                child: FittedBox(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: widget.width,
                    height: tall,
                    child: _Framed(
                      height: tall,
                      child: MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          size: Size(widget.width, tall),
                          padding: EdgeInsets.zero,
                        ),
                        child: LacquerScaffold(
                          destinations: const [
                            LacquerDestination(
                              icon: Icon(LucideIcons.libraryBig),
                              label: Text('Library'),
                            ),
                            LacquerDestination(
                              icon: Icon(LucideIcons.notebookPen),
                              label: Text('Notes'),
                            ),
                            LacquerDestination(
                              icon: Icon(LucideIcons.settings),
                              label: Text('Settings'),
                            ),
                          ],
                          selectedIndex: _at,
                          onDestinationSelected: (i) => setState(() => _at = i),
                          body: ColoredBox(color: theme.colors.background),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
