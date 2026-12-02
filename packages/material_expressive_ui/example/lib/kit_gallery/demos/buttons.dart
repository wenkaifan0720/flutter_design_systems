/// The buttons group's demo: the five common-button styles, the size
/// ladder (L and XL as the page's one hero moment), round and square, the
/// states, a screen's buttons by emphasis, toggle buttons, the standard
/// group's squish, the
/// segmented control (Material's connected group) and the link.
library;

import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../kit.dart';

/// The buttons group's demo, in [brightness].
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: const <Widget>[
    _Styles(),
    _Sizes(),
    _Hero(),
    _Shapes(),
    _States(),
    _Variants(),
    _Toggles(),
    _Transport(),
    _Groups(),
    _Segmented(),
    _ToggleGroups(),
    _Links(),
    _Busy(),
  ],
);

void _noop() {}

/// [children] in a row that wraps, 8dp apart.
Widget _wrap(List<Widget> children) => Wrap(
  spacing: kitGap,
  runSpacing: kitGap,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

/// A quiet caption line under a row.
class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Text(
      text,
      style: t.type.bodySmall.copyWith(color: t.colors.onSurfaceVariant),
    );
  }
}

class _Styles extends StatelessWidget {
  const _Styles();

  @override
  Widget build(BuildContext context) => kitSection(
    'Five styles, highest emphasis first',
    children: <Widget>[
      _wrap(const <Widget>[
        ExpressiveFilledButton(onPressed: _noop, child: Text('Book table')),
        ExpressiveFilledButton.tonal(
          onPressed: _noop,
          child: Text('Save for later'),
        ),
        ExpressiveElevatedButton(onPressed: _noop, child: Text('Add guest')),
        ExpressiveOutlinedButton(onPressed: _noop, child: Text('Share')),
        ExpressiveTextButton(onPressed: _noop, child: Text('Not now')),
      ]),
      _wrap(const <Widget>[
        ExpressiveFilledButton(
          icon: Icon(ExpressiveSymbols.login),
          onPressed: _noop,
          child: Text('Check in'),
        ),
        ExpressiveFilledButton.tonal(
          icon: Icon(ExpressiveSymbols.map),
          onPressed: _noop,
          child: Text('Directions'),
        ),
        ExpressiveOutlinedButton(
          trailingIcon: Icon(ExpressiveSymbols.arrowForward),
          onPressed: _noop,
          child: Text('Next stop'),
        ),
      ]),
      const _Caption('Press and hold: the corners tighten on a spring.'),
    ],
  );
}

class _Sizes extends StatelessWidget {
  const _Sizes();

  @override
  Widget build(BuildContext context) => kitSection(
    'Sizes · XS 32 · S 40 · M 56',
    children: <Widget>[
      _wrap(const <Widget>[
        ExpressiveFilledButton(
          size: ExpressiveButtonSize.extraSmall,
          icon: Icon(ExpressiveSymbols.reply),
          onPressed: _noop,
          child: Text('Reply'),
        ),
        ExpressiveFilledButton(
          icon: Icon(ExpressiveSymbols.reply),
          onPressed: _noop,
          child: Text('Reply'),
        ),
        ExpressiveFilledButton(
          size: ExpressiveButtonSize.medium,
          icon: Icon(ExpressiveSymbols.reply),
          onPressed: _noop,
          child: Text('Reply'),
        ),
      ]),
      _wrap(const <Widget>[
        ExpressiveFilledButton.tonal(
          size: ExpressiveButtonSize.extraSmall,
          onPressed: _noop,
          child: Text('Filters'),
        ),
        ExpressiveFilledButton.tonal(onPressed: _noop, child: Text('Filters')),
        ExpressiveFilledButton.tonal(
          size: ExpressiveButtonSize.medium,
          onPressed: _noop,
          child: Text('Filters'),
        ),
      ]),
    ],
  );
}

/// L and XL are hero sizes: the page spends its one hero moment on a single
/// primary action, and the segmented control picks which size it wears.
class _Hero extends StatefulWidget {
  const _Hero();

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  ExpressiveButtonSize _size = ExpressiveButtonSize.large;

  @override
  Widget build(BuildContext context) => kitSection(
    'Hero sizes · L 96 · XL 136',
    children: <Widget>[
      ExpressiveSegmentedButton<ExpressiveButtonSize>(
        segments: const <ExpressiveButtonSegment<ExpressiveButtonSize>>[
          ExpressiveButtonSegment(ExpressiveButtonSize.large, Text('Large')),
          ExpressiveButtonSegment(
            ExpressiveButtonSize.extraLarge,
            Text('Extra large'),
          ),
        ],
        value: _size,
        onChanged: (next) => setState(() => _size = next),
      ),
      ExpressiveHeroMoment(
        label: 'primary action',
        // On the column's edge, as every other example and its caption.
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ExpressiveFilledButton(
            size: _size,
            icon: Icon(ExpressiveSymbols.playArrow),
            onPressed: _noop,
            child: Text('Start'),
          ),
        ),
      ),
      const _Caption(
        'One per page, on the primary action only: it spends the '
        'expression budget.',
      ),
    ],
  );
}

class _Shapes extends StatelessWidget {
  const _Shapes();

  @override
  Widget build(BuildContext context) => kitSection(
    'Round and square',
    children: <Widget>[
      _wrap(const <Widget>[
        ExpressiveFilledButton(onPressed: _noop, child: Text('Round')),
        ExpressiveFilledButton(
          shape: ExpressiveButtonShape.square,
          onPressed: _noop,
          child: Text('Square'),
        ),
        ExpressiveFilledButton.tonal(
          size: ExpressiveButtonSize.medium,
          shape: ExpressiveButtonShape.square,
          onPressed: _noop,
          child: Text('Square'),
        ),
        ExpressiveOutlinedButton(
          size: ExpressiveButtonSize.extraSmall,
          shape: ExpressiveButtonShape.square,
          onPressed: _noop,
          child: Text('Square'),
        ),
      ]),
    ],
  );
}

class _States extends StatelessWidget {
  const _States();

  @override
  Widget build(BuildContext context) => kitSection(
    'Disabled',
    children: <Widget>[
      _wrap(const <Widget>[
        ExpressiveFilledButton(child: Text('Pay now')),
        ExpressiveFilledButton.tonal(child: Text('Pay now')),
        ExpressiveElevatedButton(child: Text('Pay now')),
        ExpressiveOutlinedButton(child: Text('Pay now')),
        ExpressiveTextButton(child: Text('Pay now')),
      ]),
    ],
  );
}

class _Variants extends StatelessWidget {
  const _Variants();

  @override
  Widget build(BuildContext context) => kitSection(
    'By emphasis · filled · tonal · text · in the error colour',
    children: <Widget>[
      _wrap(<Widget>[
        const ExpressiveFilledButton(onPressed: _noop, child: Text('Continue')),
        const ExpressiveFilledButton.tonal(
          onPressed: _noop,
          child: Text('Edit'),
        ),
        const ExpressiveTextButton(onPressed: _noop, child: Text('Skip')),
        ExpressiveFilledButton(
          style: ExpressiveFilledButton.styleFrom(
            backgroundColor: context.expressiveTheme.colors.error,
            foregroundColor: context.expressiveTheme.colors.onError,
          ),
          icon: Icon(ExpressiveSymbols.delete),
          onPressed: _noop,
          child: Text('Delete'),
        ),
      ]),
      // Expanded, a form's one act fills its column: here a form's 640.
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: const ExpressiveFilledButton(
            size: ExpressiveButtonSize.medium,
            expand: true,
            onPressed: _noop,
            child: Text('Confirm booking'),
          ),
        ),
      ),
    ],
  );
}

class _Toggles extends StatefulWidget {
  const _Toggles();

  @override
  State<_Toggles> createState() => _TogglesState();
}

class _TogglesState extends State<_Toggles> {
  final Set<int> _on = <int>{0, 3};

  static const List<(ExpressiveToggleButtonKind, String, IconData)> _items =
      <(ExpressiveToggleButtonKind, String, IconData)>[
        (
          ExpressiveToggleButtonKind.filled,
          'Favourite',
          ExpressiveSymbols.favorite,
        ),
        (ExpressiveToggleButtonKind.tonal, 'Saved', ExpressiveSymbols.bookmark),
        (
          ExpressiveToggleButtonKind.elevated,
          'Alerts',
          ExpressiveSymbols.notifications,
        ),
        (
          ExpressiveToggleButtonKind.outlined,
          'Pinned',
          ExpressiveSymbols.pushPin,
        ),
      ];

  void _set(int index, bool on) =>
      setState(() => on ? _on.add(index) : _on.remove(index));

  @override
  Widget build(BuildContext context) => kitSection(
    'Toggle buttons · round checks to square',
    children: <Widget>[
      _wrap(<Widget>[
        for (var i = 0; i < _items.length; i++)
          ExpressiveToggleButton(
            value: _on.contains(i),
            onChanged: (on) => _set(i, on),
            label: Text(_items[i].$2),
            icon: Icon(_items[i].$3),
            kind: _items[i].$1,
          ),
      ]),
      _wrap(<Widget>[
        ExpressiveToggleButton(
          value: _on.contains(4),
          onChanged: (on) => _set(4, on),
          label: Text('Mute'),
          icon: Icon(ExpressiveSymbols.volumeOff),
          shape: ExpressiveButtonShape.square,
          kind: ExpressiveToggleButtonKind.tonal,
        ),
        const ExpressiveToggleButton(
          value: true,
          onChanged: null,
          label: Text('Locked'),
          icon: Icon(ExpressiveSymbols.lock),
        ),
      ]),
    ],
  );
}

/// A media transport: a toggle button whose content is a solid glyph
/// ([ExpressiveToggleButton.content]) and whose colours stay filled in both
/// states ([ExpressiveToggleButtonColors]), between two tonal icon buttons
/// that join the group's squish.
class _Transport extends StatefulWidget {
  const _Transport();

  @override
  State<_Transport> createState() => _TransportState();
}

class _TransportState extends State<_Transport> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    final c = context.expressiveTheme.colors;
    return kitSection(
      'Transport · a glyph for content, filled checked or not',
      children: <Widget>[
        // Playback keeps time running left to right in either reading
        // direction (Material's bidirectionality: media controls are not
        // mirrored), at the reading direction's start like the rows around
        // it.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: IconTheme.merge(
              data: const IconThemeData(fill: ExpressiveSymbolsFont.filled),
              child: ExpressiveButtonGroup(
                size: ExpressiveButtonSize.medium,
                children: <Widget>[
                  ExpressiveIconButton.filledTonal(
                    Icon(ExpressiveSymbols.replay10),
                    size: ExpressiveIconButtonSize.medium,
                    width: ExpressiveIconButtonWidth.narrow,
                    semanticLabel: 'Back 10 seconds',
                    onPressed: _noop,
                  ),
                  ExpressiveToggleButton(
                    value: _playing,
                    onChanged: (on) => setState(() => _playing = on),
                    label: ExpressiveIcon(
                      _playing
                          ? ExpressiveSymbols.pause
                          : ExpressiveSymbols.playArrow,
                    ),
                    semanticLabel: _playing ? 'Pause' : 'Play',
                    size: ExpressiveButtonSize.medium,
                    colors: ExpressiveToggleButtonColors(
                      container: c.primary,
                      content: c.onPrimary,
                    ),
                  ),
                  ExpressiveIconButton.filledTonal(
                    Icon(ExpressiveSymbols.forward30),
                    size: ExpressiveIconButtonSize.medium,
                    width: ExpressiveIconButtonWidth.narrow,
                    semanticLabel: 'Forward 30 seconds',
                    onPressed: _noop,
                  ),
                ],
              ),
            ),
          ),
        ),
        const _Caption(
          'Press any control: it widens and its neighbours give way, icon '
          'buttons included. Play springs round to square as it checks, '
          'and keeps primary in both states.',
        ),
      ],
    );
  }
}

class _Groups extends StatelessWidget {
  const _Groups();

  @override
  Widget build(BuildContext context) => kitSection(
    'Button group · press one, its neighbours give way',
    children: const <Widget>[
      ExpressiveButtonGroup(
        expand: true,
        children: <Widget>[
          ExpressiveFilledButton.tonal(
            icon: Icon(ExpressiveSymbols.reply),
            onPressed: _noop,
            child: Text('Reply'),
          ),
          ExpressiveFilledButton.tonal(
            icon: Icon(ExpressiveSymbols.send),
            onPressed: _noop,
            child: Text('Forward'),
          ),
          ExpressiveFilledButton.tonal(
            icon: Icon(ExpressiveSymbols.archive),
            onPressed: _noop,
            child: Text('Archive'),
          ),
        ],
      ),
      ExpressiveButtonGroup(
        size: ExpressiveButtonSize.extraSmall,
        children: <Widget>[
          ExpressiveFilledButton(
            size: ExpressiveButtonSize.extraSmall,
            onPressed: _noop,
            child: Text('Play'),
          ),
          ExpressiveOutlinedButton(
            size: ExpressiveButtonSize.extraSmall,
            onPressed: _noop,
            child: Text('Queue'),
          ),
          ExpressiveTextButton(
            size: ExpressiveButtonSize.extraSmall,
            onPressed: _noop,
            child: Text('Lyrics'),
          ),
        ],
      ),
    ],
  );
}

class _Segmented extends StatefulWidget {
  const _Segmented();

  @override
  State<_Segmented> createState() => _SegmentedState();
}

class _SegmentedState extends State<_Segmented> {
  String _range = 'week';
  Set<String> _amenities = <String>{'wifi', 'breakfast'};
  int _party = 2;

  @override
  Widget build(BuildContext context) => kitSection(
    'Segmented control · the connected button group',
    children: <Widget>[
      ExpressiveSegmentedButton<String>(
        segments: const <ExpressiveButtonSegment<String>>[
          ExpressiveButtonSegment('day', Text('Day')),
          ExpressiveButtonSegment('week', Text('Week')),
          ExpressiveButtonSegment('month', Text('Month')),
        ],
        value: _range,
        onChanged: (next) => setState(() => _range = next),
      ),
      ExpressiveMultiChoiceSegmentedButton<String>(
        emptySelectionAllowed: true,
        kind: ExpressiveToggleButtonKind.tonal,
        segments: const <ExpressiveButtonSegment<String>>[
          ExpressiveButtonSegment(
            'wifi',
            Text('Wi-Fi'),
            icon: Icon(ExpressiveSymbols.wifi),
          ),
          ExpressiveButtonSegment(
            'pets',
            Text('Pets'),
            icon: Icon(ExpressiveSymbols.pets),
          ),
          ExpressiveButtonSegment(
            'breakfast',
            Text('Breakfast'),
            icon: Icon(ExpressiveSymbols.localCafe),
          ),
        ],
        value: _amenities,
        onChanged: (next) => setState(() => _amenities = next),
      ),
      const _Caption('Multi-select: each segment toggles on its own.'),
      ExpressiveSegmentedButton<int>(
        size: ExpressiveButtonSize.extraSmall,
        expand: false,
        segments: const <ExpressiveButtonSegment<int>>[
          ExpressiveButtonSegment(1, Text('1')),
          ExpressiveButtonSegment(2, Text('2')),
          ExpressiveButtonSegment(3, Text('3')),
          ExpressiveButtonSegment(4, Text('4+')),
        ],
        value: _party,
        onChanged: (next) => setState(() => _party = next),
      ),
      const ExpressiveSegmentedButton<String>(
        size: ExpressiveButtonSize.medium,
        segments: <ExpressiveButtonSegment<String>>[
          ExpressiveButtonSegment('list', Text('List')),
          ExpressiveButtonSegment('map', Text('Map')),
        ],
        value: 'list',
        onChanged: null,
      ),
      const _Caption('Medium, disabled.'),
    ],
  );
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return kitSection(
      'Link',
      children: <Widget>[
        Text.rich(
          TextSpan(
            style: t.type.bodyMedium.copyWith(color: t.colors.onSurface),
            children: <InlineSpan>[
              const TextSpan(text: 'Free cancellation until Friday. Read the '),
              ExpressiveLink.span('house rules', onPressed: _noop),
              const TextSpan(text: ' or '),
              ExpressiveLink.span('contact your host', onPressed: _noop),
              const TextSpan(text: '.'),
            ],
          ),
        ),
      ],
    );
  }
}

// Each example uses the same configuration across themes.

/// The primary button with its glyph.
Widget kitSpecimenButtonPrimary() => const Center(
  child: ExpressiveFilledButton(
    icon: Icon(ExpressiveSymbols.login),
    onPressed: _noop,
    child: Text('Check in'),
  ),
);

/// A destructive act's button: Material has no destructive button, so an
/// app colours a filled one `error` on `onError` through `style:`.
Widget kitSpecimenButtonDanger() => Center(
  child: Builder(
    builder: (context) {
      final c = context.expressiveTheme.colors;
      return ExpressiveFilledButton(
        style: ExpressiveFilledButton.styleFrom(
          backgroundColor: c.error,
          foregroundColor: c.onError,
        ),
        icon: Icon(ExpressiveSymbols.delete),
        onPressed: _noop,
        child: Text('Delete trip'),
      );
    },
  ),
);

/// A tonal toggle, on: its corners squared.
Widget kitSpecimenToggleButtonOn() => Center(
  child: ExpressiveToggleButton(
    value: true,
    onChanged: (_) {},
    label: Text('Mute'),
    icon: Icon(ExpressiveSymbols.volumeOff),
    kind: ExpressiveToggleButtonKind.tonal,
  ),
);

/// Three tonal buttons sharing the width; [icons] false leaves their
/// words alone, for a narrow tile.
Widget kitSpecimenButtonGroupReply({bool icons = true}) =>
    ExpressiveButtonGroup(
      expand: true,
      children: <Widget>[
        ExpressiveFilledButton.tonal(
          icon: icons ? Icon(ExpressiveSymbols.reply) : null,
          onPressed: _noop,
          child: Text('Reply'),
        ),
        ExpressiveFilledButton.tonal(
          icon: icons ? Icon(ExpressiveSymbols.send) : null,
          onPressed: _noop,
          child: Text('Forward'),
        ),
        ExpressiveFilledButton.tonal(
          icon: icons ? Icon(ExpressiveSymbols.archive) : null,
          onPressed: _noop,
          child: Text('Archive'),
        ),
      ],
    );

/// Day, week or month: the connected group, week chosen.
Widget kitSpecimenSegmentedRange() => ExpressiveSegmentedButton<String>(
  segments: const <ExpressiveButtonSegment<String>>[
    ExpressiveButtonSegment('day', Text('Day')),
    ExpressiveButtonSegment('week', Text('Week')),
    ExpressiveButtonSegment('month', Text('Month')),
  ],
  value: 'week',
  onChanged: (_) {},
);

/// Wi-Fi, pets or breakfast: the connected group choosing several, Wi-Fi
/// and breakfast chosen.
Widget kitSpecimenSegmentedAmenities() =>
    ExpressiveMultiChoiceSegmentedButton<String>(
      emptySelectionAllowed: true,
      kind: ExpressiveToggleButtonKind.tonal,
      segments: const <ExpressiveButtonSegment<String>>[
        ExpressiveButtonSegment(
          'wifi',
          Text('Wi-Fi'),
          icon: Icon(ExpressiveSymbols.wifi),
        ),
        ExpressiveButtonSegment(
          'pets',
          Text('Pets'),
          icon: Icon(ExpressiveSymbols.pets),
        ),
        ExpressiveButtonSegment(
          'breakfast',
          Text('Breakfast'),
          icon: Icon(ExpressiveSymbols.localCafe),
        ),
      ],
      value: const <String>{'wifi', 'breakfast'},
      onChanged: (_) {},
    );

/// A link on its own line.
Widget kitSpecimenLinkRules() =>
    const ExpressiveLink(Text('Read the house rules'), onPressed: _noop);

class _Busy extends StatelessWidget {
  const _Busy();

  @override
  Widget build(BuildContext context) =>
      kitSection('Busy', children: <Widget>[kitSpecimenButtonBusy()]);
}

/// A filled and a tonal button waiting on their own action, beside one at
/// rest: the same size and colours, a loading indicator for the label.
Widget kitSpecimenButtonBusy() => Wrap(
  spacing: kitGap,
  runSpacing: kitGap,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: <Widget>[
    ExpressiveFilledButton(onPressed: () {}, busy: true, child: Text('Pay')),
    ExpressiveFilledButton.tonal(
      onPressed: () {},
      busy: true,
      child: Text('Sync'),
    ),
    ExpressiveFilledButton(child: Text('Pay'), onPressed: () {}),
  ],
);

class _ToggleGroups extends StatefulWidget {
  const _ToggleGroups();

  @override
  State<_ToggleGroups> createState() => _ToggleGroupsState();
}

class _ToggleGroupsState extends State<_ToggleGroups> {
  String _align = 'start';
  Set<String> _marks = <String>{'bold'};

  @override
  Widget build(BuildContext context) => kitSection(
    'Toggle group · one, or several, on',
    children: <Widget>[
      ExpressiveToggleGroup<String>(
        label: 'Alignment',
        value: _align,
        onChanged: (v) => setState(() => _align = v),
        segments: const <ExpressiveButtonSegment<String>>[
          ExpressiveButtonSegment('start', Text('Start')),
          ExpressiveButtonSegment('center', Text('Centre')),
          ExpressiveButtonSegment('end', Text('End')),
        ],
      ),
      const SizedBox(height: ExpressiveSpacing.s16),
      ExpressiveToggleGroup<String>.multiple(
        label: 'Text style',
        kind: ExpressiveToggleButtonKind.tonal,
        values: _marks,
        onChanged: (v) => setState(() => _marks = v),
        segments: const <ExpressiveButtonSegment<String>>[
          ExpressiveButtonSegment('bold', Text('Bold')),
          ExpressiveButtonSegment('italic', Text('Italic')),
          ExpressiveButtonSegment('underline', Text('Underline')),
        ],
      ),
    ],
  );
}

/// Three selectable alignments, with Centre selected initially.
Widget kitSpecimenToggleGroupAlign() => const _AlignmentSample();

class _AlignmentSample extends StatefulWidget {
  const _AlignmentSample();

  @override
  State<_AlignmentSample> createState() => _AlignmentSampleState();
}

class _AlignmentSampleState extends State<_AlignmentSample> {
  String _value = 'center';

  @override
  Widget build(BuildContext context) => ExpressiveToggleGroup<String>(
    label: 'Alignment',
    value: _value,
    onChanged: (value) => setState(() => _value = value),
    segments: const [
      ExpressiveButtonSegment('start', Text('Start')),
      ExpressiveButtonSegment('center', Text('Centre')),
      ExpressiveButtonSegment('end', Text('End')),
    ],
  );
}

/// A style's corners, each a step of the theme's scale: the button's top
/// corners the large step and its bottom ones square, as a tab's are; the
/// card's top corners extra large and its bottom ones small. One step along
/// the top, another along the bottom, never a diagonal. [act] is the
/// button's word.
Widget kitSpecimenOwnCorners(String act) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: ExpressiveSpacing.s16,
  children: [
    ExpressiveFilledButton(
      size: ExpressiveButtonSize.medium,
      style: const ExpressiveComponentThemeData(
        corners: WidgetStatePropertyAll(
          RawCorners(
            topStart: RawCorner.large,
            topEnd: RawCorner.large,
            bottomStart: RawCorner.none,
            bottomEnd: RawCorner.none,
          ),
        ),
      ),
      onPressed: () {},
      child: Text(act),
    ),
    const SizedBox.square(
      dimension: 72,
      child: ExpressiveCard.outlined(
        style: ExpressiveComponentThemeData(
          corners: WidgetStatePropertyAll(
            RawCorners(
              topStart: RawCorner.extraLarge,
              topEnd: RawCorner.extraLarge,
              bottomStart: RawCorner.small,
              bottomEnd: RawCorner.small,
            ),
          ),
        ),
        child: Center(child: ExpressiveIcon(ExpressiveSymbols.hiking)),
      ),
    ),
  ],
);
