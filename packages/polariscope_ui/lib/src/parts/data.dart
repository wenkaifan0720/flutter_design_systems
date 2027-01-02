import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'charts.dart';
import 'common.dart';
import 'groups.dart';
import 'kit.dart';
import 'lists.dart';

/// A heading above a list or a section, shown in capitals.
///
/// ```dart
/// PolariscopeSectionHeader('This week')
/// ```
///
/// {@category Containers}
class PolariscopeSectionHeader extends StatelessWidget {
  /// A heading with [text].
  const PolariscopeSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.style,
  });

  /// The text. A screen reader reads it as you write it.
  final String text;

  /// Something at the end, such as a link.
  final Widget? trailing;

  /// Its style, over [PolariscopeThemeData.sectionHeaderStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).sectionHeaderStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final end = trailing;
    return RawContentsHeading(
      label: text,
      includeSemantics: false,
      child: Padding(
        // On the plate's own edges, as the rows' plate under it.
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: ReliefText(
                  upperCaseFor(text, Localizations.maybeLocaleOf(context)),
                  semanticsLabel: text,
                  style: theme.textTheme.caption.copyWith(
                    color: c.inkSoft,
                    letterSpacing: 1.2,
                    fontVariations: const [FontVariation.weight(600)],
                  ),
                ),
              ),
            ),
            if (end != null) ...[const Gap(12), AppContent.orWords(end)],
          ],
        ),
      ),
    );
  }
}

/// Rows on one card with lines between them, and an optional title above and
/// text below.
///
/// ```dart
/// PolariscopeListGroup(
///   header: 'Account',
///   children: [
///     PolariscopeListTile(title: Text('Name'), trailing: Text('Ada')),
///     PolariscopeListTile(title: Text('Plan'), trailing: Text('Studio')),
///   ],
/// )
/// ```
///
/// {@category Containers}
class PolariscopeListGroup extends StatelessWidget {
  /// A group of [children].
  const PolariscopeListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent = 16,
    this.style,
  });

  /// The rows, usually each a [PolariscopeListTile].
  final List<Widget> children;

  /// The title above the rows.
  final String? header;

  /// A small text below the rows.
  final String? footer;

  /// The space before and after the lines between the rows.
  final double dividerIndent;

  /// Its style, over [PolariscopeThemeData.listGroupStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).listGroupStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null) PolariscopeSectionHeader(head),
        Moulding(
          kind: PolariscopeListGroup,
          mould: Mould(
            ground: c.plate,
            radius: theme.shapes.plate,
            plate: true,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in children.indexed) ...[
                  if (i > 0)
                    PolariscopeDivider(
                      indent: dividerIndent,
                      endIndent: dividerIndent,
                    ),
                  row,
                ],
              ],
            ),
          ),
        ),
        if (foot != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 0),
            child: Text(
              foot,
              style: theme.textTheme.small.copyWith(color: c.inkSoft),
            ),
          ),
      ],
    );
  }
}

/// Tells the disclosures of an accordion that they are in one, and which row
/// has the keyboard's focus.
class _AccordionScope extends InheritedWidget {
  const _AccordionScope({required this.onFocusRect, required super.child});

  final ValueChanged<Rect?> onFocusRect;

  static _AccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AccordionScope>();

  @override
  bool updateShouldNotify(_AccordionScope old) =>
      onFocusRect != old.onFocusRect;
}

/// A title that shows or hides what is below it.
///
/// Inside a [PolariscopeAccordion] it is one of the rows.
///
/// ```dart
/// PolariscopeDisclosure(
///   title: const Text('Billing'),
///   child: const Text('Invoices go out on the first of the month.'),
/// )
/// ```
///
/// {@category Containers}
class PolariscopeDisclosure extends StatelessWidget {
  /// A row titled [title] that opens to show [child].
  const PolariscopeDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
    this.value,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.maintainState = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// What it shows when it is open.
  final Widget child;

  /// What is before the title, such as an icon.
  final Widget? leading;

  /// Something at the end of the title, such as a count or a status.
  final Widget? trailing;

  /// Its value in a [PolariscopeAccordion], different for each row.
  final Object? value;

  /// Whether it is open; when null, it keeps this itself.
  final bool? expanded;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be opened and closed.
  final bool enabled;

  /// Whether [child] keeps its state while it is hidden.
  final bool maintainState;

  /// Its style, over [PolariscopeThemeData.disclosureStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius`,
  /// `padding` and `minimumSize`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  ///
  /// `padding` and `minimumSize` are those of the title.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).disclosureStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final scope = _AccordionScope.maybeOf(context);
    if (scope != null) {
      return _DisclosureBody(disclosure: this, onFocusRect: scope.onFocusRect);
    }
    return _DisclosurePlate(disclosure: this);
  }
}

class _DisclosurePlate extends StatefulWidget {
  const _DisclosurePlate({required this.disclosure});

  final PolariscopeDisclosure disclosure;

  @override
  State<_DisclosurePlate> createState() => _DisclosurePlateState();
}

class _DisclosurePlateState extends State<_DisclosurePlate> {
  Rect? _focus;

  void _onFocus(Rect? r) {
    if (r != _focus) setState(() => _focus = r);
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return Moulding(
      kind: PolariscopeDisclosure,
      mould: Mould(ground: c.plate, radius: theme.shapes.plate, plate: true),
      focused: _focus != null,
      focusBox: _focus,
      child: _DisclosureBody(
        disclosure: widget.disclosure,
        onFocusRect: _onFocus,
      ),
    );
  }
}

// The room at the sides of a disclosure in every density: its heading, what it
// shows and the lines between several stand on one edge.
double _disclosureSide(PolariscopeThemeData theme) =>
    theme.density.padding(const EdgeInsets.symmetric(horizontal: 16)).left;

class _DisclosureBody extends StatelessWidget {
  const _DisclosureBody({required this.disclosure, required this.onFocusRect});

  final PolariscopeDisclosure disclosure;
  final ValueChanged<Rect?> onFocusRect;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final d = disclosure;
    final look = RawStyleOf([d.style, theme.disclosureStyle], const {});
    final reduce = rawReduceMotionOf(context);
    final side = _disclosureSide(theme);
    return RawDisclosure(
      value: d.value,
      expanded: d.expanded,
      initiallyExpanded: d.initiallyExpanded,
      onExpansionChanged: d.onExpansionChanged,
      enabled: d.enabled,
      heading: true,
      maintainState: d.maintainState,
      motion: reduce
          ? RawMotion.none
          : const RawMotion.timed(
              duration: Duration(milliseconds: 220),
              curve: Cubic(0.2, 0.7, 0.25, 1),
            ),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        builder: (context, states, _) {
          final off = disabledIn(states);
          final ink = off ? c.inkFaint : c.ink;
          final lead = d.leading;
          final trail = d.trailing;
          return SurfaceRect(
            active: focusedIn(states),
            onRect: onFocusRect,
            child: focusedItemFace(
              context,
              focusedIn(states),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: heightOf(context, look, 52),
                ),
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      theme.density.padding(
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: off ? c.inkFaint : c.inkSoft,
                      size: 20,
                    ),
                    child: Row(
                      children: [
                        if (lead != null) ...[
                          AppContent.orWords(lead),
                          const Gap(12),
                        ],
                        Expanded(
                          // Too long to stand beside the title, it goes under
                          // it.
                          child: RawBesideOrUnder(
                            spacing: 12,
                            underSpacing: 4,
                            end: trail == null
                                ? null
                                : relieved(
                                    AppContent.orWords(trail),
                                    theme.textTheme.small.copyWith(
                                      color: c.inkSoft,
                                    ),
                                    maxLines: 2,
                                  ),
                            child: relieved(
                              d.title,
                              theme.textTheme.label.copyWith(
                                color: ink,
                                fontVariations: const [
                                  FontVariation.weight(560),
                                ],
                              ),
                              maxLines: 2,
                            ),
                          ),
                        ),
                        const Gap(8),
                        AnimatedBuilder(
                          animation: details.animation,
                          builder: (context, glyph) => Transform.rotate(
                            angle: math.pi * details.animation.value,
                            child: glyph,
                          ),
                          child: theme.glyphs.build(context, RawGlyph.expand),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        // A hard-edged clip round the opening body (a scissor, no program
        // of its own); the plate grows with it.
        builder: (context, body) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: body,
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            d.leading == null ? side : side + 32,
            0,
            side,
            14,
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.inkSoft),
            child: AppContent(child: d.child),
          ),
        ),
      ),
    );
  }
}

/// A group of disclosures, of which one can be open at a time, or any number
/// with [multiple].
///
/// ```dart
/// PolariscopeAccordion<String>(
///   children: const [
///     PolariscopeDisclosure(value: 'a', title: Text('Plans'), child: Text('...')),
///     PolariscopeDisclosure(value: 'b', title: Text('Billing'), child: Text('...')),
///   ],
/// )
/// ```
///
/// {@category Containers}
class PolariscopeAccordion<T> extends StatefulWidget {
  /// An accordion with [children].
  const PolariscopeAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = false,
    this.collapsible = true,
    this.style,
  });

  /// The rows, each with its own [PolariscopeDisclosure.value].
  final List<Widget> children;

  /// The values of the open rows; when null, it keeps them itself.
  final Set<T>? expanded;

  /// The values of the rows that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open rows, after one was opened or closed.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one can be open.
  final bool multiple;

  /// Whether the last open row can be closed.
  final bool collapsible;

  /// Its style, over [PolariscopeThemeData.accordionStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  State<PolariscopeAccordion<T>> createState() => _AccordionState<T>();
}

class _AccordionState<T> extends State<PolariscopeAccordion<T>> {
  Rect? _focus;

  void _onFocus(Rect? r) {
    if (r != _focus) setState(() => _focus = r);
  }

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [widget.style, PolariscopeTheme.of(context).accordionStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final side = _disclosureSide(theme);
    return RawAccordion<T>(
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      multiple: widget.multiple,
      collapsible: widget.collapsible,
      child: Moulding(
        kind: PolariscopeAccordion,
        mould: Mould(ground: c.plate, radius: theme.shapes.plate, plate: true),
        focused: _focus != null,
        focusBox: _focus,
        child: _AccordionScope(
          onFocusRect: _onFocus,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in widget.children.indexed) ...[
                if (i > 0) PolariscopeDivider(indent: side, endIndent: side),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// How much of a disc stays clear at each side of its initials.
const double _avatarAside = 0.21;

// Each letter on its own: initials are not a word. A count stays whole, and its
// mark keeps it "+2" in either direction.
String _avatarInitials(BuildContext context, String letters) =>
    letters.startsWith('+')
    ? '\u{200E}$letters'
    : [
        for (final letter in letters.characters.take(3).toList())
          upperCaseFor(letter, Localizations.maybeLocaleOf(context)),
      ].join();

// Initials on a disc [size] across.
TextStyle _avatarLetters(PolariscopeThemeData theme, double size) =>
    theme.textTheme.label.copyWith(
      fontSize: size * 0.38,
      height: 1,
      fontVariations: const [FontVariation.weight(620)],
    );

/// A person's picture, or their initials.
///
/// ```dart
/// PolariscopeAvatar(initials: 'AL', semanticLabel: 'Ada Lovelace')
/// ```
///
/// {@category Display}
class PolariscopeAvatar extends StatelessWidget {
  /// An avatar with [child] or [initials].
  const PolariscopeAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.semanticLabel,
    this.style,
  });

  /// Up to three letters, or a number such as "+12", shown when there is no
  /// [child].
  final String? initials;

  /// The picture, which fills the circle.
  final Widget? child;

  /// The diameter.
  final double size;

  /// The person's name, for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.avatarStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).avatarStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final picture = child;
    final letters = initials;
    Widget? face;
    if (picture != null) {
      final inset = math.max(2.0, size * 0.06);
      face = Padding(
        padding: EdgeInsets.all(inset),
        child: ClipOval(child: SizedBox.expand(child: picture)),
      );
    } else if (letters != null) {
      // The letters are sized to the disc, as a picture would be: larger
      // text does not grow them past its rim (the label carries the name).
      // They keep a fifth of the disc clear each side, so a group's disc
      // lying over this one's edge leaves them whole.
      face = MediaQuery.withNoTextScaling(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size * _avatarAside,
            vertical: size * 0.12,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ReliefText(
                _avatarInitials(context, letters),
                style: _avatarLetters(theme, size).copyWith(color: c.ink),
                maxLines: 1,
              ),
            ),
          ),
        ),
      );
    }
    return Semantics(
      label: semanticLabel,
      image: picture != null,
      excludeSemantics: semanticLabel != null,
      child: SizedBox.square(
        dimension: size,
        child: Moulding(
          kind: PolariscopeAvatar,
          mould: Mould(ground: c.plate, radius: size / 2),
          child: face,
        ),
      ),
    );
  }
}

/// The avatars of several people, partly on top of each other, with "+3" for
/// the rest.
///
/// {@category Display}
class PolariscopeAvatarGroup extends StatelessWidget {
  /// A group of [children], usually each a [PolariscopeAvatar] of [size].
  const PolariscopeAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 40,
    this.overlap = 7,
    this.semanticLabel,
  });

  /// The avatars.
  final List<Widget> children;

  /// How many are shown before the rest are counted; all when null.
  final int? max;

  /// The width and height of an avatar.
  final double size;

  /// How far each covers the next; less where it would cover the initials.
  final double overlap;

  /// The name for a screen reader, instead of those of the avatars.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cap = max;
    final shown = cap == null ? children : children.take(cap).toList();
    final rest = children.length - shown.length;
    final discs = [
      ...shown,
      // The count reads "+2" right to left too (the mark keeps it left to
      // right).
      if (rest > 0)
        PolariscopeAvatar(
          initials:
              '\u{200E}+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
          size: size,
        ),
    ];
    final theme = PolariscopeTheme.of(context);
    // The disc on top ends short of the letters of the one under it.
    final step = avatarGroupStep(
      context,
      step: size - overlap,
      size: size,
      ring: 0,
      initials: [
        for (final disc in discs.skip(1))
          if (disc case PolariscopeAvatar(child: null, :final initials?))
            (
              _avatarInitials(context, initials),
              _avatarLetters(theme, disc.size).merge(
                RawStyleOf([disc.style, theme.avatarStyle], const {}).textStyle,
              ),
            ),
      ],
      drawnWidth: (width) => math.min(width, size * (1 - 2 * _avatarAside)),
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: size,
        width: size + step * (discs.length - 1),
        child: Stack(
          children: [
            // Drawn last to first: the first disc lies on top.
            for (var i = discs.length - 1; i >= 0; i--)
              PositionedDirectional(
                start: step * i,
                top: 0,
                width: size,
                height: size,
                child: discs[i],
              ),
          ],
        ),
      ),
    );
  }
}

/// A key on the keyboard, such as ⌘ or Esc, beside a menu row or in help.
///
/// ```dart
/// Row(children: [PolariscopeKbd('Ctrl'), PolariscopeKbd('K')])
/// ```
///
/// {@category Display}
class PolariscopeKbd extends StatelessWidget {
  /// A key with [label].
  const PolariscopeKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// The name of the key.
  final String label;

  /// The name for a screen reader, as "Control"; null uses [label].
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.kbdStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).kbdStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Moulding(
        kind: PolariscopeKbd,
        mould: Mould(ground: c.plate, radius: cornerOf(theme, 6)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: ReliefText(
                label,
                style: theme.textTheme.small.copyWith(
                  color: c.ink,
                  fontVariations: const [FontVariation.weight(600)],
                ),
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An entry of a [PolariscopeDescriptionList].
///
/// {@category Display}
@immutable
class PolariscopeDescription {
  /// [term] with its [details].
  const PolariscopeDescription(this.term, this.details);

  /// What is described.
  final String term;

  /// The value.
  final Widget details;
}

/// Terms with their details, beside or below each other.
///
/// {@category Display}
class PolariscopeDescriptionList extends StatelessWidget {
  /// A list of [items].
  const PolariscopeDescriptionList({
    super.key,
    required this.items,
    this.stacked,
    this.termFlex = 2,
    this.detailsFlex = 3,
    this.style,
  });

  /// The entries, in order.
  final List<PolariscopeDescription> items;

  /// Whether the details are below their terms; when null, only in a narrow
  /// space or with large text.
  final bool? stacked;

  /// The terms' share of the width, when side by side.
  final int termFlex;

  /// The details' share of the width, when side by side.
  final int detailsFlex;

  /// Its style, over [PolariscopeThemeData.descriptionListStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).descriptionListStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final termStyle = theme.textTheme.small.copyWith(
      color: c.inkSoft,
      fontVariations: const [FontVariation.weight(560)],
    );
    final detailStyle = theme.textTheme.body.copyWith(color: c.ink);
    return LayoutBuilder(
      builder: (context, constraints) {
        final big = MediaQuery.textScalerOf(context).scale(10) > 15;
        final under =
            stacked ??
            (big ||
                (constraints.hasBoundedWidth && constraints.maxWidth < 360));
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                child: MergeSemantics(
                  child: under
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            relieved(Text(item.term), termStyle),
                            const SizedBox(height: 2),
                            relieved(item.details, detailStyle),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              flex: termFlex,
                              child: relieved(Text(item.term), termStyle),
                            ),
                            const Gap(16),
                            Expanded(
                              flex: detailsFlex,
                              child: relieved(item.details, detailStyle),
                            ),
                          ],
                        ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The state of an entry in a [PolariscopeTimeline].
///
/// {@category Display}
enum PolariscopeTimelineStatus {
  /// It is done, and its circle is filled.
  done,

  /// It is happening now, and its circle has a dot.
  current,

  /// It is still to come, and its circle is empty.
  upcoming,
}

/// An entry of a [PolariscopeTimeline].
///
/// {@category Display}
@immutable
class PolariscopeTimelineEntry {
  /// An event titled [title].
  const PolariscopeTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.status = PolariscopeTimelineStatus.done,
    this.child,
    this.mark,
  });

  /// What happened.
  final String title;

  /// A line under the title.
  final String? subtitle;

  /// The time or the date, as text.
  final String? time;

  /// Its state.
  final PolariscopeTimelineStatus status;

  /// Something below the text, such as a card.
  final Widget? child;

  /// A mark of your own in place of the circle, 20 across at the normal text
  /// size, such as a `PolariscopeWorkMark`.
  final Widget? mark;
}

/// A list of events in the order of time, such as the history of an order.
///
/// {@category Display}
class PolariscopeTimeline extends StatelessWidget {
  /// A list of [entries].
  const PolariscopeTimeline({super.key, required this.entries, this.style});

  /// The entries, in order.
  final List<PolariscopeTimelineEntry> entries;

  /// Its style, over [PolariscopeThemeData.timelineStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `sideColor`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the filled circles.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).timelineStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    const d = 16.0;
    // The marker sits on the title's first line.
    final line = MediaQuery.textScalerOf(context).scale(20);
    final top = (line - d) / 2;
    final mark = MediaQuery.textScalerOf(context).scale(20);
    final wide = entries.any((e) => e.mark != null)
        ? math.max(28.0, mark + 8)
        : 28.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: wide,
                  child: Column(
                    children: [
                      SizedBox(
                        height: e.mark == null
                            ? top
                            : math.max(0, (line - mark) / 2),
                        child: i == 0 ? null : _Rail(color: c.rule),
                      ),
                      e.mark ??
                          SizedBox.square(
                            dimension: d,
                            child: _Marker(status: e.status, d: d),
                          ),
                      Expanded(
                        child: i == entries.length - 1
                            ? const SizedBox.shrink()
                            : _Rail(color: c.rule),
                      ),
                    ],
                  ),
                ),
                const Gap(10),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == entries.length - 1 ? 0 : 18,
                    ),
                    child: MergeSemantics(
                      child: Semantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // The time at the title's end, on its baseline,
                            // while both fit on its line, else on a line of its
                            // own under it.
                            SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: 12,
                                children: [
                                  Text(
                                    e.title,
                                    style: theme.textTheme.label.copyWith(
                                      color:
                                          e.status ==
                                              PolariscopeTimelineStatus.upcoming
                                          ? c.inkSoft
                                          : c.ink,
                                      fontVariations: [
                                        FontVariation.weight(
                                          e.status ==
                                                  PolariscopeTimelineStatus
                                                      .current
                                              ? 620
                                              : 540,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (e.time != null)
                                    Text(
                                      e.time!,
                                      style: theme.textTheme.caption,
                                      // On the title's line: the two share its
                                      // baseline.
                                      strutStyle: StrutStyle.fromTextStyle(
                                        theme.textTheme.label,
                                        forceStrutHeight: true,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (e.subtitle != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  e.subtitle!,
                                  style: theme.textTheme.small,
                                ),
                              ),
                            if (e.child != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: e.child,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 2,
      height: double.infinity,
      child: ColoredBox(color: color),
    ),
  );
}

class _Marker extends StatelessWidget {
  const _Marker({required this.status, required this.d});

  final PolariscopeTimelineStatus status;
  final double d;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final done = status == PolariscopeTimelineStatus.done;
    final now = status == PolariscopeTimelineStatus.current;
    return ExcludeSemantics(
      child: Moulding(
        mould: Mould(
          ground: groundOf(context),
          radius: d / 2,
          print: done ? MouldPrint(color: c.key) : null,
        ),
        child: now
            ? Center(
                child: SizedBox.square(
                  dimension: 7,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.key,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

/// A picture or a frame of a video, with a caption. While there is none, it
/// shows an icon.
///
/// {@category Display}
class PolariscopeMedia extends StatelessWidget {
  /// A frame for [child].
  const PolariscopeMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = PolariscopeIcons.grid,
    this.semanticLabel,
    this.style,
  });

  /// The picture, usually an [Image] with `fit: BoxFit.cover`; null while there
  /// is none.
  final Widget? child;

  /// The width divided by the height; that of [child] when null.
  final double? aspectRatio;

  /// A text under the picture.
  final String? caption;

  /// The icon while there is no picture.
  final PolariscopeIconData placeholderIcon;

  /// A description of the picture for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.mediaStyle].
  ///
  /// Uses `backgroundColor` and `borderRadius`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).mediaStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final r = radiusOf(
      RawStyleOf([style, theme.mediaStyle], const {}),
      theme.shapes.plate,
      Directionality.of(context),
    );
    const inset = 5.0;
    final picture = child;
    Widget frame = Moulding(
      kind: PolariscopeMedia,
      mould: Mould(ground: c.plate, radius: r, plate: true),
      child: Padding(
        padding: const EdgeInsets.all(inset),
        child: picture == null
            ? Center(
                child: PolariscopeIcon(
                  placeholderIcon,
                  size: 28,
                  color: c.inkFaint,
                  applyTextScaling: false,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(math.max(0, r - inset)),
                child: picture,
              ),
      ),
    );
    final ratio = aspectRatio;
    if (ratio != null) frame = AspectRatio(aspectRatio: ratio, child: frame);
    final words = caption;
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          frame,
          if (words != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 0),
              child: Text(words, style: theme.textTheme.small),
            ),
        ],
      ),
    );
  }
}

/// Whether a number went up, went down or stayed the same.
typedef PolariscopeStatTrend = RawStatTrend;

/// Shows the numbers of several stats side by side in one size, the one that
/// suits the longest.
///
/// ```dart
/// PolariscopeStatGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Display}
typedef PolariscopeStatGroup = RawStatGroup;

/// A number with a label, as on a dashboard. It can also show its change and a
/// small chart.
///
/// Put several in a [PolariscopeStatGroup], so that their numbers have the same
/// size.
///
/// ```dart
/// PolariscopeStat(
///   label: 'Billable',
///   value: '31.5 h',
///   change: '4.5 h',
///   trend: PolariscopeStatTrend.up,
///   comparison: 'vs last week',
/// )
/// ```
///
/// {@category Display}
class PolariscopeStat extends StatelessWidget {
  /// The number [value] with [label].
  const PolariscopeStat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.footnote,
    this.history,
    this.historySummary,
    this.style,
  });

  /// The label.
  final String label;

  /// The number, as text.
  final String value;

  /// How much it changed, without a sign. It needs a [trend], which gives the
  /// sign and the arrow.
  final String? change;

  /// Whether it went up, went down or stayed the same.
  final PolariscopeStatTrend? trend;

  /// Whether more is good; false for costs or errors. It sets the colour of the
  /// [change].
  final bool increaseIsPositive;

  /// What the change is compared with, as "vs last week".
  final String? comparison;

  /// A note below it.
  final String? footnote;

  /// The earlier values, with the oldest first, for a small chart.
  final List<double>? history;

  /// A sentence about the [history], for a screen reader.
  final String? historySummary;

  /// Its style, over [PolariscopeThemeData.statStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, PolariscopeTheme.of(context).statStyle], _build);

  Widget _build(BuildContext context) => RawStat(
    label: label,
    value: value,
    change: change,
    trend: trend,
    increaseIsPositive: increaseIsPositive,
    comparison: comparison,
    footnote: footnote,
    history: history,
    historySummary: historySummary,
    builder: (context, s) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final tone = switch (s.sentiment) {
        RawStatSentiment.positive => c.success,
        RawStatSentiment.negative => c.danger,
        RawStatSentiment.neutral => c.inkSoft,
      };
      final moved = s.signedChange;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          relieved(
            Text(s.label),
            theme.textTheme.small.copyWith(color: c.inkSoft),
          ),
          const SizedBox(height: 4),
          // A figure too long for its place steps down whole.
          RawStatValue(
            fit: true,
            child: Text.rich(
              TextSpan(
                children: [
                  for (final p in s.valueParts)
                    TextSpan(
                      text: p.text,
                      style: p.isUnit
                          ? theme.textTheme.heading.copyWith(color: c.inkSoft)
                          : null,
                    ),
                ],
              ),
              style: theme.textTheme.display.copyWith(color: c.ink),
              maxLines: 1,
            ),
          ),
          if (moved != null || s.comparison != null) ...[
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                if (moved != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (s.trend != null && s.trend != RawStatTrend.flat)
                        PolariscopeIcon(
                          s.trend == RawStatTrend.up
                              ? PolariscopeIcons.arrowUp
                              : PolariscopeIcons.arrowDown,
                          size: 14,
                          color: tone,
                        ),
                      Text(
                        moved,
                        style: theme.textTheme.small.copyWith(
                          color: tone,
                          fontVariations: const [FontVariation.weight(600)],
                        ),
                      ),
                    ],
                  ),
                if (s.comparison != null)
                  Text(s.comparison!, style: theme.textTheme.small),
              ],
            ),
          ],
          if (s.history.length > 1) ...[
            const SizedBox(height: 10),
            // The figure already says it; the line is for the eye.
            ExcludeSemantics(
              child: LayoutBuilder(
                builder: (context, box) => PolariscopeSparkline(
                  values: s.history,
                  semanticLabel: '',
                  width: box.maxWidth.isFinite ? box.maxWidth : 160,
                ),
              ),
            ),
          ],
          if (s.footnote != null) ...[
            const SizedBox(height: 6),
            Text(s.footnote!, style: theme.textTheme.caption),
          ],
        ],
      );
    },
  );
}

/// Whether the user or somebody else wrote a message.
typedef PolariscopeChatSide = RawChatSide;

/// The place of a message among those that one person wrote in a row.
typedef PolariscopeChatRunPosition = RawChatRunPosition;

/// The state of a message the user sent.
typedef PolariscopeChatStatus = RawChatStatus;

// A chat bubble's text inset from its edge, which its sender's name and its
// time keep too.
const double _textInset = 15;

/// A message in a chat, with its sender, time and status.
///
/// Several messages of one person in a row are closer together, with the name
/// above the first and the time below the last. Set [position] for this.
///
/// {@category Display}
class PolariscopeChatBubble extends StatelessWidget {
  /// A message with [text].
  const PolariscopeChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = PolariscopeChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose message it is.
  final PolariscopeChatSide side;

  /// The text.
  final String text;

  /// Its place among the messages of one person in a row.
  /// [RawChatMessage.runPositionsOf] finds it for a whole list.
  final PolariscopeChatRunPosition position;

  /// The name of the other person, above the first message in a row.
  final String? sender;

  /// The time, below the last message in a row.
  final DateTime? time;

  /// The state of the user's own message.
  final PolariscopeChatStatus? status;

  /// Sends a failed message again.
  final VoidCallback? onRetry;

  /// Whether the time uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [PolariscopeThemeData.chatBubbleStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the user's own messages.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).chatBubbleStyle,
  ], _build);

  Widget _build(BuildContext context) => RawChatMessage(
    side: side,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
    builder: (context, d) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final words = RawWidgetsLocalizations.of(context);
      final out = d.isOutgoing;
      final r = cornerOf(theme, 18);
      final ink = out ? c.onKey : c.ink;
      final who = sender;
      // Drawn as the other looks' receipts are, "15:41 · Read"; a screen reader
      // hears the bubble's own label, joined as a list.
      final meta = [?d.timeLabel, ?d.statusLabel].join(' · ');
      final retry = d.retry;
      final bubble = Moulding(
        kind: PolariscopeChatBubble,
        mould: Mould(
          ground: out ? groundOf(context) : c.plate,
          radius: r,
          plate: true,
          notch: d.isFailed,
          print: out ? MouldPrint(color: c.key) : null,
        ),
        relieve: !out,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            d.isFailed ? 28 : _textInset,
            10,
            _textInset,
            11,
          ),
          child: Relief(
            ground: out ? c.key : c.plate,
            printed: out,
            child: ReliefText(
              text,
              style: theme.textTheme.body.copyWith(color: ink),
            ),
          ),
        ),
      );
      return LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: EdgeInsets.only(bottom: d.closesRun ? 10 : 3),
          child: Align(
            alignment: d.alignment,
            widthFactor: constraints.hasBoundedWidth ? null : 1,
            heightFactor: 1,
            child: ConstrainedBox(
              // A bubble keeps to four fifths of the thread.
              constraints: BoxConstraints(
                maxWidth: constraints.hasBoundedWidth
                    ? constraints.maxWidth * 0.8
                    : 480,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: out
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  // The name over a run and the time under it stand on the
                  // bubble text's edge: one edge for the words round a run.
                  if (!out && d.opensRun && who != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        _textInset,
                        0,
                        _textInset,
                        4,
                      ),
                      child: Text(who, style: theme.textTheme.caption),
                    ),
                  bubble,
                  if (d.closesRun && (meta.isNotEmpty || retry != null))
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        _textInset,
                        4,
                        _textInset,
                        0,
                      ),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          if (d.isFailed)
                            PolariscopeIcon(
                              PolariscopeIcons.error,
                              size: 14,
                              color: c.danger,
                            ),
                          if (meta.isNotEmpty)
                            Text(
                              meta,
                              style: theme.textTheme.caption.copyWith(
                                color: d.isFailed ? c.danger : c.inkSoft,
                              ),
                            ),
                          if (retry != null)
                            PolariscopeLink(
                              onPressed: retry,
                              child: Text(words.retryButtonLabel),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A scroll view with a scroll bar that can be dragged.
///
/// The arrow keys, Page Up, Page Down, Home and End scroll it while it has the
/// focus.
///
/// {@category Containers}
class PolariscopeScrollArea extends StatefulWidget {
  /// A scroll bar for [child].
  const PolariscopeScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.style,
  });

  /// The controller of the scroll view in [child]. Give it the same one.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// Whether the bar is always shown, not only while it scrolls.
  final bool alwaysShown;

  /// Whether it can get the keyboard's focus.
  final bool focusable;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.scrollAreaStyle].
  ///
  /// Uses [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  State<PolariscopeScrollArea> createState() => _ScrollAreaState();
}

class _ScrollAreaState extends State<PolariscopeScrollArea> {
  final FocusNode _node = FocusNode(debugLabel: 'PolariscopeScrollArea');
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(_changed);
  }

  void _changed() {
    final f = _node.hasFocus;
    if (f != _focused) setState(() => _focused = f);
  }

  @override
  void dispose() {
    _node
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    PolariscopeTheme.of(context).scrollAreaStyle,
  ], _build);

  Widget _build(BuildContext context) {
    const thick = 12.0;
    return FocusWithin(
      builder: (context, keyboard) => RawScrollArea(
        controller: widget.controller,
        axis: widget.axis,
        thickness: thick,
        minThumbLength: 36,
        // The keys' focus shows on the thumb, so it shows while they hold it.
        visibility: widget.alwaysShown || keyboard && _focused
            ? RawScrollbarVisibility.always
            : RawScrollbarVisibility.auto,
        focusable: widget.focusable,
        focusNode: _node,
        semanticLabel: widget.semanticLabel,
        step: 48,
        trackBuilder: (context, thumb) => const SizedBox.expand(),
        thumbBuilder: (context, thumb) {
          if (!thumb.visible) return const SizedBox.expand();
          final held =
              thumb.states.contains(WidgetState.pressed) ||
              thumb.states.contains(WidgetState.dragged);
          // Clear of the edge it runs along, so it never lies on the
          // moulded rim of a plate the area fills.
          return Padding(
            padding: const EdgeInsets.all(3),
            child: Moulding(
              kind: PolariscopeScrollArea,
              mould: Mould(ground: groundOf(context), radius: thick / 2),
              pressed: held,
              focused: keyboard && _focused,
              core: 6,
            ),
          );
        },
        child: AppContent(child: widget.child),
      ),
    );
  }
}
