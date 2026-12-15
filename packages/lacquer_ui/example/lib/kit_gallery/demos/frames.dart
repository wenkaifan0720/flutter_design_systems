/// Lacquer's frames: the inlay bands, the corner mounts and the split rail,
/// composed on the parts that wear a frame, then each on its own.
library;

import 'package:lacquer_ui/lacquer_ui.dart';

import '../kit.dart';

/// The frames page.
Widget kitFramesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Frames',
  sections: const [
    KitSection(
      title: 'Compose a frame',
      note:
          'The band, the corner mount and the structure combine freely, on '
          'the app bar’s band, a card, cards in a list, a dialog and a sheet. '
          'Reset returns to the frame as drawn.',
      children: [_Composer()],
    ),
    KitSection(
      title: 'Each on its own',
      note:
          'Each card picks its own frame on its style; the theme’s frame '
          'stays as it is.',
      children: [_Options()],
    ),
  ],
);

class _Composer extends StatefulWidget {
  const _Composer();

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  LacquerFrame _band = LacquerFrame.ribbed;
  LacquerPitch _pitch = LacquerPitch.open;
  LacquerMount _mount = LacquerMount.none;
  LacquerStructure _structure = LacquerStructure.standard;
  bool _seeded = false;

  // It starts from the app's own frame, where the composer offers its band.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final o = LacquerTheme.of(context).ornament;
    if (o.frame == LacquerFrame.diamondChain ||
        o.frame == LacquerFrame.cloudScroll) {
      _band = o.frame;
    }
    _pitch = o.pitch;
    _mount = o.mount;
    _structure = o.structure;
  }

  bool get _pitched =>
      _band == LacquerFrame.diamondChain || _band == LacquerFrame.cloudScroll;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final t = theme.textTheme;
    final ornament = theme.ornament.copyWith(
      frame: _band,
      pitch: _pitch,
      mount: _mount,
      structure: _structure,
    );
    Widget choice<T>(
      String label,
      T value,
      List<(T, String)> options,
      ValueChanged<T> set,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: t.label.copyWith(color: theme.colors.textMuted)),
        const SizedBox(height: LacquerSpacing.tight),
        LacquerSegmentedButton<T>(
          semanticLabel: label,
          segments: [
            for (final (v, name) in options)
              LacquerSegment(value: v, label: Text(name)),
          ],
          value: value,
          onChanged: set,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: LacquerSpacing.large,
          runSpacing: LacquerSpacing.medium,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            choice('Band', _band, const [
              (LacquerFrame.ribbed, 'Ribbed'),
              (LacquerFrame.diamondChain, 'Diamond chain'),
              (LacquerFrame.cloudScroll, 'Cloud scroll'),
            ], (v) => setState(() => _band = v)),
            if (_pitched)
              choice('Pitch', _pitch, const [
                (LacquerPitch.open, 'Open'),
                (LacquerPitch.dense, 'Dense'),
              ], (v) => setState(() => _pitch = v)),
            choice('Corner mount', _mount, const [
              (LacquerMount.none, 'None'),
              (LacquerMount.palmette, 'Palmette'),
              (LacquerMount.mitredCap, 'Mitred cap'),
            ], (v) => setState(() => _mount = v)),
            choice('Structure', _structure, const [
              (LacquerStructure.standard, 'Unbroken'),
              (LacquerStructure.splitRail, 'Split rail'),
            ], (v) => setState(() => _structure = v)),
            LacquerButton.text(
              onPressed: () => setState(() {
                _band = LacquerFrame.ribbed;
                _pitch = LacquerPitch.open;
                _mount = LacquerMount.none;
                _structure = LacquerStructure.standard;
              }),
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: LacquerSpacing.large),
        LacquerTheme(
          data: theme.copyWith(ornament: ornament),
          child: const _TryOn(),
        ),
      ],
    );
  }
}

// The parts that wear a frame, in the composed one.
class _TryOn extends StatelessWidget {
  const _TryOn();

  @override
  Widget build(BuildContext context) {
    final t = LacquerTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LacquerFrameBand(),
        const SizedBox(height: LacquerSpacing.large),
        LacquerCard(
          hero: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('The Great Gatsby', style: t.display),
              const SizedBox(height: LacquerSpacing.small),
              Text('Page 188 of 304', style: t.secondary),
              const SizedBox(height: LacquerSpacing.regular),
              const LacquerProgressBar(value: 0.62),
            ],
          ),
        ),
        const SizedBox(height: LacquerSpacing.regular),
        for (final (title, author) in const [
          ('Mrs Dalloway', 'Virginia Woolf'),
          ('Orlando', 'Virginia Woolf'),
        ]) ...[
          LacquerCard(
            ornament: LacquerCardOrnament.quiet,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.heading),
                const SizedBox(height: LacquerSpacing.tight),
                Text(author, style: t.secondary),
              ],
            ),
          ),
          const SizedBox(height: LacquerSpacing.small),
        ],
        const SizedBox(height: LacquerSpacing.large),
        Center(
          child: LacquerDialog(
            title: const Text('Remove “Orlando”?'),
            content: const Text(
              'Its progress and its notes leave the library with it.',
            ),
            actions: [
              LacquerButton(onPressed: () {}, child: const Text('Keep')),
              LacquerButton.primary(
                isDestructiveAction: true,
                onPressed: () {},
                child: const Text('Remove'),
              ),
            ],
          ),
        ),
        const SizedBox(height: LacquerSpacing.large),
        // A sheet's top, as it rises from the screen's foot.
        LacquerPanel(
          foot: false,
          style: const LacquerStyle(
            shadows: WidgetStatePropertyAll<List<BoxShadow>>([]),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(48, 28, 48, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reading goal', style: t.heading),
                const SizedBox(height: LacquerSpacing.tight),
                Text('17 of 24 books this year', style: t.secondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Each option on a card of its own, picked on the card's style.
class _Options extends StatelessWidget {
  const _Options();

  static const List<
    (String, LacquerFrame, LacquerPitch, LacquerMount, LacquerStructure)
  >
  _options = [
    (
      'Diamond chain, open',
      LacquerFrame.diamondChain,
      LacquerPitch.open,
      LacquerMount.none,
      LacquerStructure.standard,
    ),
    (
      'Diamond chain, dense',
      LacquerFrame.diamondChain,
      LacquerPitch.dense,
      LacquerMount.none,
      LacquerStructure.standard,
    ),
    (
      'Cloud scroll, open',
      LacquerFrame.cloudScroll,
      LacquerPitch.open,
      LacquerMount.none,
      LacquerStructure.standard,
    ),
    (
      'Cloud scroll, dense',
      LacquerFrame.cloudScroll,
      LacquerPitch.dense,
      LacquerMount.none,
      LacquerStructure.standard,
    ),
    (
      'Palmette',
      LacquerFrame.ribbed,
      LacquerPitch.open,
      LacquerMount.palmette,
      LacquerStructure.standard,
    ),
    (
      'Mitred cap',
      LacquerFrame.ribbed,
      LacquerPitch.open,
      LacquerMount.mitredCap,
      LacquerStructure.standard,
    ),
    (
      'Split rail',
      LacquerFrame.ribbed,
      LacquerPitch.open,
      LacquerMount.none,
      LacquerStructure.splitRail,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = LacquerTheme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final two = box.maxWidth >= 560;
        final width = two
            ? (box.maxWidth - LacquerSpacing.regular) / 2
            : box.maxWidth;
        return Wrap(
          spacing: LacquerSpacing.regular,
          runSpacing: LacquerSpacing.regular,
          children: [
            for (final (name, frame, pitch, mount, structure) in _options)
              SizedBox(
                width: width,
                child: LacquerCard(
                  style: LacquerStyle(
                    slots: {
                      LacquerFrameSlots.frame:
                          WidgetStatePropertyAll<LacquerFrame>(frame),
                      LacquerFrameSlots.pitch:
                          WidgetStatePropertyAll<LacquerPitch>(pitch),
                      LacquerFrameSlots.mount:
                          WidgetStatePropertyAll<LacquerMount>(mount),
                      LacquerFrameSlots.structure:
                          WidgetStatePropertyAll<LacquerStructure>(structure),
                    },
                  ),
                  child: SizedBox(
                    height: structure == LacquerStructure.splitRail ? 120 : 64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(name, style: t.heading),
                        const SizedBox(height: LacquerSpacing.tight),
                        Text(
                          _code(frame, pitch, mount, structure),
                          style: t.secondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  static String _code(
    LacquerFrame frame,
    LacquerPitch pitch,
    LacquerMount mount,
    LacquerStructure structure,
  ) => [
    if (frame != LacquerFrame.ribbed) 'LacquerFrame.${frame.name}',
    if (frame != LacquerFrame.ribbed) 'LacquerPitch.${pitch.name}',
    if (mount != LacquerMount.none) mount.toString(),
    if (structure != LacquerStructure.standard) structure.toString(),
  ].join(' · ');
}
