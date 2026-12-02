import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/relief.dart';
import '../../parts/sizes.dart';
import '../../icons.dart';
import '../../parts/cap_label.dart';
import '../../parts/chosen.dart';
import '../../parts/corners.dart';
import '../../parts/in_row.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import 'check_indicator.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// What `chevron_right` 16 leaves blank after its ink: its art ends at 10.85
/// of its 16.
const double _chevronBlank = 5;

/// Fluent 2's list item: one row of a list (a file, a thread, a meeting, a
/// setting), its [leading] part (or an [icon] in the second ink) before
/// the [title] in body1 over a [subtitle] in caption1, a [value] in body1
/// and the second ink and a [trailing] part (a tag, a switch) at the end,
/// then the [chevron] of a row that opens a page, its ink on the row's end.
/// 40 tall at least (the floor under a finger), 8 over and under its
/// words. With [onTap] it is one press on the subtle fill's hover and
/// pressed steps; [selected] marks the page's own row in the selected fill. With [checked] set it is
/// a row of a multiple selection: Fluent's checkbox at its start, a press
/// asking [onChanged] for the other state. [enabled] false draws it
/// in the disabled ink and makes it inert. An [action] (the row's menu
/// button) stands after its end, on its fill. Read as one: its words, then
/// its parts.
///
/// ```dart
/// Fluent2ListItem(icon: Fluent2Icon(Fluent2Icons.document), title: Text('Q3 plan.docx'), subtitle: Text('Kai Tanaka edited 2h ago'), chevron: true, onTap: open)
/// ```
class Fluent2ListItem extends StatelessWidget {
  /// A list item titled [title].
  const Fluent2ListItem({
    required this.title,
    this.subtitle,
    this.leading,
    this.icon,
    this.value,
    this.trailing,
    this.chevron = false,
    this.action,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.checked,
    this.onChanged,
    this.enabled = true,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// This row's own look over `Fluent2ThemeData.listItemTheme`, in its
  /// states (hovered, pressed, selected, disabled): `fill`, `overlay`,
  /// `foreground` (the title's ink), `textStyle` (the title's type),
  /// `padding` and `minimumSize`. The theme's density moves a desktop
  /// row's height and padding; a phone's row keeps its 44.
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final Fluent2Style? style;

  /// The item's main words.
  final Widget title;

  /// The line under the title.
  final Widget? subtitle;

  /// What stands at the start: an avatar, an image, a control.
  final Widget? leading;

  /// A glyph at the start where there is no [leading] part.
  final Widget? icon;

  /// A value at the end, before [trailing] (Monthly, 12 MB).
  final Widget? value;

  /// What stands at the end: a tag, a switch, a time.
  final Widget? trailing;

  /// The chevron of a row that opens a page.
  final bool chevron;

  /// A control after the row's end (its menu button). It stands on the
  /// row's fill (the chosen row's selected fill, the row's hover and press)
  /// out to the row's end, but is its own target and its own node, apart
  /// from the row's press and the words read with it.
  ///
  /// ```dart
  /// Fluent2ListItem(title: Text('Q3 plan.docx'), selected: true, onTap: open, action: Fluent2IconButton(Fluent2Icon(Fluent2Icons.moreHorizontal), semanticLabel: 'More options', onPressed: openMenu))
  /// ```
  final Widget? action;

  /// What a press on the row does.
  final VoidCallback? onTap;

  /// What a long press does (the row's menu on a phone).
  final VoidCallback? onLongPress;

  /// Marks the row the page is about (the open thread).
  final bool selected;

  /// Set for a row of a multiple selection: chosen or not.
  final bool? checked;

  /// Asked for the other state when a selection row is pressed.
  final ValueChanged<bool>? onChanged;

  /// False draws the row disabled and inert.
  final bool enabled;

  /// What a screen reader says for the words; null says the title and the
  /// subtitle.
  final String? semanticLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// The least height of a row at [context]: 40 on the desktop, a target
  /// elsewhere (the floor, 40).
  static double minHeightOf(BuildContext context) =>
      Fluent2Layout.isWide(context) && !Fluent2Layout.padded(context)
      ? 40
      : Fluent2Layout.hitTargetOf(context);

  // The text scale past which a row's words come first (the value under the
  // title): iOS's accessibility sizes start near it.
  static const double _largeText = 1.3;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final wide = Fluent2Layout.isWide(context);
    final check = checked;
    final change = onChanged;
    final VoidCallback? press = !enabled
        ? null
        : check != null
        ? (change == null ? null : () => change(!check))
        : onTap;
    final side = wide ? t.spacing.m : t.spacing.l;
    final layers = [style, t.listItemTheme];
    // A row that presses speaks its own label and value, so its words stay
    // out of the reading: merged in too, each was heard twice.
    final speaks = press != null || onTap != null || check != null;

    final inert = !enabled || (check != null && change == null);
    Set<WidgetState> statesOf(Fluent2Press state) => {
      if (inert || state == Fluent2Press.disabled) WidgetState.disabled,
      if (state == Fluent2Press.hover) WidgetState.hovered,
      if (state == Fluent2Press.pressed) WidgetState.pressed,
      if (selected || (check ?? false)) WidgetState.selected,
    };
    // The row's ground in [state]: its fill, under the style's wash.
    Color groundOf(Fluent2Press state) {
      final look = Fluent2StyleOf(layers, statesOf(state));
      final own = state == Fluent2Press.disabled
          ? t.colors.subtleBackground
          : selected
          ? fluent2Step(t, t.colors.subtleBackgroundSelected)
          : state.pick(
              t.colors.subtleBackground,
              fluent2Step(t, t.colors.subtleBackgroundHover),
              fluent2Step(t, t.colors.subtleBackgroundPressed),
            );
      final fill = look.fill ?? own;
      final wash = look.overlay?.resolve(look.states);
      return wash == null ? fill : Color.alphaBlend(wash, fill);
    }

    // With an action the row and its action stand on one ground
    // (_ActionRow), so the row's own face is clear.
    final control = action;
    // On Windows the chosen row wears ListView's selection indicator at its
    // start (`ListViewItemSelectionIndicator*`: the accent, 3 by 16, its
    // corner 1.5); a row of a multiple selection shows its check instead.
    final pill = fluent2OnWindows(t) && selected && check == null;

    Widget face(Fluent2Press state) {
      final look = Fluent2StyleOf(layers, statesOf(state));
      final ink = look.foreground ?? (inert ? t.textDisabled : t.textPrimary);
      final quiet = inert ? t.textDisabled : t.textSecondary;
      final glyph = inert ? t.textDisabled : t.textSecondary;
      final subtitle = this.subtitle;
      // At a large text size the words come first: the title runs on to
      // more lines and the value stands under it, as iOS lays out a row at
      // the accessibility sizes, rather than the title cut beside a value.
      final large =
          MediaQuery.textScalerOf(context).scale(14) > 14 * _largeText;
      final value = large ? null : this.value;
      final under = large ? this.value : null;
      final int? subtitleLines =
          subtitle == null ||
              !(fluent2PlainText(subtitle)?.contains(' ') ?? true)
          ? 1
          : large
          ? null
          : 2;
      final head = fluent2Words(
        title,
        maxLines: large ? 3 : 1,
        overflow: TextOverflow.ellipsis,
        style: t.body1.merge(look.textStyle).c(ink),
      );
      // A title alone stands on the row's middle by its capitals.
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitle == null && under == null)
            fluent2CapCentred(head)
          else
            head,
          // A subtitle of one word (an address, a path) keeps to one line,
          // cut at its end, rather than broken inside the word. Of more
          // words it keeps to two, and at a large text size it runs on, as
          // the title does: the words come first. (An ellipsis with no line
          // cap would still cut the first line too wide, so a subtitle that
          // runs on clips, which it never needs.)
          if (subtitle != null)
            fluent2Words(
              subtitle,
              maxLines: subtitleLines,
              overflow: subtitleLines == null
                  ? TextOverflow.clip
                  : TextOverflow.ellipsis,
              style: t.caption1.c(quiet),
            ),
          if (under != null) fluent2Words(under, style: t.body1.c(quiet)),
        ],
      );
      final lead =
          leading ??
          (icon == null
              ? null
              // The glyph grows with the reader's text, as the title does.
              : fluent2IconSlot(
                  icon!,
                  size: MediaQuery.textScalerOf(context).scale(
                    look.iconSize ??
                        (wide ? Fluent2IconSize.i20 : Fluent2IconSize.i24),
                  ),
                  color: glyph,
                ));
      final ground = control == null
          ? groundOf(state)
          : const Color(0x00000000);
      final Widget? valueBox = value == null
          ? null
          : ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: ExcludeSemantics(
                excluding: speaks,
                child: fluent2CapCentred(
                  fluent2Words(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: t.body1.c(quiet),
                  ),
                ),
              ),
            );
      // The end part (a tag, a switch, a time) at its own width, up to two
      // thirds of the line with the words: a long tag ellipsizes rather
      // than pushing the title out.
      final Widget? end = trailing == null
          ? null
          : Fluent2InRow(child: trailing!);
      return fluent2EasedInks([ground], (context, inks) {
        final [ground] = inks;
        // The density moves the desktop row; a phone's row keeps the floor.
        final least =
            look.minimumSize?.height ??
            (wide
                ? t.density.height(minHeightOf(context), least: 24)
                : minHeightOf(context));
        final room =
            look.padding(Directionality.of(context)) ??
            t.density.padding(
              EdgeInsets.symmetric(horizontal: side, vertical: t.spacing.s),
            );
        // The room over and under is the words': a part at the end (a
        // switch's touch target) stands in the row's height, centred,
        // and never makes it taller than its neighbours.
        final padded = Padding(
          padding: EdgeInsets.only(top: room.top, bottom: room.bottom),
          child: ExcludeSemantics(excluding: speaks, child: words),
        );
        final box = ColoredBox(
          color: ground,
          child: ConstrainedBox(
            constraints: fluent2Constraints(look, minHeight: least),
            child: Padding(
              padding: EdgeInsets.only(left: room.left, right: room.right),
              child: Row(
                spacing: t.spacing.m,
                children: [
                  if (check != null)
                    Fluent2CheckIndicator(
                      checked: check,
                      press: inert ? Fluent2Press.disabled : state,
                    ),
                  if (lead != null)
                    Fluent2RowLeading(
                      title: fluent2PlainText(title) ?? '',
                      child: lead,
                    ),
                  Expanded(
                    child: trailing == null
                        ? padded
                        : Fluent2RowLine(
                            title: padded,
                            end: valueBox == null
                                ? end!
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    spacing: t.spacing.m,
                                    children: [
                                      valueBox,
                                      Flexible(child: end!),
                                    ],
                                  ),
                            gap: t.spacing.m,
                          ),
                  ),
                  if (trailing == null) ?valueBox,
                  // The chevron's ink stops 5 px inside its 16 px box: the
                  // box hangs that far past the row's end, so the ink ends on
                  // the keyline with a switch's track and a value's words.
                  if (chevron)
                    SizedBox(
                      width: Fluent2IconSize.i16 - _chevronBlank,
                      height: Fluent2IconSize.i16,
                      child: OverflowBox(
                        alignment: AlignmentDirectional.centerStart,
                        maxWidth: Fluent2IconSize.i16,
                        child: Icon(
                          Fluent2Icons.chevronRight16,
                          size: Fluent2IconSize.i16,
                          color: inert ? t.textDisabled : t.textTertiary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        return pill
            ? fluent2ChosenRow(
                row: box,
                chosen: true,
                colors: t.colors,
                press: state,
                ink: inert
                    ? Fluent2WinColors.of(t).accentFillColorDisabled
                    : Fluent2WinAccent.of(t).fill,
              )
            : box;
      });
    }

    final spoken =
        semanticLabel ??
        [
          ?fluent2PlainText(title),
          if (subtitle != null) ?fluent2PlainText(subtitle),
        ].join(', ');
    final still = enabled ? Fluent2Press.rest : Fluent2Press.disabled;
    // The state goes on the node that speaks, as a check box's does: on a
    // container round it, a reader heard an empty "checked" and then the row.
    Widget row(WidgetStatesController? states) => !speaks
        ? Semantics(
            container: true,
            selected: selected ? true : null,
            child: face(still),
          )
        : Semantics(
            container: true,
            child: Fluent2Pressable(
              focusNode: focusNode,
              autofocus: autofocus,
              onPressed: press,
              onLongPress: onLongPress,
              semanticLabel: spoken,
              value: fluent2PlainText(value),
              checked: check,
              selected: check == null && selected ? true : null,
              excludeChild: false,
              // The row stands the tap floor itself (minHeightOf), so it
              // takes no tap target.
              padded: false,
              // A control at its end (a share button) keeps its own node, a
              // screen reader reaching it apart from the row; the row's
              // words still name the row.
              mergeSemantics: trailing == null,
              radius: 0,
              statesController: states,
              builder: (context, states) => face(states.press),
            ),
          );
    if (control == null) return row(null);
    return _ActionRow(
      row: row,
      action: control,
      ground: (states) => groundOf(speaks ? states.press : still),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('subtitle', subtitle, defaultValue: null))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(fluent2WidgetProperty('value', value, defaultValue: null))
      ..add(FlagProperty('chevron', value: chevron, ifTrue: 'chevron'))
      ..add(fluent2WidgetProperty('action', action, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onTap', onTap))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// A row and the control after its end on the row's one ground: the control
// stands beside the row's press and its node, never inside them, and the
// row's fill (selected, hovered, pressed) runs under it to the row's end.
class _ActionRow extends StatefulWidget {
  const _ActionRow({
    required this.row,
    required this.action,
    required this.ground,
  });

  final Widget Function(WidgetStatesController states) row;
  final Widget action;
  final Color Function(Set<WidgetState> states) ground;

  @override
  State<_ActionRow> createState() => _ActionRowState();
}

class _ActionRowState extends State<_ActionRow> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _states,
    builder: (context, _) =>
        fluent2EasedInks([widget.ground(_states.value)], (context, inks) {
          final [ground] = inks;
          return ColoredBox(
            color: ground,
            child: Row(
              children: [
                Expanded(child: widget.row(_states)),
                widget.action,
                const SizedBox(width: Fluent2Spacing.s),
              ],
            ),
          );
        }),
  );
}

/// Fluent 2's list as a grouped list: its rows ([Fluent2ListItem]s) on a
/// card's surface (`neutralBackground1` at the medium corner, raised by
/// `shadow4`) with a hairline between each pair, under an optional [title]
/// (a [Fluent2SectionHeader] with its [action]) and over a quiet [footer]
/// line. [asCard] false lays the rows on the bare ground with the hairlines
/// alone. Read as its title's heading over the rows.
///
/// ```dart
/// Fluent2ListGroup(title: Text('Recent files'), children: [Fluent2ListItem(icon: Fluent2Icon(Fluent2Icons.document), title: Text('Q3 plan.docx'), onTap: open), Fluent2ListItem(icon: Fluent2Icon(Fluent2Icons.documentText), title: Text('Brand guidelines.pdf'), onTap: open)])
/// ```
class Fluent2ListGroup extends StatelessWidget {
  /// A grouped list of [children].
  const Fluent2ListGroup({
    required this.children,
    this.title,
    this.aside,
    this.action,
    this.footer,
    this.asCard = true,
    this.dividers = true,
    this.style,
    super.key,
  });

  /// The rows.
  final List<Widget> children;

  /// The group's head.
  final Widget? title;

  /// A count or a note at the head's end.
  final Widget? aside;

  /// The head's act (a [Fluent2SectionHeader.action]).
  final Widget? action;

  /// The quiet line under the group.
  final Widget? footer;

  /// Whether the rows stand on a card (true) or on the bare ground.
  final bool asCard;

  /// Whether a hairline stands between each pair of rows.
  final bool dividers;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.listGroup]): a plate, rim, outline, padding and
  /// least size round the whole part, and the ink of the words and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.listGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final title = this.title;
    final footer = this.footer;
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in children.indexed) ...[
          if (i > 0 && dividers)
            SizedBox(
              height: t.strokes.thin,
              child: ColoredBox(color: fluent2Step(t, t.colors.neutralStroke2)),
            ),
          row,
        ],
      ],
    );
    // The list's card is a card: the card theme styles it. On Windows,
    // WinUI's card ([fluent2WinCardFill]): its fill in its stroke, no shadow.
    final look = Fluent2StyleOf([t.cardTheme], const {});
    final windows = fluent2OnWindows(t);
    final edge =
        look.edge ??
        (windows ? Fluent2WinColors.of(t).cardStrokeColorDefault : null);
    final body = asCard
        ? Fluent2Plate(
            fill:
                look.fill ??
                (windows
                    ? fluent2WinCardFill(t, Fluent2Press.rest)
                    : t.colors.neutralBackground1),
            side:
                look.side ??
                (edge == null
                    ? BorderSide.none
                    : BorderSide(color: edge, width: t.strokes.thin)),
            radius: BorderRadius.circular(t.radiusMedium),
            shape: look.outline(t, RawCorner.small),
            shadows: windows
                ? const []
                : fluent2Shadows(look, t.shadows.shadow4),
            clip: true,
            // The rows share the card's keylines (the keyline check).
            child: RawKeylineRegion(
              label: fluent2PlainText(title) ?? 'List',
              child: rows,
            ),
          )
        : RawKeylineRegion(
            label: fluent2PlainText(title) ?? 'List',
            child: rows,
          );
    // The section header reads the title as a heading over the rows; a
    // label here as well would say it twice.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Fluent2SectionHeader(title, aside: aside, action: action),
          body,
          if (footer != null)
            Padding(
              padding: EdgeInsets.only(top: t.spacing.s),
              child: fluent2Words(footer, style: t.caption1.c(t.textTertiary)),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(fluent2WidgetProperty('aside', aside, defaultValue: null))
      ..add(fluent2WidgetProperty('footer', footer, defaultValue: null))
      ..add(FlagProperty('asCard', value: asCard, ifFalse: 'asCard: false'))
      ..add(
        FlagProperty('dividers', value: dividers, ifFalse: 'dividers: false'),
      );
  }
}

/// A section's title as Fluent 2 sets one: [title] in subtitle2 with a
/// quiet [aside] (a count) after it, and at its end the section's one
/// [action] (a [Fluent2SectionHeader.link], See all), 8 over what it heads.
/// Read as a heading.
///
/// ```dart
/// Fluent2SectionHeader(Text('Meetings today'), aside: Text('3'), action: Fluent2SectionHeader.link('See all', onPressed: openCalendar))
/// ```
class Fluent2SectionHeader extends StatelessWidget {
  /// A section header reading [title].
  const Fluent2SectionHeader(
    this.title, {
    this.aside,
    this.action,
    this.style,
    super.key,
  });

  /// The header's words.
  final Widget title;

  /// A count or a note after the title.
  final Widget? aside;

  /// What stands at the end: a [link], a small button.
  final Widget? action;

  /// The header's act as Fluent's Link: [label] in body1 and the link ink,
  /// underlined under the pointer, its tap target the floor (40 under a
  /// finger, 24 under a pointer).
  static Widget link(String label, {required VoidCallback? onPressed}) =>
      _HeaderLink(label, onTap: onPressed);

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.listGroup]): a plate, rim, outline, padding and
  /// least size round the whole part, and the ink of the words and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.listGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final aside = this.aside;
    final action = this.action;
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacing.s),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          spacing: t.spacing.s,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: switch ((
                  fluent2PlainText(title),
                  aside == null ? '' : fluent2PlainText(aside),
                )) {
                  (final words?, final note?) => Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: words),
                        if (note.isNotEmpty)
                          // The aside breaks from the title as a whole, never
                          // inside itself ("3 meetings" runs on together).
                          TextSpan(
                            text: '  ${note.replaceAll(' ', '\u00a0')}',
                            style: t.body1.c(t.textTertiary),
                          ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.subtitle2,
                  ),
                  // An app's own widgets: the title, then the aside.
                  _ => Wrap(
                    spacing: t.spacing.s,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      fluent2Words(
                        title,
                        style: t.subtitle2,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (aside case final aside?)
                        fluent2Words(aside, style: t.body1.c(t.textTertiary)),
                    ],
                  ),
                },
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('aside', aside, defaultValue: null));
  }
}

class _HeaderLink extends StatelessWidget {
  const _HeaderLink(this.label, {required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return RawTapTargetPadding(
      minSize: Fluent2Layout.tapFloorOf(context),
      child: Fluent2Pressable(
        onPressed: onTap,
        semanticLabel: label,
        role: Fluent2PressRole.link,
        radius: t.radiusSmall,
        builder: (context, states) {
          final press = states.press;
          final ink = press.pick(
            t.colors.brandForegroundLink,
            t.colors.brandForegroundLinkHover,
            t.colors.brandForegroundLinkPressed,
            t.textDisabled,
          );
          return fluent2EasedInks([ink], (context, inks) {
            final [ink] = inks;
            return Text(
              label,
              maxLines: 1,
              style: t.body1
                  .c(ink)
                  .copyWith(
                    decoration: press == Fluent2Press.hover
                        ? TextDecoration.underline
                        : null,
                    decorationColor: ink,
                  ),
            );
          });
        },
      ),
    );
  }
}
