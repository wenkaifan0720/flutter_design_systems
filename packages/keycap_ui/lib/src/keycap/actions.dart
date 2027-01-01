/// Keycap's toolbar, toggle group and split button.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart' show KeycapKeyLine;
import 'cap.dart';
import 'parts/group_radio.dart';
import 'select.dart';
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawSplitAction;

/// A toolbar for controls that belong together, such as those for the format of
/// a text. Put [KeycapIconButton]s or `KeycapButton`s in it.
///
/// Tab goes to the button used last, and the next Tab leaves the toolbar. The
/// arrow keys move between the buttons. From a search field or a slider in it,
/// Tab goes on to the next control.
///
/// ```dart
/// KeycapToolbar(semanticLabel: 'Formatting', children: [KeycapIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', isSelected: bold, onPressed: toggleBold)])
/// ```
class KeycapToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const KeycapToolbar({
    super.key,
    required this.children,
    required this.semanticLabel,
    this.expand,
    this.trailing,
    this.style,
    this.overflowBuilder,
  });

  /// The controls, in order.
  final List<Widget> children;

  /// Builds a button for the controls that don't fit, such as a [KeycapMenu],
  /// from the indexes of the hidden [children]. Null lets the toolbar scroll.
  /// It has no effect if the controls share the width ([expand]) or with a
  /// [trailing] widget.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// The name for a screen reader, such as "Text formatting".
  final String semanticLabel;

  /// Whether the controls share the width of the toolbar; null does this in a
  /// window under 600 wide.
  final bool? expand;

  /// A widget at the end, such as a number of words. It doesn't show if the
  /// controls share the width.
  final Widget? trailing;

  /// The style; it overrides [KeycapThemeData.toolbarStyle]. `backgroundColor`
  /// gives the toolbar a surface, which it doesn't have by default, and
  /// `padding` is the space round the buttons.
  ///
  /// Doesn't use `foregroundColor`, `sideColor`, `overlayColor`, `textStyle`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.toolbarStyle], const {});
    final wide = expand ?? MediaQuery.widthOf(context) < 600;
    final plate = layered.backgroundColor;
    final pad = layered.padding(Directionality.of(context));
    final loose = !wide && trailing == null;
    final overflow = overflowBuilder;
    Widget row = loose && overflow != null
        ? RawToolbarOverflow(
            spacing: KeycapMetrics.keyGap,
            overflowBuilder: overflow,
            children: children,
          )
        : Row(
            mainAxisSize: wide || trailing != null
                ? MainAxisSize.max
                : MainAxisSize.min,
            children: [
              for (final (i, k) in children.indexed) ...[
                if (i > 0) const SizedBox(width: KeycapMetrics.keyGap),
                wide ? Expanded(child: k) : k,
              ],
              if (!wide && trailing != null) ...[const Spacer(), trailing!],
            ],
          );
    if (loose && overflow == null) {
      // Keys wider than the row scroll along it; only the row's ends clip,
      // so a key's walls and its focus ring stand whole above and below.
      row = ClipRect(
        clipper: const _RowEnds(),
        // No scrollbar over the keys, as over a strip of tabs.
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: row,
          ),
        ),
      );
    }
    if (pad != null) row = Padding(padding: pad, child: row);
    final edge = layered.side;
    if (keycapShaped(layered) || edge != null) {
      // A plate the style outlines: its shape, else its radius or corners
      // in the theme's corner style, its edge in [RawStyle.side].
      final radius =
          layered.borderRadius ??
          BorderRadius.circular(theme.radius(RawCorner.medium));
      final steps = layered.corners;
      final outline =
          layered.shape ??
          (steps != null
              ? theme.shapeScheme.corners.borderOf(
                  steps.over(const RawCorners.all(RawCorner.medium)),
                )
              : theme.shapeFor(radius)) ??
          RoundedRectangleBorder(borderRadius: radius);
      row = DecoratedBox(
        decoration: ShapeDecoration(
          color: plate,
          shape: outline.copyWith(side: edge ?? BorderSide.none),
        ),
        child: row,
      );
    } else if (plate != null) {
      row = DecoratedBox(
        decoration: BoxDecoration(
          color: plate,
          borderRadius: BorderRadius.circular(theme.radius(RawCorner.medium)),
        ),
        child: row,
      );
    }
    row = keycapSized(layered, row);
    return RawToolbar(semanticLabel: semanticLabel, child: row);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('keys', children.length))
      ..add(
        ObjectFlagProperty<RawToolbarOverflowBuilder>.has(
          'overflowBuilder',
          overflowBuilder,
        ),
      );
  }
}

// Clips a scrolling row at its two ends only, the backlight's reach past
// them.
class _RowEnds extends CustomClipper<Rect> {
  const _RowEnds();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-8, -size.height, size.width + 8, size.height * 2);

  @override
  bool shouldReclip(_RowEnds oldClipper) => false;
}

/// An option of a [KeycapToggleGroup], with an icon, a label or both.
///
/// ```dart
/// const KeycapToggleOption(value: 'bold', icon: Icon(LucideIcons.bold), semanticLabel: 'Bold')
/// ```
@immutable
class KeycapToggleOption<T> {
  /// An option for [value].
  const KeycapToggleOption({
    required this.value,
    this.icon,
    this.label,
    this.semanticLabel,
    this.enabled = true,
  }) : assert(icon != null || label != null);

  /// The value it stands for.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// The label.
  final Widget? label;

  /// The name for a screen reader; null uses [label]. An option with only an
  /// icon needs it.
  final String? semanticLabel;

  /// Whether it can be used.
  final bool enabled;
}

/// Buttons that can be switched on, several at once or, with
/// [multiSelectionEnabled] false, only one. The arrow keys move between them.
///
/// ```dart
/// KeycapToggleGroup<String>(options: const [KeycapToggleOption(value: 'bold', icon: Icon(LucideIcons.bold), semanticLabel: 'Bold')], selected: on, onSelectionChanged: setOn)
/// ```
class KeycapToggleGroup<T> extends StatelessWidget {
  /// A group with [options], of which [selected] are on.
  const KeycapToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<KeycapToggleOption<T>> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the new values after a press; null disables all.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on at once.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.toggleStyle]. It is for the
  /// options.
  ///
  /// Also uses `iconSize`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final backlit = !MediaQuery.highContrastOf(context);
    KeycapToggleOption<T> of(T v) => options.firstWhere((o) => o.value == v);
    String labelOf(T v) =>
        of(v).semanticLabel ?? keycapTextOf(of(v).label) ?? '$v';
    // Side by side while the row holds them; large text moves the rest to the
    // next line.
    Widget layout(BuildContext context, List<Widget> keys) => Wrap(
      spacing: KeycapMetrics.keyGap,
      runSpacing: KeycapMetrics.keyGap,
      children: keys,
    );
    Widget keyFor(BuildContext context, T v, Set<WidgetState> states) {
      final o = of(v);
      final latched = states.contains(WidgetState.selected);
      final layered = RawStyleOf([style, theme.toggleStyle], states);
      final strength = keycapStrengthOf(theme, layered);
      final own = KeycapMetrics.grown(
        context,
        layered.minimumSize?.height ?? keycapHeight(theme, strength),
        theme.textTheme.label,
      );
      final key = keycapControlSize(layered, Size(own, own));
      final side = key.height;
      var face = keycapKeyDecoration(
        theme,
        KeycapKind.alpha,
        states,
        latched: latched,
        backlit: backlit,
        strength: strength,
        ground: KeycapGroundScope.of(context),
      );
      face = layered.on(face, theme.shapeScheme.corners);
      final icon = o.icon;
      final glyph = icon == null
          ? null
          : IconTheme.merge(
              data: IconThemeData(
                size: layered.iconSize ?? 20,
                color: face.legend,
              ),
              child: icon,
            );
      final words = o.label == null
          ? null
          : RawCapCenter(
              child: keycapText(
                o.label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.label
                    .merge(layered.textStyle)
                    .copyWith(
                      color: face.legend,
                      fontWeight: latched ? FontWeight.w600 : FontWeight.w500,
                    ),
              ),
            );
      return RawTapTargetPadding(
        minSize: layered.tapTargetSize,
        child: ConstrainedBox(
          constraints: keycapConstraints(layered, minWidth: key.width),
          child: SizedBox(
            height: side,
            child: AnimatedKeycapCap(
              motion: layered.motion,
              decoration: face,
              walls: keycapWalls(theme, theme.controlHeight, strength),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    (words == null
                        ? EdgeInsets.zero
                        : keycapLegendPadding(
                            theme,
                            KeycapSpacing.regular,
                            strength,
                          )),
                child: words == null
                    ? Center(widthFactor: 1, child: glyph)
                    : keycapLegendPlaced(
                        theme,
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (glyph != null) ...[
                              glyph,
                              const SizedBox(width: KeycapSpacing.small),
                            ],
                            Flexible(child: words),
                          ],
                        ),
                        strength,
                      ),
              ),
            ),
          ),
        ),
      );
    }

    final values = [for (final o in options) o.value];
    if (multiSelectionEnabled) {
      return RawSegmentedButton<T>(
        options: values,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: true,
        emptySelectionAllowed: emptySelectionAllowed,
        isEnabled: (v) => of(v).enabled,
        labelOf: labelOf,
        semanticLabel: semanticLabel,
        minimumSize: Size.zero,
        layoutBuilder: layout,
        itemBuilder: keyFor,
      );
    }
    // One at a time: the keys are radios of one group, as Flutter's
    // RadioGroup makes them (one Tab stop, the arrows choose).
    final change = onSelectionChanged;
    final down = selected.isEmpty ? null : selected.first;
    return KeycapGroupRadios<T>(
      value: down,
      onChanged: (v) {
        if (v != null) {
          change?.call({v});
        } else if (emptySelectionAllowed) {
          change?.call(<T>{});
        }
      },
      semanticLabel: semanticLabel,
      child: Builder(
        builder: (context) => layout(context, [
          for (final v in values)
            KeycapGroupRadio<T>(
              key: ObjectKey(v),
              value: v,
              enabled: change != null && of(v).enabled,
              // The key that is down lets up when the group may be left
              // empty.
              toggleable: emptySelectionAllowed,
              label: labelOf(v),
              builder: (context, states) => keyFor(context, v, states),
            ),
        ]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(IntProperty('options', options.length))
      ..add(
        FlagProperty(
          'enabled',
          value: onSelectionChanged != null,
          ifFalse: 'disabled',
        ),
      );
  }
}

/// A button for an action, and a narrow one beside it that opens a menu with
/// related [actions]. With [accent] both are in the accent colour, for the main
/// action of a screen.
///
/// ```dart
/// KeycapSplitButton(label: const Text('Export'), onPressed: export, actions: [RawSplitAction(label: 'Export as PDF', onPressed: exportPdf)])
/// ```
class KeycapSplitButton extends StatelessWidget {
  /// A button with [label] and a menu with [actions].
  const KeycapSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.semanticLabel,
    this.accent = false,
    this.style,
  });

  /// The label of the first button.
  final Widget label;

  /// The name of the first button for a screen reader; null uses the text of
  /// [label].
  final String? semanticLabel;

  /// Called when the first button is pressed; null disables it, but not the
  /// menu.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<RawSplitAction> actions;

  /// The name of the menu's button for a screen reader; null says "More
  /// options" in the user's language.
  final String? menuLabel;

  /// Whether both buttons are in the accent colour, for the main action of a
  /// screen.
  final bool accent;

  /// The style; it overrides [KeycapThemeData.buttonStyle]. With [accent] it
  /// overrides [KeycapThemeData.accentButtonStyle].
  ///
  /// Also uses `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final backlit = !MediaQuery.highContrastOf(context);
    final sized = RawStyleOf([
      style,
      accent ? theme.accentButtonStyle : theme.buttonStyle,
    ], const {});
    final strength =
        KeycapKeyLine.of(context) ?? keycapStrengthOf(theme, sized);
    final h = keycapControlSize(
      sized,
      Size(
        0,
        KeycapMetrics.grown(
          context,
          sized.minimumSize?.height ?? keycapHeight(theme, strength),
          theme.textTheme.label,
        ),
      ),
    ).height;
    final walls = keycapWalls(theme, h, strength);
    final rowHeight = theme.controlHeight - KeycapSpacing.tight;
    return RawSplitButton(
      closeMotion: keycapListCloses(context),
      label: semanticLabel ?? keycapTextOf(label) ?? '',
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size(h, h),
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.end,
        matchAnchorWidth: false,
      ),
      layoutBuilder: (context, main, menu) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          main,
          const SizedBox(width: KeycapMetrics.keyGap),
          menu,
        ],
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
        final isMain = part == RawSplitPart.main;
        final layered = RawStyleOf([
          style,
          accent ? theme.accentButtonStyle : theme.buttonStyle,
        ], states);
        var face = keycapKeyDecoration(
          theme,
          accent ? KeycapKind.accent : KeycapKind.alpha,
          states,
          latched: !isMain && open && !accent,
          backlit: backlit,
          strength: strength,
          ground: KeycapGroundScope.of(context),
        );
        if (!isMain && open && accent) {
          face = face.copyWith(travel: keycapLatchTravel);
        }
        face = layered.on(face, theme.shapeScheme.corners);
        final box = SizedBox(
          height: h,
          width: isMain ? null : h - KeycapSpacing.small,
          child: AnimatedKeycapCap(
            motion: layered.motion,
            decoration: face,
            walls: walls,
            child: isMain
                ? Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        keycapLegendPadding(
                          theme,
                          18 + theme.density.paddingDelta,
                          strength,
                        ),
                    child: Align(
                      alignment: keycapLegendAlignment(theme, strength),
                      widthFactor: 1,
                      child: RawCapCenter(
                        child: keycapText(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.label
                              .merge(layered.textStyle)
                              .copyWith(color: face.legend),
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: keycapGlyph(
                      context,
                      RawGlyph.dropdown,
                      size: 18,
                      color: face.legend,
                    ),
                  ),
          ),
        );
        return RawTapTargetPadding(
          minSize: layered.tapTargetSize,
          child: isMain ? keycapSized(layered, box) : box,
        );
      },
      itemBuilder: (context, action, states) => KeycapMenuRow(
        label: keycapEntryLabel(action.label, action.labelWidget),
        height: rowHeight,
        enabled: action.enabled,
        highlighted:
            action.enabled &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed)),
      ),
      surfaceBuilder: (context, info, items) => KeycapMenuReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          // As wide as its widest row asks, as a key's menu is.
          constraints: keycapConstraints(
            RawStyleOf([theme.menuStyle], const {}),
            minWidth: 200,
            maxWidth: 320,
          ),
          child: KeycapMenuPanel(
            maxHeight: info.maxSize.height,
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IntProperty('actions', actions.length))
      ..add(FlagProperty('accent', value: accent, ifTrue: 'accent'));
  }
}
