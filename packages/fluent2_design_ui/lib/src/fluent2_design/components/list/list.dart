import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/relief.dart';
import '../../parts/mobile.dart';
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
import '../../parts/subtle.dart';

/// The empty space beside the arrow in its icon.
const double _chevronBlank = 5;

/// A row in a list, such as a file, a message or a setting.
///
/// With [onTap] the row can be pressed. With [checked] it has a check box and a press calls [onChanged] instead.
///
/// ```dart
/// Fluent2ListItem(icon: Fluent2Icon(Fluent2Icons.document), title: Text('Q3 plan.docx'), subtitle: Text('Kai Tanaka edited 2h ago'), chevron: true, onTap: open)
/// ```
class Fluent2ListItem extends StatelessWidget {
  /// A row with [title].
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

  /// Its style, over [Fluent2ThemeData.listItemTheme].
  ///
  /// `foreground` and `textStyle` are for the title. Doesn't use `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `tapTargetSize`. Also uses `overlay`.
  final Fluent2Style? style;

  /// The title.
  final Widget title;

  /// A smaller line under the title.
  final Widget? subtitle;

  /// Shown at the start, such as an avatar.
  final Widget? leading;

  /// An icon at the start; not used with a [leading].
  final Widget? icon;

  /// A short grey text at the end, before [trailing], such as "12 MB".
  final Widget? value;

  /// Shown at the end, such as a tag or a switch.
  final Widget? trailing;

  /// Whether there is an arrow at the end, for a row that opens a page.
  final bool chevron;

  /// A button at the end that is pressed on its own, such as one for a menu.
  ///
  /// ```dart
  /// Fluent2ListItem(title: Text('Q3 plan.docx'), selected: true, onTap: open, action: Fluent2IconButton(Fluent2Icon(Fluent2Icons.moreHorizontal), semanticLabel: 'More options', onPressed: openMenu))
  /// ```
  final Widget? action;

  /// Called when the row is pressed; not used with [checked].
  final VoidCallback? onTap;

  /// Called on a long press. Needs an [onTap] or [checked].
  final VoidCallback? onLongPress;

  /// Whether it is the row whose content the page shows.
  final bool selected;

  /// Whether the row is checked; null shows no check box.
  final bool? checked;

  /// Called with the new value of [checked] when the row is pressed; null disables a row that has one.
  final ValueChanged<bool>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; when null, the title and the subtitle.
  final String? semanticLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// The least height of a row in [context]: 40, and 48 on a phone, or the minimum tap target when that is larger.
  static double minHeightOf(BuildContext context) => Fluent2Layout.rowOf(
    context,
    fluent2OnMobile(context.fluent2Theme) ? 48 : 40,
  );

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
    // TableViewCellTokenSet.swift and ListItemTokens.kt: 16 at the sides, the
    // icon 24, 16 before the words on iOS and 12 on Android.
    final phone = fluent2OnMobile(t);
    final side = wide && !phone ? t.spacing.m : t.spacing.l;
    final gap = phone
        ? Fluent2Mobile.pick(t, t.spacing.l, t.spacing.m)
        : t.spacing.m;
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
          ? fluent2SubtleStep(t, t.colors.subtleBackgroundSelected)
          : state.pick(
              t.colors.subtleBackground,
              fluent2SubtleStep(t, t.colors.subtleBackgroundHover),
              fluent2SubtleStep(t, t.colors.subtleBackgroundPressed),
            );
      final fill = look.backgroundColor ?? own;
      final wash = look.overlayColor?.resolve(look.states);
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
      // A chosen row keeps its fill under the pointer, and its words theirs.
      final step = inert
          ? Fluent2Press.disabled
          : selected
          ? Fluent2Press.rest
          : state;
      final ink =
          look.foregroundColor ??
          fluent2RowInk(t.colors, step, chosen: selected);
      final quiet = fluent2RowQuietInk(t.colors, step, chosen: selected);
      final glyph = quiet;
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
      final head = fluent2Text(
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
            fluent2Text(
              subtitle,
              maxLines: subtitleLines,
              overflow: subtitleLines == null
                  ? TextOverflow.clip
                  : TextOverflow.ellipsis,
              style: t.caption1.c(quiet),
            ),
          if (under != null) fluent2Text(under, style: t.body1.c(quiet)),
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
                        (wide && !phone
                            ? Fluent2IconSize.i20
                            : Fluent2IconSize.i24),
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
                  fluent2Text(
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
      return fluent2EasedColors([ground], (context, inks) {
        final [ground] = inks;
        // The density moves the desktop row; a phone's row keeps the floor.
        final single = subtitle == null && under == null;
        final own = phone && !single
            ? Fluent2Layout.rowOf(context, Fluent2Mobile.pick(t, 64, 68))
            : minHeightOf(context);
        final least =
            look.minimumSize?.height ??
            (wide ? t.density.height(own, least: 24) : own);
        final room =
            look.padding(Directionality.of(context)) ??
            t.density.padding(
              EdgeInsets.symmetric(
                horizontal: side,
                vertical: !phone
                    ? t.spacing.s
                    : single
                    ? 11
                    : t.spacing.m,
              ),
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
                spacing: gap,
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
                color: inert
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
        fluent2EasedColors([widget.ground(_states.value)], (context, inks) {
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

/// Rows on one card with lines between them, and an optional title above and text below.
///
/// ```dart
/// Fluent2ListGroup(title: Text('Recent files'), children: [Fluent2ListItem(icon: Fluent2Icon(Fluent2Icons.document), title: Text('Q3 plan.docx'), onTap: open), Fluent2ListItem(icon: Fluent2Icon(Fluent2Icons.documentText), title: Text('Brand guidelines.pdf'), onTap: open)])
/// ```
class Fluent2ListGroup extends StatelessWidget {
  /// A group with [children].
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

  /// The rows, in order.
  final List<Widget> children;

  /// The title above the rows.
  final Widget? title;

  /// A count or a short note after the title.
  final Widget? aside;

  /// A button or a link at the end of the title, such as [Fluent2SectionHeader.link].
  final Widget? action;

  /// A small text below the rows.
  final Widget? footer;

  /// Whether the rows are on a card.
  final bool asCard;

  /// Whether there are lines between the rows.
  final bool dividers;

  /// Its style, over [Fluent2ComponentThemes.listGroup], around the whole component; see [Fluent2Styled].
  ///
  /// Also uses `depth` and `shadows`.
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
    final phone = fluent2OnMobile(t);
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in children.indexed) ...[
          if (i > 0 && dividers)
            SizedBox(
              // SeparatorTokenSet.swift: .5; Android's Divider.kt: 1.
              height: phone ? Fluent2Mobile.pick(t, .5, 1) : t.strokes.thin,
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
        look.sideColor ??
        (windows ? Fluent2WinColors.of(t).cardStrokeColorDefault : null);
    final body = asCard
        ? Fluent2Plate(
            fill:
                look.backgroundColor ??
                (windows
                    ? fluent2WinCardFill(t, Fluent2Press.rest)
                    : t.colors.neutralBackground1),
            side:
                look.side ??
                (edge == null
                    ? BorderSide.none
                    : BorderSide(color: edge, width: t.strokes.thin)),
            radius: BorderRadius.circular(
              phone ? Fluent2Mobile.sheetRadius(t) : t.radiusMedium,
            ),
            shape: look.outline(
              t,
              phone ? Fluent2Mobile.sheetCorner(t) : RawCorner.small,
            ),
            shadows: windows
                ? const []
                : fluent2Shadows(look, t.shadows.shadow4),
            clip: true,
            // The rows share the card's keylines (the keyline check).
            child: rows,
          )
        : rows;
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
              child: fluent2Text(footer, style: t.caption1.c(t.textTertiary)),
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

/// The heading of a section, with an optional count and a link at the end.
///
/// ```dart
/// Fluent2SectionHeader(Text('Meetings today'), aside: Text('3'), action: Fluent2SectionHeader.link('See all', onPressed: openCalendar))
/// ```
class Fluent2SectionHeader extends StatelessWidget {
  /// A heading with [title].
  const Fluent2SectionHeader(
    this.title, {
    this.aside,
    this.action,
    this.style,
    super.key,
  });

  /// The text.
  final Widget title;

  /// A count or a short note after the text.
  final Widget? aside;

  /// Shown at the end, such as a [link] or a small button.
  final Widget? action;

  /// A link for [action], such as "See all"; a null [onPressed] disables it.
  static Widget link(String label, {required VoidCallback? onPressed}) =>
      _HeaderLink(label, onTap: onPressed);

  /// Its style, over [Fluent2ComponentThemes.listGroup], around the whole component; see [Fluent2Styled].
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
    return fluent2InContents(
      title,
      Padding(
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
                        fluent2Text(
                          title,
                          style: t.subtitle2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (aside case final aside?)
                          fluent2Text(aside, style: t.body1.c(t.textTertiary)),
                      ],
                    ),
                  },
                ),
              ),
              ?action,
            ],
          ),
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
      minSize: Fluent2Layout.minTapTargetOf(context),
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
          return fluent2EasedColors([ink], (context, inks) {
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
