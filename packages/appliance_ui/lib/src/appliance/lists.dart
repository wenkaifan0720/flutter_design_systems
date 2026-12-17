/// Appliance's panels and lists: [AppliancePanel] (a faceplate seated in the
/// housing, the look's card), [ApplianceSectionHeader] (a caps legend
/// printed over a group), [ApplianceListGroup] (rows on one faceplate,
/// split by hairline seams), [ApplianceListTile] and [ApplianceDivider].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'display.dart' show ApplianceAvatar, ApplianceTag;
import 'material.dart';
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/slot.dart';
import 'theme.dart';

Color _none(Color c) => c.withValues(alpha: 0);

/// A card: the panel that rows and controls stand on.
///
/// A faceplate: a smooth plastic panel seated flush in the grained housing
/// at a parting line, its top edge catching the light. The look's card:
/// content always stands on one, never on the housing.
///
/// With [onTap] the whole plate is pressable (a product, an order): a press
/// sinks it a touch into its seat, and the keyboard's bezel runs round it.
/// [clip] clips [child] to the plate's corners (a picture at its top).
///
/// Reads [style]'s `fill`, `edge` and `padding` in its states, then
/// [ApplianceThemeData.panelStyle]'s.
///
/// ```dart
/// AppliancePanel(child: Text('Free delivery over £40', style: context.applianceTheme.textTheme.body))
/// ```
class AppliancePanel extends StatelessWidget {
  /// A faceplate holding [child].
  const AppliancePanel({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.semanticLabel,
    this.clip = false,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// The space round [child]; 16 on every side when null.
  final EdgeInsetsGeometry? padding;

  /// What a press does; null: a plate that only holds.
  final VoidCallback? onTap;

  /// What a screen reader calls a pressable plate.
  final String? semanticLabel;

  /// Whether [child] is clipped to the plate's corners.
  final bool clip;

  /// Its style, over [ApplianceThemeData.panelStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `depth` and `shadows`.
  final ApplianceStyle? style;

  /// The space a plate leaves round its content.
  static const EdgeInsets defaultPadding = EdgeInsets.all(
    ApplianceSpacing.regular,
  );

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    Widget plate(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.panelStyle], states);
      final pressed = states.contains(WidgetState.pressed);
      final face = layered.on(
        ApplianceSurfaceDecoration.plate(c, radius: theme.radiusPanel).copyWith(
          top: pressed ? Color.lerp(c.surface, c.keyDownTop, 0.5) : null,
          bottom: pressed ? Color.lerp(c.surface, c.keyDownBottom, 0.5) : null,
          lift: pressed ? -0.3 : 0,
          travel: pressed ? 0.5 : 0,
          focus: c.signal.withValues(alpha: applianceControlLight(states)),
        ),
        colors: c,
      );
      Widget inner = Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            padding ??
            defaultPadding,
        // What the plate holds is moulded into it.
        child: ApplianceGroundScope(
          ground: ApplianceGround.panel,
          child: child,
        ),
      );
      if (clip) {
        final direction = Directionality.of(context);
        final drawn = face.resolveCorners(theme, direction);
        inner = ClipRRect(
          clipper: ApplianceCornerClipper(
            drawn.borderRadius ?? drawn.radius,
            direction,
          ),
          child: inner,
        );
      }
      return AnimatedApplianceSurface(decoration: face, child: inner);
    }

    if (onTap == null) return plate(const {});
    return RawButton(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => plate(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty('pressable', value: onTap != null, ifTrue: 'pressable'),
      )
      ..add(FlagProperty('clip', value: clip, ifTrue: 'clip'));
  }
}

/// A section heading over a group of rows or controls.
///
/// A caps legend printed on the housing over a group, as a panel's
/// function is printed over its keys: 12 px, tracked, muted, its start on
/// the rows' words. [trailing] stands at its end (a text button: "See
/// all"). A screen reader hears it as a heading.
///
/// ```dart
/// const ApplianceSectionHeader(Text('Delivery'))
/// ```
class ApplianceSectionHeader extends StatelessWidget {
  /// A legend reading [text], a [Text] set in capitals.
  const ApplianceSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.style,
  });

  /// The text: a [Text] set in capitals as printed (a screen reader hears
  /// them as written), or any widget as given.
  final Widget text;

  /// What stands at its end.
  final Widget? trailing;

  /// Its style, over [ApplianceThemeData.sectionHeaderStyle]:
  /// `foreground`, `padding` and `textStyle`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final words = applianceTextOf(text);
    final legend = Semantics(
      header: true,
      label: words,
      excludeSemantics: words != null,
      child: applianceSlot(
        text,
        layered.text(
          theme.textTheme.legend.copyWith(color: layered.foregroundColor),
        ),
        (words, style) => Text(
          upperCaseFor(words, Localizations.maybeLocaleOf(context)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return layered.constrain(
      Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.only(
              start: ApplianceSpacing.regular,
              end: trailing == null ? ApplianceSpacing.regular : 0,
              top: ApplianceSpacing.small,
              bottom: ApplianceSpacing.small,
            ),
        child: trailing == null
            ? legend
            : Row(
                children: [
                  Expanded(child: legend),
                  const SizedBox(width: ApplianceSpacing.small),
                  trailing!,
                ],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('text', text));
  }
}

/// A grouped list: rows on one card, with dividers between them.
///
/// Rows on one faceplate, split by hairline seams, with a caps [header]
/// printed over the plate and a [footer] note under it. The plate clips its
/// rows to its corners, so a row a swipe slides aside
/// ([ApplianceSwipeActions]) stays inside it.
///
/// ```dart
/// ApplianceListGroup(header: const Text('Account'), children: [ApplianceListTile(title: const Text('Name'), trailing: const Text('Rosa Lind'), onTap: () {})])
/// ```
class ApplianceListGroup extends StatelessWidget {
  /// A group of [children].
  const ApplianceListGroup({
    super.key,
    required this.children,
    this.header,
    this.headerTrailing,
    this.footer,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The caps legend over the plate (an [ApplianceSectionHeader]'s words).
  final Widget? header;

  /// What stands at the legend's end.
  final Widget? headerTrailing;

  /// A note under the plate: a [Text] in Appliance's secondary print, or any
  /// widget as given.
  final Widget? footer;

  /// The plate's style, over [ApplianceThemeData.panelStyle].
  ///
  /// `iconSize` doesn't apply: its rows set their own glyphs.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header case final header?)
          ApplianceSectionHeader(header, trailing: headerTrailing),
        AppliancePanel(
          padding: EdgeInsets.zero,
          clip: true,
          style: style,
          // The rows stand concentric with the corners a style gives the
          // plate.
          child: ApplianceNest(
            fills: ApplianceNested.listRow,
            outer: applianceOuterCorners(
              theme,
              RawStyleOf([style, theme.panelStyle], const {}),
              theme.radiusPanel,
              Directionality.of(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in children.indexed) ...[
                  if (i > 0)
                    const ApplianceDivider(
                      indent: ApplianceSpacing.regular,
                      endIndent: ApplianceSpacing.regular,
                    ),
                  row,
                ],
              ],
            ),
          ),
        ),
        if (footer case final footer?)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: ApplianceSpacing.regular,
              end: ApplianceSpacing.regular,
              top: ApplianceSpacing.small,
            ),
            child: applianceSlot(
              footer,
              RawStyleOf([
                style,
                theme.panelStyle,
              ], const {}).text(theme.textTheme.secondary),
              (words, style) => Text(words, style: style),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('header', header, defaultValue: null))
      ..add(IntProperty('rows', children.length));
  }
}

/// A divider between rows.
///
/// A hairline seam between rows of one faceplate: a shaded line with a lit
/// one under it, as a moulded groove catches the light.
///
/// ```dart
/// const ApplianceDivider(indent: 16)
/// ```
class ApplianceDivider extends StatelessWidget {
  /// A seam.
  const ApplianceDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.vertical = false,
    this.style,
  });

  /// The space before it.
  final double indent;

  /// The space after it.
  final double endIndent;

  /// Whether it runs down instead of across.
  final bool vertical;

  /// Its style, over [ApplianceThemeData.listTileStyle]: foreground (the seam).
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: a seam is two
  /// hairlines across what holds it.
  ///
  /// Reads only `foreground` and `padding`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).listTileStyle,
    ], const {});
    final c = ApplianceTheme.of(context).colors;
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final dark = look.foregroundColor ?? (contrast ? c.textMuted : c.hairline);
    Widget line(Color color) => vertical
        ? SizedBox(width: 1, child: ColoredBox(color: color))
        : SizedBox(height: 1, child: ColoredBox(color: color));
    final lines = [line(dark), line(_lit(c))];
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          (vertical
              ? EdgeInsets.only(top: indent, bottom: endIndent)
              : EdgeInsetsDirectional.only(start: indent, end: endIndent)),
      child: vertical
          ? Row(mainAxisSize: MainAxisSize.min, children: lines)
          : Column(mainAxisSize: MainAxisSize.min, children: lines),
    );
  }

  Color _lit(ApplianceColors c) => c.brightness == Brightness.light
      ? c.seamLight.withValues(alpha: 0.7)
      : c.seamLight;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0))
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'));
  }
}

/// [child] (a row's words and controls) over [under] (the row's key),
/// which fills it; with no [under], [child] alone.
class _UnderWords extends StatelessWidget {
  const _UnderWords({required this.under, required this.child});

  final Widget? under;
  final Widget child;

  @override
  Widget build(BuildContext context) => under == null
      ? child
      : Stack(
          children: [
            Positioned.fill(child: under!),
            child,
          ],
        );
}

/// Holds the states of a row's key that lies under its text, so the surface
/// round both follows them.
class _KeyedRow extends StatefulWidget {
  const _KeyedRow({required this.builder});

  final Widget Function(BuildContext context, WidgetStatesController states)
  builder;

  @override
  State<_KeyedRow> createState() => _KeyedRowState();
}

class _KeyedRowState extends State<_KeyedRow> {
  final WidgetStatesController _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _states,
    builder: (context, _) => widget.builder(context, _states),
  );
}

/// One row of an [ApplianceListGroup]: an optional [leading] glyph, a
/// [title] and a [subtitle], and at the end a [trailing] value (a [Text],
/// printed muted as a value) or control or, when it opens something, a
/// chevron.
///
/// With [onTap] it is a key the width of the plate: a press sinks it, inset
/// from the plate's edges with its own corners, and its keyboard bezel runs
/// round that key inside the row (rows share their seams, so a bezel outside
/// would sit on a neighbour). [selected] latches it down, as the current
/// choice in a list. A [trailing] control on a key row stands inside the
/// key, latched with it, yet stays a key of its own: a press on it, and a
/// screen reader's, reaches it rather than the row.
///
/// Reads [style]'s `fill` (in its states: pressed, selected), `foreground`,
/// `padding`, `minimumSize` (its least height), `textStyle` (the title) and
/// `iconSize`, then [ApplianceThemeData.listTileStyle]'s.
///
/// ```dart
/// ApplianceListTile(leading: const Icon(LucideIcons.bell), title: const Text('Order updates'), subtitle: const Text('When an order ships and arrives'), trailing: ApplianceSwitch(value: on, onChanged: (v) => setState(() => on = v), semanticLabel: 'Order updates'))
/// ```
class ApplianceListTile extends StatelessWidget {
  /// A row.
  const ApplianceListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.showChevron,
    this.isDestructiveAction = false,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The row's words: a [Text] in the row's print, cap-centred, or any
  /// widget as given (then give [semanticLabel] for a pressable row).
  final Widget title;

  /// A supporting line under the title.
  final Widget? subtitle;

  /// A glyph at the start, 20 px, or an [ApplianceAvatar] (40, its default,
  /// at most).
  final Widget? leading;

  /// What stands at the end: a [Text] is a value, printed muted on one line
  /// and read with the row; an [ApplianceTag] is read with the row too; any
  /// other widget is a control (a switch, a checkbox) with its own press.
  final Widget? trailing;

  /// What a press does; null: a row that only shows.
  final VoidCallback? onTap;

  /// Whether the row is latched down as the current choice.
  final bool selected;

  /// Whether a chevron says it opens something; null: when it has [onTap]
  /// and no [trailing].
  final bool? showChevron;

  /// Whether its action destroys something: printed in the danger colour.
  final bool isDestructiveAction;

  /// Whether it can be pressed.
  final bool enabled;

  /// The row's name for a screen reader, in place of its text.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.listTileStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  /// How far a pressed row's key stands in from the plate's edges.
  static const double keyInset = 4;

  // The room [leading] takes: 24 for a glyph up to 40 for an avatar, both
  // growing with the words beside it, as the glyph and the avatar do.
  static BoxConstraints _leadingSlot(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final least = scaler.scale(24);
    final most = scaler.scale(40);
    return BoxConstraints(
      minWidth: least,
      minHeight: least,
      maxWidth: most,
      maxHeight: most,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final named = semanticLabel != null;
    // A tag at the end is words, part of the row's name; anything else
    // there is a control with a press and a node of its own.
    final value = trailing is Text ? trailing : null;
    final valueWords = applianceTextOf(value);
    final control =
        trailing != null && trailing is! ApplianceTag && value == null;
    final titleWords = applianceTextOf(title);
    final subtitleWords = applianceTextOf(subtitle);
    // An avatar of the title's own name would say it twice.
    final echo = switch (leading) {
      ApplianceAvatar(:final name) => titleWords?.contains(name) ?? false,
      _ => false,
    };
    // [under]: the row's key beneath its words, when a trailing control
    // stands beside it in the same latched face (the words are its node's).
    Widget body(Set<WidgetState> states, {Widget? under}) {
      final quiet = named || under != null;
      // Over the row's key, only the control takes a press: the words and
      // glyphs let it through to the key beneath.
      Widget passive(Widget part) =>
          under == null ? part : IgnorePointer(child: part);
      final layered = RawStyleOf(
        [style, theme.listTileStyle],
        {...states, if (selected) WidgetState.selected},
      );
      final disabled = !enabled;
      final down =
          !disabled && (selected || states.contains(WidgetState.pressed));
      final ink =
          layered.foregroundColor ??
          (disabled
              ? c.textDisabled
              : isDestructiveAction
              ? c.danger
              : Color.lerp(
                  c.text,
                  c.signalText,
                  applianceControlLight(states),
                )!);
      final muted = disabled ? c.textDisabled : c.textMuted;
      final chevron = showChevron ?? (onTap != null && !control);
      // In a list group, concentric with the plate's corners.
      final face = applianceNestedDecoration(
        context,
        ApplianceNested.listRow,
        layered,
        ApplianceSurfaceDecoration(
          top: down ? c.keyDownTop : _none(c.keyDownTop),
          bottom: down ? c.keyDownBottom : _none(c.keyDownBottom),
          lift: down ? -0.6 : 0,
          travel: down ? 0.6 : 0,
          radius: BorderRadius.circular(theme.radiusPanel - keyInset),
          foreground: ink,
          // The row is printed on the plate: a lamp lights beside its words
          // while the keys are on it.
          focus: states.contains(WidgetState.focused) && !disabled
              ? c.focus
              : _none(c.focus),
        ),
        own: style,
        states: {...states, if (selected) WidgetState.selected},
        inset: keyInset,
        kind: ApplianceListTile,
      );
      final hasRoom = subtitle != null;
      return Padding(
        // Room for the bezel inside the row.
        padding: const EdgeInsets.all(keyInset),
        child: AnimatedApplianceSurface(
          decoration: face,
          child: _UnderWords(
            under: under,
            child: ConstrainedBox(
              // A style's sizes hold the row's height, the bezel's room
              // inside it.
              constraints: layered
                  .boxOf(
                    BoxConstraints(
                      minHeight:
                          layered.minimumSize?.height ?? (hasRoom ? 72 : 56),
                    ),
                  )
                  .copyWith(minWidth: 0, maxWidth: double.infinity)
                  .deflate(const EdgeInsets.symmetric(vertical: keyInset)),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: ApplianceSpacing.medium,
                      vertical: ApplianceSpacing.small,
                    ),
                // A value at the end takes its own width (up to under half the
                // row), the title the rest, so a short value leaves the title
                // the row.
                child: LayoutBuilder(
                  builder: (context, box) => Row(
                    children: [
                      if (leading != null) ...[
                        passive(
                          ExcludeSemantics(
                            excluding: under != null || echo,
                            // The glyph grows with the words beside it.
                            child: IconTheme.merge(
                              data: IconThemeData(
                                size: MediaQuery.textScalerOf(context)
                                    .scale(layered.iconSize ?? 20),
                                color: disabled ? c.textDisabled : c.textMuted,
                              ),
                              // A glyph stands in a 24 px slot; an avatar
                              // at its own size, up to the 40 it takes
                              // beside words.
                              child: ConstrainedBox(
                                constraints: _leadingSlot(context),
                                child: Center(
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  child: leading,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: ApplianceSpacing.medium),
                      ],
                      Expanded(
                        child: passive(
                          ExcludeSemantics(
                            excluding: quiet,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                applianceSlot(
                                  title,
                                  layered.text(
                                    theme.textTheme.body.copyWith(
                                      // The surface's ink, eased with its
                                      // face from state to state.
                                      color:
                                          DefaultTextStyle.of(context)
                                              .style
                                              .color ??
                                          ink,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  (words, style) => RawCapCenter(
                                    capHeightFactor: theme.capHeightFactor,
                                    child: Text(words, style: style),
                                  ),
                                ),
                                if (subtitle case final subtitle?)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: ApplianceSpacing.tight / 2,
                                    ),
                                    child: applianceSlot(
                                      subtitle,
                                      theme.textTheme.secondary.copyWith(
                                        color: muted,
                                      ),
                                      (words, style) =>
                                          Text(words, style: style),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (value != null) ...[
                        const SizedBox(width: ApplianceSpacing.medium),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth.isFinite
                                ? box.maxWidth * 0.45
                                : double.infinity,
                          ),
                          child: passive(
                            ExcludeSemantics(
                              excluding: quiet,
                              child: applianceSlot(
                                value,
                                theme.textTheme.body.copyWith(color: muted),
                                (words, style) => Text(
                                  words,
                                  textAlign: TextAlign.end,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: style,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      // The end takes its own width up to two thirds of the
                      // row, the title the rest.
                      if (trailing != null && value == null) ...[
                        const SizedBox(width: ApplianceSpacing.medium),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth.isFinite
                                ? box.maxWidth * 2 / 3
                                : double.infinity,
                          ),
                          child: control
                              ? trailing!
                              : passive(
                                  ExcludeSemantics(
                                    excluding: quiet,
                                    child: trailing!,
                                  ),
                                ),
                        ),
                      ],
                      if (chevron) ...[
                        const SizedBox(width: ApplianceSpacing.small),
                        applianceGlyph(
                          context,
                          RawGlyph.chevronEnd,
                          size: 16,
                          color: disabled ? c.textDisabled : c.textMuted,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (onTap == null) {
      return Semantics(
        container: true,
        selected: selected ? true : null,
        label: semanticLabel,
        value: named ? valueWords : null,
        child: body({if (!enabled) WidgetState.disabled}),
      );
    }
    if (control) {
      // The row's key lies under its words, the control on top: the latched
      // face takes both, the control keeps its own press and node.
      return _KeyedRow(
        builder: (context, controller) => body(
          controller.value,
          under: RawButton(
            onPressed: enabled ? onTap : null,
            statesController: controller,
            selected: selected,
            semanticSelected: selected ? true : null,
            semanticLabel:
                semanticLabel ?? [?titleWords, ?subtitleWords].join('\n'),
            semanticValue: valueWords,
            builder: (context, states, _) => const SizedBox.expand(),
          ),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      semanticValue: named ? valueWords : null,
      builder: (context, states, _) => body(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A chevron pointing to the end side, drawn with round caps: a row opens
/// something. Flip it for right-to-left text.
class ApplianceChevronPainter extends CustomPainter {
  /// A chevron in [color].
  const ApplianceChevronPainter(this.color);

  /// Its colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.35, h * 0.2)
        ..lineTo(w * 0.68, h * 0.5)
        ..lineTo(w * 0.35, h * 0.8),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(ApplianceChevronPainter old) => old.color != color;
}
