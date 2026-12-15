/// Keycap's other actions: [KeycapToolbar] (a cluster of keys set side by
/// side, as a keyboard sets its keys), [KeycapToggleGroup] (keys that latch
/// down and stay there) and [KeycapSplitButton] (a key with its own menu
/// key moulded beside it).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/group_radio.dart';
import 'select.dart';
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawSplitAction;

/// A cluster of keys set side by side at the keyboard's key gap: an
/// editor's formatting keys, a list's bulk actions. It names the cluster
/// for a screen reader. Below 600 wide the keys share the row
/// ([expand]); from 600 each keeps its own width.
///
/// The cluster is one tab stop: Tab lands on the key used last (the first
/// at first), the next Tab leaves. Left and Right (mirrored right to left)
/// move between the keys and wrap, Home and End go to the ends, turned-off
/// keys are passed over and a text field keeps its own arrows. Built on
/// ui_core's RawToolbar.
///
/// ```dart
/// KeycapToolbar(semanticLabel: 'Formatting', children: [KeycapIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', isSelected: bold, onPressed: toggleBold)])
/// ```
class KeycapToolbar extends StatelessWidget {
  /// A cluster of [children].
  const KeycapToolbar({
    super.key,
    required this.children,
    required this.semanticLabel,
    this.expand,
    this.trailing,
    this.style,
    this.overflowBuilder,
  });

  /// The keys.
  final List<Widget> children;

  /// Builds a "More" key for the keys that do not fit (a [KeycapMenu]
  /// of them, say), given the indexes of the hidden [children], while the
  /// keys keep their own widths and there is no [trailing]; null: the row
  /// scrolls along instead.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// The cluster's name, for a screen reader.
  final String semanticLabel;

  /// Whether the keys share the row's width; by the screen's width when
  /// null (below 600 they do).
  final bool? expand;

  /// Something set at the row's far end (a word count), only when the keys
  /// keep their own widths.
  final Widget? trailing;

  /// Overrides, over [KeycapThemeData.toolbarStyle]: [RawStyle.backgroundColor] a
  /// plate under the keys (none by default), [RawStyle.padding] the space
  /// round them.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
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

/// One key of a [KeycapToggleGroup]: a glyph, text, or both.
///
/// ```dart
/// const KeycapToggleOption(value: 'bold', icon: Icon(LucideIcons.bold), semanticLabel: 'Bold')
/// ```
@immutable
class KeycapToggleOption<T> {
  /// A key for [value].
  const KeycapToggleOption({
    required this.value,
    this.icon,
    this.label,
    this.semanticLabel,
    this.enabled = true,
  }) : assert(icon != null || label != null);

  /// What latching this key chooses.
  final T value;

  /// Its glyph.
  final Widget? icon;

  /// Its text.
  final Widget? label;

  /// What a screen reader says; [label] when null (needed for a glyph
  /// alone).
  final String? semanticLabel;

  /// Whether it can be pressed.
  final bool enabled;
}

/// Keys that latch: each press sends a key part way down, in the modifier
/// plastic, and it stays down until pressed again (as a keyboard's lock
/// keys do). Several can be down at once ([multiSelectionEnabled], the
/// default), or one at a time. The arrows move between keys; Space or
/// Enter latches. One at a time, the keys are radios of one group: Tab
/// reaches the group once, at the key that is down, and the arrows choose
/// as they move. Built on ui_core's `RawSegmentedButton`, and on Flutter's
/// `RadioGroup` for one at a time, with ui_core's `RawRadioGroupTraversal`.
///
/// ```dart
/// KeycapToggleGroup<String>(options: const [KeycapToggleOption(value: 'bold', icon: Icon(LucideIcons.bold), semanticLabel: 'Bold')], selected: on, onSelectionChanged: setOn)
/// ```
class KeycapToggleGroup<T> extends StatelessWidget {
  /// A group of latching keys.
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

  /// The keys.
  final List<KeycapToggleOption<T>> options;

  /// The keys that are down.
  final Set<T> selected;

  /// Called with the keys now down; null turns the group off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several keys can be down at once.
  final bool multiSelectionEnabled;

  /// Whether every key can be let up.
  final bool emptySelectionAllowed;

  /// The group's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides for the keys, over [KeycapThemeData.toggleStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `tapTargetSize`
  /// and `motion`.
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
      final own = KeycapMetrics.grown(
        context,
        layered.minimumSize?.height ?? theme.controlHeight,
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
              walls: theme.profile.walls(theme.controlHeight),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    (words == null
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(
                            horizontal: KeycapSpacing.regular,
                          )),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ?glyph,
                    if (glyph != null && words != null)
                      const SizedBox(width: KeycapSpacing.small),
                    if (words != null) Flexible(child: words),
                  ],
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

/// A key with its menu key moulded beside it: the main action on the
/// first, the other ways to do it in a list the second lays over the
/// keyboard ("Export" and, behind its menu key, "Export as PDF"). The menu
/// key latches down while its list is open. [accent] moulds both in the
/// accent, for the screen's main action. Built on ui_core's
/// `RawSplitButton`.
///
/// ```dart
/// KeycapSplitButton(label: const Text('Export'), onPressed: export, actions: [RawSplitAction(label: 'Export as PDF', onPressed: exportPdf)])
/// ```
class KeycapSplitButton extends StatelessWidget {
  /// A key and its menu key.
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

  /// The main action's text.
  final Widget label;

  /// What a screen reader calls the main key: [label]'s text when it is a
  /// [Text].
  final String? semanticLabel;

  /// The main action; null turns the main key off (the menu key stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<RawSplitAction> actions;

  /// What a screen reader calls the menu key.
  final String? menuLabel;

  /// Whether both keys are moulded in the accent.
  final bool accent;

  /// Overrides for both keys, over [KeycapThemeData.buttonStyle] (or
  /// [KeycapThemeData.accentButtonStyle]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `tapTargetSize` and
  /// `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final backlit = !MediaQuery.highContrastOf(context);
    final sized = RawStyleOf([
      style,
      accent ? theme.accentButtonStyle : theme.buttonStyle,
    ], const {});
    final h = keycapControlSize(
      sized,
      Size(
        0,
        KeycapMetrics.grown(
          context,
          sized.minimumSize?.height ?? theme.controlHeight,
          theme.textTheme.label,
        ),
      ),
    ).height;
    final walls = theme.profile.walls(h);
    final rowHeight = theme.controlHeight - KeycapSpacing.tight;
    return RawSplitButton(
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
                        EdgeInsets.symmetric(
                          horizontal: 18 + theme.density.paddingDelta,
                        ),
                    child: Center(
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
