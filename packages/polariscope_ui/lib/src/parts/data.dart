import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'charts.dart';
import 'common.dart';
import 'groups.dart';
import 'kit.dart';
import 'lists.dart';
import '../material/merge.dart';

/// The words over a section of a screen or a list: small capitals in the
/// soft ink, with an optional action at the end.
///
/// ```dart
/// PolariscopeSectionHeader('This week')
/// ```
///
/// {@category Containers}
class PolariscopeSectionHeader extends StatelessWidget {
  /// A header reading [text].
  const PolariscopeSectionHeader(this.text, {super.key, this.trailing});

  /// Its words.
  final String text;

  /// An action at the end (a link, a text button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final end = trailing;
    return Padding(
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
          if (end != null) ...[const Gap(12), end],
        ],
      ),
    );
  }
}

/// Rows on one plate: list tiles, separated by hairlines, with a header
/// above and a footer below. A press on any row runs on across the plate.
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
  /// A plate of [children].
  const PolariscopeListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent = 16,
    this.merge,
  });

  /// The rows, usually [PolariscopeListTile]s.
  final List<Widget> children;

  /// The section's name, above the plate.
  final String? header;

  /// A note under the plate.
  final String? footer;

  /// How far in from the start the hairlines between rows begin.
  final double dividerIndent;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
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
          merge: merge,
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

/// Inside an accordion's plate: its disclosures draw no plate of their own,
/// and tell it which row has keyboard focus.
class _AccordionScope extends InheritedWidget {
  const _AccordionScope({required this.onFocusRect, required super.child});

  final ValueChanged<Rect?> onFocusRect;

  static _AccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AccordionScope>();

  @override
  bool updateShouldNotify(_AccordionScope old) =>
      onFocusRect != old.onFocusRect;
}

/// A heading that shows or hides what it covers: a plate whose header row
/// presses, its chevron turning as the body opens beneath it, on the same
/// plate.
///
/// Inside a [PolariscopeAccordion] it is a row of the accordion's plate.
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
  /// A disclosure titled [title] over [child].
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
    this.merge,
  });

  /// The heading, usually a [Text].
  final Widget title;

  /// What it shows when open.
  final Widget child;

  /// Before the heading: an icon.
  final Widget? leading;

  /// After the heading: a count, a status.
  final Widget? trailing;

  /// Its value inside a [PolariscopeAccordion].
  final Object? value;

  /// Whether it is open, for a caller that keeps it; null: it keeps its own.
  final bool? expanded;

  /// Whether it starts open, when it keeps its own.
  final bool initiallyExpanded;

  /// Called with whether it is open after a press.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether the header takes presses.
  final bool enabled;

  /// Whether the body stays built while closed.
  final bool maintainState;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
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
      merge: widget.disclosure.merge,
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

class _DisclosureBody extends StatelessWidget {
  const _DisclosureBody({required this.disclosure, required this.onFocusRect});

  final PolariscopeDisclosure disclosure;
  final ValueChanged<Rect?> onFocusRect;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final d = disclosure;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: off ? c.inkFaint : c.inkSoft,
                      size: 20,
                    ),
                    child: Row(
                      children: [
                        if (lead != null) ...[lead, const Gap(12)],
                        Expanded(
                          child: relieved(
                            d.title,
                            theme.textTheme.label.copyWith(
                              color: ink,
                              fontVariations: const [FontVariation.weight(560)],
                            ),
                            maxLines: 2,
                          ),
                        ),
                        if (trail != null) ...[
                          const Gap(12),
                          relieved(
                            trail,
                            theme.textTheme.small.copyWith(color: c.inkSoft),
                            maxLines: 1,
                          ),
                        ],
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
            d.leading == null ? 16 : 48,
            0,
            16,
            14,
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.inkSoft),
            child: d.child,
          ),
        ),
      ),
    );
  }
}

/// Disclosures on one plate, hairlines between them: one open at a time, or
/// any number with [multiple]. The arrows move between the headers.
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
  /// A plate of the disclosures in [children], each with a value.
  const PolariscopeAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = false,
    this.collapsible = true,
    this.merge,
  });

  /// The disclosures, each given a [PolariscopeDisclosure.value].
  final List<Widget> children;

  /// The values open, for a caller that keeps them; null: it keeps its own.
  final Set<T>? expanded;

  /// The values open at first, when it keeps its own.
  final Set<T> initiallyExpanded;

  /// Called with the values open after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one can be open.
  final bool multiple;

  /// Whether the last open one can close.
  final bool collapsible;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  State<PolariscopeAccordion<T>> createState() => _AccordionState<T>();
}

class _AccordionState<T> extends State<PolariscopeAccordion<T>> {
  Rect? _focus;

  void _onFocus(Rect? r) {
    if (r != _focus) setState(() => _focus = r);
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return RawAccordion<T>(
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      multiple: widget.multiple,
      collapsible: widget.collapsible,
      child: Moulding(
        kind: PolariscopeAccordion,
        merge: widget.merge,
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
                if (i > 0) const PolariscopeDivider(indent: 16, endIndent: 16),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A person or a team as a round plastic disc: their picture, or their
/// initials in the ink.
///
/// ```dart
/// PolariscopeAvatar(initials: 'AL', semanticLabel: 'Ada Lovelace')
/// ```
///
/// {@category Display}
class PolariscopeAvatar extends StatelessWidget {
  /// A disc of [size] showing [child] or [initials].
  const PolariscopeAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.semanticLabel,
    this.merge,
  });

  /// Up to three characters (two letters, or a count such as `+12`), shown
  /// when there is no [child].
  final String? initials;

  /// A picture, usually an [Image]: shown inside the disc's rim.
  final Widget? child;

  /// Its diameter.
  final double size;

  /// Who it is, for a screen reader.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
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
            horizontal: size * 0.21,
            vertical: size * 0.12,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ReliefText(
                // Each letter on its own: initials are not a word.
                [
                  for (final letter in letters.characters.take(3))
                    upperCaseFor(letter, Localizations.maybeLocaleOf(context)),
                ].join(),
                style: theme.textTheme.label.copyWith(
                  color: c.ink,
                  fontSize: size * 0.38,
                  height: 1,
                  fontVariations: const [FontVariation.weight(620)],
                ),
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
          merge: merge,
          mould: Mould(ground: c.plate, radius: size / 2),
          child: face,
        ),
      ),
    );
  }
}

/// Avatars overlapping in a row, the first on top, and a disc counting
/// those past [max].
///
/// {@category Display}
class PolariscopeAvatarGroup extends StatelessWidget {
  /// A row of [children] (usually [PolariscopeAvatar]s of [size]).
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

  /// How many show before a "+n" disc; all when null.
  final int? max;

  /// Each disc's diameter.
  final double size;

  /// How far each disc covers the next: up to about a sixth of [size]
  /// leaves the next disc's initials whole.
  final double overlap;

  /// What a screen reader hears for the group ("4 people").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cap = max;
    final shown = cap == null ? children : children.take(cap).toList();
    final rest = children.length - shown.length;
    final discs = [
      ...shown,
      if (rest > 0) PolariscopeAvatar(initials: '+$rest', size: size),
    ];
    final step = size - overlap;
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

/// A keyboard key, as a shortcut names it: a small moulded cap.
///
/// ```dart
/// Row(children: [PolariscopeKbd('Ctrl'), PolariscopeKbd('K')])
/// ```
///
/// {@category Display}
class PolariscopeKbd extends StatelessWidget {
  /// A cap reading [label].
  const PolariscopeKbd(this.label, {super.key, this.semanticLabel, this.merge});

  /// What the cap reads.
  final String label;

  /// What a screen reader hears ("Control").
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Moulding(
        kind: PolariscopeKbd,
        merge: merge,
        mould: Mould(ground: c.plate, radius: 6),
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

/// A term and what it says of a [PolariscopeDescriptionList].
///
/// {@category Display}
@immutable
class PolariscopeDescription {
  /// [term] described by [details].
  const PolariscopeDescription(this.term, this.details);

  /// The name.
  final String term;

  /// What it says, usually a [Text].
  final Widget details;
}

/// Terms and their descriptions: side by side where there is room, the
/// description under its term where there is not.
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
  });

  /// The terms and descriptions.
  final List<PolariscopeDescription> items;

  /// Whether each description goes under its term; by the width when null
  /// (under it below 360 wide or at large text).
  final bool? stacked;

  /// The term column's share of the width, side by side.
  final int termFlex;

  /// The description column's share of the width, side by side.
  final int detailsFlex;

  @override
  Widget build(BuildContext context) {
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

/// Where an entry of a [PolariscopeTimeline] stands.
///
/// {@category Display}
enum PolariscopeTimelineStatus {
  /// Done: its marker is printed.
  done,

  /// Under way: a dot is printed in its marker.
  current,

  /// Still to come: a clear marker.
  upcoming,
}

/// One entry of a [PolariscopeTimeline].
///
/// {@category Display}
@immutable
class PolariscopeTimelineEntry {
  /// An entry titled [title].
  const PolariscopeTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.status = PolariscopeTimelineStatus.done,
    this.child,
  });

  /// What happened.
  final String title;

  /// A line under it.
  final String? subtitle;

  /// When, as words ("09:40", "Yesterday").
  final String? time;

  /// Where it stands.
  final PolariscopeTimelineStatus status;

  /// More under it (a card, a note).
  final Widget? child;
}

/// Events in order down a rail: a moulded marker each, printed when done,
/// pinned while under way, clear while still to come.
///
/// {@category Display}
class PolariscopeTimeline extends StatelessWidget {
  /// A timeline of [entries], first at the top.
  const PolariscopeTimeline({super.key, required this.entries});

  /// The entries.
  final List<PolariscopeTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    const d = 16.0;
    // The marker sits on the title's first line.
    final line = MediaQuery.textScalerOf(context).scale(20);
    final top = (line - d) / 2;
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
                  width: 28,
                  child: Column(
                    children: [
                      SizedBox(
                        height: top,
                        child: i == 0 ? null : _Rail(color: c.rule),
                      ),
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Expanded(
                                  child: Text(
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
                                ),
                                if (e.time != null) ...[
                                  const Gap(12),
                                  Text(e.time!, style: theme.textTheme.caption),
                                ],
                              ],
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

/// A picture or a video's frame set in a plate, with a caption under it;
/// a placeholder icon while there is none.
///
/// {@category Display}
class PolariscopeMedia extends StatelessWidget {
  /// A frame of [child] at [aspectRatio].
  const PolariscopeMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = PolariscopeIcons.grid,
    this.semanticLabel,
    this.merge,
  });

  /// The picture, usually an [Image] with `fit: BoxFit.cover`.
  final Widget? child;

  /// Width over height; the child's own when null.
  final double? aspectRatio;

  /// Words under the frame.
  final String? caption;

  /// Shown while there is no [child].
  final PolariscopeIconData placeholderIcon;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final r = theme.shapes.plate;
    const inset = 5.0;
    final picture = child;
    Widget frame = Moulding(
      kind: PolariscopeMedia,
      merge: merge,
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
                borderRadius: BorderRadius.circular(r - inset),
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

/// How a [PolariscopeStat]'s figure moved.
typedef PolariscopeStatTrend = RawStatTrend;

/// One figure that matters: its name, the figure, how it moved and what
/// against, and a line of its history.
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
  /// The figure [value] named [label].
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
  });

  /// What it counts.
  final String label;

  /// The figure, as words.
  final String value;

  /// How much it moved, as words, unsigned.
  final String? change;

  /// Which way it moved.
  final PolariscopeStatTrend? trend;

  /// Whether a rise is good news (time billed) or bad (time lost).
  final bool increaseIsPositive;

  /// What it moved against ("vs last week").
  final String? comparison;

  /// A note under it.
  final String? footnote;

  /// Its recent values, oldest first, drawn as a line.
  final List<double>? history;

  /// What the line says, for a screen reader.
  final String? historySummary;

  @override
  Widget build(BuildContext context) => RawStat(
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
          Text.rich(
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

/// Which side of a thread a [PolariscopeChatBubble] is on.
typedef PolariscopeChatSide = RawChatSide;

/// Where a bubble falls in a run from one sender.
typedef PolariscopeChatRunPosition = RawChatRunPosition;

/// Where a sent message stands.
typedef PolariscopeChatStatus = RawChatStatus;

/// A message of a conversation, moulded as a plate: yours printed in the
/// key ink at the end of the thread, theirs clear at the start. A failed
/// one has a notch cut into its edge and offers to send again.
///
/// {@category Display}
class PolariscopeChatBubble extends StatelessWidget {
  /// A bubble of [text] on [side].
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
    this.merge,
  });

  /// Whose message it is.
  final PolariscopeChatSide side;

  /// The message.
  final String text;

  /// Where it falls in a run from one sender.
  final PolariscopeChatRunPosition position;

  /// Who sent it, over the first of their run.
  final String? sender;

  /// When it was sent, under the last of a run.
  final DateTime? time;

  /// Where a message you sent stands.
  final PolariscopeChatStatus? status;

  /// Sends a failed message again.
  final VoidCallback? onRetry;

  /// Whether times read 24-hour; the platform's way when null.
  final bool? alwaysUse24HourFormat;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) => RawChatMessage(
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
      const r = 18.0;
      final ink = out ? c.onKey : c.ink;
      final who = sender;
      final meta = [?d.timeLabel, ?d.statusLabel].join(words.listSeparator);
      final retry = d.retry;
      final bubble = Moulding(
        kind: PolariscopeChatBubble,
        merge: merge,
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
            d.isFailed ? 28 : 15,
            10,
            15,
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
                  if (!out && d.opensRun && who != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 6, 4),
                      child: Text(who, style: theme.textTheme.caption),
                    ),
                  bubble,
                  if (d.closesRun && (meta.isNotEmpty || retry != null))
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 6, 0),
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

/// A scroll view with a plastic thumb a pointer can drag, the keyboard's
/// arrows and page keys scrolling it once it has focus (the thumb then
/// turns the analyser).
///
/// {@category Containers}
class PolariscopeScrollArea extends StatefulWidget {
  /// A scroll area round [child], a scroll view driven by [controller].
  const PolariscopeScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.merge,
  });

  /// The controller of the scroll view in [child].
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// Whether the thumb shows at rest, not only while scrolling or hovered.
  final bool alwaysShown;

  /// Whether the area takes focus, for the keyboard.
  final bool focusable;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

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
  Widget build(BuildContext context) {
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
              merge: widget.merge,
              mould: Mould(ground: groundOf(context), radius: thick / 2),
              pressed: held,
              focused: keyboard && _focused,
              core: 6,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
