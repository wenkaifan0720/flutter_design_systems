/// Lacquer's foundations: the lacquers, the type, the ornament at
/// three scales.
library;

import 'package:lacquer_ui/lacquer_ui.dart';

import '../kit.dart';

/// The foundations page.
Widget kitFoundationsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Lacquer, type and ornament',
  sections: const [
    KitSection(
      title: 'Lacquers',
      note: 'Each set by day and by night; the brass is the one metal.',
      children: [_Palettes()],
    ),
    KitSection(title: 'Type', children: [_Type()]),
    KitSection(
      title: 'Ornament at three scales',
      note: 'A fan in a corner, a beaded rule under a head, a chain of lozenges along a bar.',
      children: [_Ornament()],
    ),
    KitSection(
      title: 'Page change',
      note: 'The new page stands in place and a glint of brass light crosses it; the page beneath dims.',
      children: [_PageChange()],
    ),
  ],
);

class _PageChange extends StatefulWidget {
  const _PageChange();

  @override
  State<_PageChange> createState() => _PageChangeState();
}

class _PageChangeState extends State<_PageChange> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: ClipRect(
      child: Navigator(
        pages: [
          LacquerPage<void>(
            name: 'shelf',
            child: _Leaf(
              title: 'Reading',
              action: 'Open Orlando',
              onPressed: () => setState(() => _open = true),
            ),
          ),
          if (_open)
            LacquerPage<void>(
              name: 'book',
              child: _Leaf(
                title: 'Orlando',
                action: 'Back to the shelf',
                onPressed: () => setState(() => _open = false),
              ),
            ),
        ],
        onDidRemovePage: (_) => setState(() => _open = false),
      ),
    ),
  );
}

class _Leaf extends StatelessWidget {
  const _Leaf({
    required this.title,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return ColoredBox(
      color: theme.colors.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: theme.textTheme.title),
            const SizedBox(height: LacquerSpacing.regular),
            LacquerButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}

class _Palettes extends StatelessWidget {
  const _Palettes();

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    return Wrap(
      spacing: LacquerSpacing.regular,
      runSpacing: LacquerSpacing.regular,
      children: [
        for (final p in kitPalettes)
          SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (final s
                        in theme.colors.brightness == Brightness.dark
                            ? p.darkSwatches
                            : p.swatches)
                      Container(
                        width: 32,
                        height: 32,
                        margin: const EdgeInsetsDirectional.only(end: 4),
                        decoration: BoxDecoration(
                          color: s,
                          border: Border.all(
                            color: theme.colors.lineStrong,
                            width: theme.stroke,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: LacquerSpacing.small),
                Text(p.label, style: theme.textTheme.body),
              ],
            ),
          ),
      ],
    );
  }
}

class _Type extends StatelessWidget {
  const _Type();

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme.textTheme;
    Widget row(String name, TextStyle style, String sample) => Padding(
      padding: const EdgeInsets.only(bottom: LacquerSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: t.secondary),
          Text(sample, style: style),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row('Display · Marcellus 30', t.display, 'The Great Gatsby'),
        row('Title · Marcellus 22', t.title, 'Now reading'),
        row('Heading · Marcellus 18', t.heading, 'Details'),
        row('Body · Jost 15', t.body, 'Page 188 of 304, begun on 9 November.'),
        row('Secondary · Jost 13.5', t.secondary, 'F. Scott Fitzgerald'),
        row('Label · Jost 11.5 tracked', t.label, 'SHELF'),
        row('Figure · Marcellus 38', t.figure, '17'),
      ],
    );
  }
}

class _Ornament extends StatelessWidget {
  const _Ornament();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: LacquerSpacing.large,
        runSpacing: LacquerSpacing.regular,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          LacquerFan(width: 96),
          LacquerFan(width: 56),
          LacquerLozenge(size: 12),
          LacquerSeal(),
        ],
      ),
      SizedBox(height: LacquerSpacing.large),
      LacquerSpeedLines(),
      SizedBox(height: LacquerSpacing.large),
      LacquerZigzagBand(),
      SizedBox(height: LacquerSpacing.large),
      LacquerEggshellBand(),
      SizedBox(height: LacquerSpacing.large),
      LacquerProgressBar(value: 0.62, semanticLabel: 'A strung channel'),
    ],
  );
}
