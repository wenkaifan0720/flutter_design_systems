/// Minimal's controls that act: the button in four variants and three
/// sizes, with a glyph, disabled and expanded; the square icon button in
/// its four registers; and the press feedback a composed surface borrows.
library;

import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitButtonDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Button',
  sections: [
    for (final size in MinimalButtonSize.values)
      kitSection(
        'Variants · ${size.name}',
        children: [
          kitRow([
            for (final variant in MinimalButtonVariant.values)
              MinimalButton(
                variant: variant,
                size: size,
                onPressed: () {},
                child: Text(_label(variant)),
              ),
          ]),
        ],
      ),
    kitSection(
      'With a glyph',
      children: [
        kitRow([
          MinimalButton(
            icon: Icon(LucideIcons.plus),
            onPressed: () {},
            child: Text('New habit'),
          ),
          MinimalButton(
            icon: Icon(LucideIcons.listFilter),
            variant: MinimalButtonVariant.secondary,
            onPressed: () {},
            child: Text('Filter'),
          ),
          MinimalButton(
            icon: Icon(LucideIcons.download),
            variant: MinimalButtonVariant.ghost,
            onPressed: () {},
            child: Text('Export'),
          ),
        ]),
      ],
    ),
    kitSection(
      'Disabled',
      children: [
        kitRow([
          for (final variant in MinimalButtonVariant.values)
            MinimalButton(variant: variant, child: Text(_label(variant))),
        ]),
      ],
    ),
    kitSection(
      'Expanded',
      children: [
        MinimalButton(
          expand: true,
          onPressed: () {},
          child: Text('Create habit'),
        ),
        kitNote(
          'It spans a phone\'s column; from a tablet up it stops at '
          '320 px, on its start.',
        ),
      ],
    ),
    // The icon buttons as the buttons above: one row a size, the four
    // registers in the same order and with the same glyphs in each.
    for (final size in MinimalButtonSize.values)
      kitSection(
        'Icon buttons · ${size.name}',
        children: [
          _iconButtons(size: size),
          if (size == MinimalButtonSize.large)
            kitNote(
              'Outline is the top bar\'s square; solid is the one primary '
              'act. Every control pads its hit area to 44.',
            ),
        ],
      ),
    kitSection(
      'Icon buttons · disabled',
      children: [_iconButtons(enabled: false)],
    ),
    kitSection(
      'Icon buttons · on and off',
      children: [
        const _Favourite(),
        kitNote(
          'Each register on, then off. On, the glyph and a square\'s '
          'hairline turn to the full ink; off, the glyph is muted.',
        ),
      ],
    ),
    kitSection('Pressable', children: const [_PressableTile()]),
    kitSection('Toolbar', children: const [_FormatBar()]),
  ],
);

/// The four icon button registers at [size], in their order: the search
/// square in the three quiet ones, the plus on the primary; disabled
/// unless [enabled].
Widget _iconButtons({
  MinimalButtonSize size = MinimalButtonSize.medium,
  bool enabled = true,
}) => kitRow([
  for (final variant in MinimalIconButtonVariant.values)
    MinimalIconButton(
      Icon(
        variant == MinimalIconButtonVariant.primary
            ? LucideIcons.plus
            : LucideIcons.search,
      ),
      semanticLabel: variant == MinimalIconButtonVariant.primary
          ? 'New habit'
          : 'Search',
      variant: variant,
      size: size,
      onPressed: enabled ? () {} : null,
    ),
]);

String _label(MinimalButtonVariant variant) => switch (variant) {
  MinimalButtonVariant.primary => 'Create',
  MinimalButtonVariant.secondary => 'Cancel',
  MinimalButtonVariant.ghost => 'Skip',
  MinimalButtonVariant.destructive => 'Delete',
};

/// A composed surface that borrows the system's press feedback: the wash
/// while pressed, the focus ring under the keyboard, Enter to activate.
class _PressableTile extends StatefulWidget {
  const _PressableTile();

  @override
  State<_PressableTile> createState() => _PressableTileState();
}

class _PressableTileState extends State<_PressableTile> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return MinimalPressable(
      radius: t.cardRadius,
      checked: _done,
      semanticLabel: 'Morning run',
      onPressed: () => setState(() => _done = !_done),
      child: Container(
        padding: const EdgeInsets.all(MinimalSpacing.s12),
        decoration: ShapeDecoration(
          shape: t.shapes.medium.copyWith(
            side: BorderSide(color: t.border, width: t.hairline),
          ),
        ),
        child: Row(
          children: [
            MinimalStatusIcon(
              _done ? MinimalTaskStatus.done : MinimalTaskStatus.todo,
            ),
            const SizedBox.square(dimension: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Morning run', style: t.body.medium),
                  Text(
                    _done ? 'Kept today' : 'Tap to mark it kept',
                    style: t.caption,
                  ),
                ],
              ),
            ),
            // The streak grows the moment the day is kept.
            Text(_done ? '13d' : '12d', style: t.mono.c(t.mutedForeground)),
          ],
        ),
      ),
    );
  }
}

/// An on/off icon button: the favourite star, in the full ink while on.
class _Favourite extends StatefulWidget {
  const _Favourite();

  @override
  State<_Favourite> createState() => _FavouriteState();
}

class _FavouriteState extends State<_Favourite> {
  /// Each register twice, on then off; each star toggles alone.
  final _on = [true, false, true, false, true, false];

  static const _variants = [
    MinimalIconButtonVariant.outline,
    MinimalIconButtonVariant.ghost,
    MinimalIconButtonVariant.secondary,
  ];

  Widget _star(int i) => MinimalIconButton(
    Icon(LucideIcons.star),
    semanticLabel: 'Favourite',
    variant: _variants[i ~/ 2],
    selected: _on[i],
    onPressed: () => setState(() => _on[i] = !_on[i]),
  );

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: MinimalSpacing.s24,
    runSpacing: MinimalSpacing.s8,
    children: [
      for (var pair = 0; pair < _variants.length; pair++)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _star(pair * 2),
            const SizedBox(width: MinimalSpacing.s8),
            _star(pair * 2 + 1),
          ],
        ),
    ],
  );
}

// --- specimens ---------------------------------------------------------------
//
// One configuration each. The stage (kitSpecimenStage) styles and places them;
// a builder never names a style.

/// The one thing to act on, full width at the large size.
Widget kitSpecimenButtonPrimaryLarge() => MinimalButton(
  size: MinimalButtonSize.large,
  expand: true,
  onPressed: () {},
  child: Text('Create habit'),
);

/// The bordered neutral beside it, with a leading glyph.
Widget kitSpecimenButtonSecondary() => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    MinimalButton(
      icon: Icon(LucideIcons.listFilter),
      variant: MinimalButtonVariant.secondary,
      onPressed: () {},
      child: Text('Filter'),
    ),
  ],
);

/// The quiet action, bare ink at the small size.
Widget kitSpecimenButtonGhostSmall() => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    MinimalButton(
      variant: MinimalButtonVariant.ghost,
      size: MinimalButtonSize.small,
      onPressed: () {},
      child: Text('Skip today'),
    ),
  ],
);

/// The destructive act in the danger fill.
Widget kitSpecimenButtonDanger() => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    MinimalButton(
      icon: Icon(LucideIcons.trash2),
      variant: MinimalButtonVariant.destructive,
      onPressed: () {},
      child: Text('Delete habit'),
    ),
  ],
);

/// The top bar's bordered squares.
Widget kitSpecimenIconButtonOutline() => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    MinimalIconButton(
      Icon(LucideIcons.search),
      semanticLabel: 'Search',
      variant: MinimalIconButtonVariant.outline,
      onPressed: () {},
    ),
    const SizedBox.square(dimension: MinimalSpacing.s8),
    MinimalIconButton(
      Icon(LucideIcons.slidersHorizontal),
      semanticLabel: 'Filters',
      variant: MinimalIconButtonVariant.outline,
      onPressed: () {},
    ),
  ],
);

/// The ink square the one primary act wears.
Widget kitSpecimenIconButtonSolid() => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    MinimalIconButton(
      Icon(LucideIcons.plus),
      semanticLabel: 'New habit',
      variant: MinimalIconButtonVariant.primary,
      onPressed: () {},
    ),
  ],
);

/// The bare glyph a row or a sheet header carries, one of them toggled on.
Widget kitSpecimenIconButtonGhost() => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    MinimalIconButton(
      Icon(LucideIcons.star),
      semanticLabel: 'Favourite',
      variant: MinimalIconButtonVariant.ghost,
      selected: true,
      onPressed: () {},
    ),
    const SizedBox.square(dimension: MinimalSpacing.s8),
    MinimalIconButton(
      Icon(LucideIcons.ellipsis),
      semanticLabel: 'More',
      variant: MinimalIconButtonVariant.ghost,
      onPressed: () {},
    ),
  ],
);

/// A note's formatting: one Tab stop, arrows between the controls, the ones
/// that do not fit folded into More.
class _FormatBar extends StatefulWidget {
  const _FormatBar();

  @override
  State<_FormatBar> createState() => _FormatBarState();
}

class _FormatBarState extends State<_FormatBar> {
  final Set<String> _on = {'Bold'};

  @override
  Widget build(BuildContext context) => MinimalToolbar(
    semanticLabel: 'Text formatting',
    children: [
      for (final (style, glyph) in const [
        ('Bold', LucideIcons.bold),
        ('Italic', LucideIcons.italic),
        ('Underline', LucideIcons.underline),
      ])
        MinimalIconButton(
          Icon(glyph),
          semanticLabel: style,
          selected: _on.contains(style),
          variant: MinimalIconButtonVariant.ghost,
          onPressed: () => setState(
            () => _on.contains(style) ? _on.remove(style) : _on.add(style),
          ),
        ),
      MinimalButton(
        variant: MinimalButtonVariant.ghost,
        size: MinimalButtonSize.small,
        onPressed: () => setState(_on.clear),
        child: const Text('Clear formatting'),
      ),
    ],
  );
}
