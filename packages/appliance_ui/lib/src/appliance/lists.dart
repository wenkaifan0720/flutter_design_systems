/// Panels and lists: [AppliancePanel], [ApplianceSectionHeader],
/// [ApplianceListGroup], [ApplianceListTile] and [ApplianceDivider].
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

/// A panel, as a card in other design systems: content stands on it, not on the
/// page's background. With [onTap] the whole panel can be pressed.
///
/// ```dart
/// AppliancePanel(child: Text('Free delivery over £40', style: context.applianceTheme.textTheme.body))
/// ```
class AppliancePanel extends StatelessWidget {
  /// A panel with [child].
  const AppliancePanel({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.semanticLabel,
    this.clip = false,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The space round [child]; null uses 16 on all sides.
  final EdgeInsetsGeometry? padding;

  /// Called when the panel is pressed; null for a panel that can't be pressed.
  final VoidCallback? onTap;

  /// The name for a screen reader, when the panel can be pressed.
  final String? semanticLabel;

  /// Whether [child] is cut off at the round corners, as for a picture.
  final bool clip;

  /// Its style, over [ApplianceThemeData.panelStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ApplianceStyle? style;

  /// The space round the content by default.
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

/// A small heading in capitals over a group of rows or controls. A screen
/// reader reads it as a heading.
///
/// ```dart
/// const ApplianceSectionHeader(Text('Delivery'))
/// ```
class ApplianceSectionHeader extends StatelessWidget {
  /// A heading with [text].
  const ApplianceSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.style,
  });

  /// The heading: a [Text], shown in capitals, or any widget.
  final Widget text;

  /// A widget at the end, as a "See all" button.
  final Widget? trailing;

  /// Its style, over [ApplianceThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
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
    final header = layered.constrain(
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
    // For the contents of a page.
    final name = applianceTextOf(text);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('text', text));
  }
}

/// Rows on one panel, with a line between them, a [header] above and a [footer]
/// below.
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

  /// The rows, as [ApplianceListTile]s.
  final List<Widget> children;

  /// The heading above the panel, as in an [ApplianceSectionHeader].
  final Widget? header;

  /// A widget at the end of the heading.
  final Widget? headerTrailing;

  /// A note below the panel: a [Text] or any widget.
  final Widget? footer;

  /// The style of the panel, over [ApplianceThemeData.panelStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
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

/// A thin line between rows.
///
/// ```dart
/// const ApplianceDivider(indent: 16)
/// ```
class ApplianceDivider extends StatelessWidget {
  /// A line.
  const ApplianceDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.vertical = false,
    this.style,
  });

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// Whether the line is vertical.
  final bool vertical;

  /// Its style, over [ApplianceThemeData.listTileStyle].
  ///
  /// Uses only `foregroundColor`, for the line, and `padding`.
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
        ? LimitedBox(
            maxHeight: 0,
            child: SizedBox(
              width: 1,
              height: double.infinity,
              child: ColoredBox(color: color),
            ),
          )
        : LimitedBox(
            maxWidth: 0,
            child: SizedBox(
              width: double.infinity,
              height: 1,
              child: ColoredBox(color: color),
            ),
          );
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

/// [child], the content of a row, over [under], the button that fills the row.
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

/// Holds the states of the button under a row's content, so that the row can
/// show them.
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

/// A row of an [ApplianceListGroup]: a [title] with a [subtitle], a [leading]
/// widget and a value or a control at the end ([trailing]).
///
/// With [onTap] the whole row can be pressed, and an arrow shows at its end
/// when there is no [trailing]. With [selected] it stays down, as the current
/// one in a list. A control in [trailing] can be pressed on its own.
///
/// ```dart
/// ApplianceListTile(leading: const Icon(LucideIcons.bell), title: const Text('Order updates'), subtitle: const Text('When an order ships and arrives'), trailing: ApplianceSwitch(value: on, onChanged: (v) => setState(() => on = v), semanticLabel: 'Order updates'))
/// ```
class ApplianceListTile extends StatelessWidget {
  /// A row with [title].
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
    this.focusNode,
    this.style,
  });

  /// The title: a [Text] or any widget. With another widget, give a row that
  /// can be pressed a [semanticLabel].
  final Widget title;

  /// A second line under the title.
  final Widget? subtitle;

  /// A widget at the start: an icon or an [ApplianceAvatar].
  final Widget? leading;

  /// A widget at the end: a [Text] for a value, an [ApplianceTag], or a
  /// control, as an [ApplianceSwitch].
  final Widget? trailing;

  /// Called when the row is pressed; null for a row that can't be pressed.
  final VoidCallback? onTap;

  /// Whether the row is the current one, which stays down.
  final bool selected;

  /// Whether an arrow shows at the end; null shows it when the row has an
  /// [onTap] and no [trailing].
  final bool? showChevron;

  /// Whether the action destroys something; the row is then in the danger
  /// colour.
  final bool isDestructiveAction;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader, in place of the text.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [ApplianceThemeData.listTileStyle].
  ///
  /// Also uses `iconSize`.
  final ApplianceStyle? style;

  /// The space between a pressed row and the edges of the panel.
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
      return RawValueSemantics(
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
            focusNode: focusNode,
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
      focusNode: focusNode,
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

/// Draws the arrow at the end of a row. In a right-to-left language, turn it
/// round.
class ApplianceChevronPainter extends CustomPainter {
  /// An arrow in [color].
  const ApplianceChevronPainter(this.color);

  /// The colour.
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
