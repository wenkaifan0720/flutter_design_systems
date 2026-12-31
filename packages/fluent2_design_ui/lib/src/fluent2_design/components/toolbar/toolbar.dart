import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/keys_shown.dart';
import '../../parts/well.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../menu/menu.dart';
import '../pressable/pressable.dart';

import 'package:ui_core/ui_core.dart';

import '../icon/icon.dart';
import '../../parts/words.dart';

/// The space around the buttons of a toolbar. The buttons are always 32 tall.
enum Fluent2ToolbarSize {
  /// 4 at the sides, none above and below.
  small,

  /// 8 at the sides, 4 above and below; the default.
  medium,

  /// 20 at the sides, 4 above and below.
  large,
}

enum _ToolbarKind { button, toggle, divider }

/// A button, a toggle or a divider in a [Fluent2Toolbar] or a
/// [Fluent2ToolbarGroup].
///
/// ```dart
/// Fluent2ToolbarItem.button(icon: Fluent2Icon(Fluent2Icons.share), label: 'Share', onPressed: share)
/// ```
@immutable
class Fluent2ToolbarItem {
  /// A button with [icon]. [label] is its name, shown only with [showLabel].
  const Fluent2ToolbarItem.button({
    this.labelWidget,
    required Widget this.icon,
    required String this.label,
    required this.onPressed,
    this.showLabel = false,
  }) : _kind = _ToolbarKind.button,
       checked = false,
       onChanged = null,
       checkedIcon = null;

  /// A button that is on or off, with [icon]. [label] is its name, shown only
  /// with [showLabel].
  const Fluent2ToolbarItem.toggle({
    this.labelWidget,
    required Widget this.icon,
    required String this.label,
    required this.checked,
    required this.onChanged,
    this.checkedIcon,
    this.showLabel = false,
  }) : _kind = _ToolbarKind.toggle,
       onPressed = null;

  /// A line between two groups of buttons.
  const Fluent2ToolbarItem.divider({this.labelWidget})
    : _kind = _ToolbarKind.divider,
      icon = null,
      label = null,
      onPressed = null,
      checked = false,
      onChanged = null,
      checkedIcon = null,
      showLabel = false;

  final _ToolbarKind _kind;

  /// The icon; null for a divider.
  final Widget? icon;

  /// The label, shown with [showLabel], and the name for a screen reader.
  final String? label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// Called when a button is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether a toggle is on.
  final bool checked;

  /// Called with the new value of a toggle; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The icon while a toggle is on; when null, the filled version of a
  /// [Fluent2Icon].
  final Widget? checkedIcon;

  /// Whether the label is shown after the icon.
  final bool showLabel;

  bool get _isDivider => _kind == _ToolbarKind.divider;
}

/// A row of buttons for a page or an editor. The ones that don't fit move into
/// a menu at the end.
///
/// For a few buttons inside other content, use [Fluent2ToolbarGroup].
///
/// ```dart
/// Fluent2Toolbar(items: [Fluent2ToolbarItem.button(icon: Fluent2Icon(Fluent2Icons.add), label: 'New', onPressed: create), const Fluent2ToolbarItem.divider(), Fluent2ToolbarItem.button(icon: Fluent2Icon(Fluent2Icons.share), label: 'Share', onPressed: share)])
/// ```
class Fluent2Toolbar extends StatelessWidget {
  /// A toolbar with [items].
  const Fluent2Toolbar({
    required this.items,
    this.size = Fluent2ToolbarSize.medium,
    this.vertical = false,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The buttons, toggles and dividers, in order.
  final List<Fluent2ToolbarItem> items;

  /// The space around the buttons.
  final Fluent2ToolbarSize size;

  /// Whether they are one below the other.
  final bool vertical;

  /// The name for a screen reader; "Toolbar" in the app's language when null.
  final String? semanticLabel;

  Fluent2ButtonSize get _buttonSize => _toolbarButtonSize;

  EdgeInsets _padding(bool wide, bool touch, double floor) {
    final side = switch (size) {
      Fluent2ToolbarSize.small => Fluent2Spacing.xs,
      Fluent2ToolbarSize.medium => Fluent2Spacing.s,
      Fluent2ToolbarSize.large => Fluent2Spacing.xl,
    };
    final m = Fluent2ButtonMetrics.of(_buttonSize);
    final base = size == Fluent2ToolbarSize.small ? 0.0 : Fluent2Spacing.xs;
    // A narrow toolbar is a touch row: its commands' targets (the floor)
    // fit in it. Under a finger the commands stand in their own already.
    final over = wide || touch ? base : math.max(base, (floor - m.height) / 2);
    return EdgeInsets.symmetric(horizontal: side, vertical: over);
  }

  Widget _part(Fluent2ToolbarItem item) =>
      _toolbarPart(item, vertical: vertical);

  /// Its style, over [Fluent2ComponentThemes.toolbar], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.toolbar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final wide = Fluent2Layout.isWide(context);
    final touch = Fluent2Layout.padded(context);
    final floor = Fluent2Layout.hitTargetOf(context);
    final padding = _padding(wide, touch, floor);
    final label = semanticLabel ?? Fluent2Localizations.of(context).toolbar;
    // One Tab stop; the arrows, Home and End move between the commands.
    if (vertical) {
      return RawToolbar(
        orientation: Axis.vertical,
        semanticLabel: label,
        child: Padding(
          padding: EdgeInsets.all(padding.top),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [for (final item in items) _part(item)],
          ),
        ),
      );
    }
    // The commands that don't fit, measured at their own size (so at any
    // text size), fold into the more button at the row's end.
    return RawToolbar(
      semanticLabel: label,
      child: Padding(
        padding: padding,
        child: RawToolbarOverflow(
          isSeparator: (i) => items[i]._isDivider,
          overflowBuilder: (context, hidden) => _More(
            items: [for (final i in hidden) items[i]],
            size: _buttonSize,
          ),
          children: [for (final item in items) _part(item)],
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
      ..add(IterableProperty<Fluent2ToolbarItem>('items', items))
      ..add(
        EnumProperty<Fluent2ToolbarSize>(
          'size',
          size,
          defaultValue: Fluent2ToolbarSize.medium,
        ),
      )
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// Fluent's ToolbarButton is a medium button at every toolbar size.
const _toolbarButtonSize = Fluent2ButtonSize.medium;

/// A button, a toggle or a divider.
Widget _toolbarPart(Fluent2ToolbarItem item, {required bool vertical}) {
  if (item._isDivider) {
    return vertical
        ? const _ToolbarDivider(vertical: false)
        : const _ToolbarDivider(vertical: true);
  }
  final label = item.label!;
  final icon = item.icon!;
  if (item._kind == _ToolbarKind.toggle) {
    final change = item.onChanged;
    if (item.showLabel) {
      return Fluent2ToggleButton(
        value: item.checked,
        appearance: Fluent2ButtonAppearance.subtle,
        size: _toolbarButtonSize,
        icon: icon,
        checkedIcon: item.checkedIcon,
        onChanged: change,
        child: item.labelWidget ?? Text(label),
      );
    }
    return Fluent2IconButton(
      icon,
      semanticLabel: label,
      size: _toolbarButtonSize,
      selected: item.checked,
      filled: item.checkedIcon,
      onPressed: change == null ? null : () => change(!item.checked),
    );
  }
  if (item.showLabel) {
    return Fluent2Button(
      icon: icon,
      appearance: Fluent2ButtonAppearance.subtle,
      size: _toolbarButtonSize,
      onPressed: item.onPressed,
      child: item.labelWidget ?? Text(label),
    );
  }
  return Fluent2IconButton(
    icon,
    semanticLabel: label,
    size: _toolbarButtonSize,
    onPressed: item.onPressed,
  );
}

/// A few buttons that belong together, without the space around them that a
/// [Fluent2Toolbar] has. The ones that don't fit go to the next line.
///
/// ```dart
/// Fluent2ToolbarGroup(semanticLabel: 'Share', items: [Fluent2ToolbarItem.button(icon: Fluent2Icon(Fluent2Icons.link), label: 'Copy link', onPressed: copy), Fluent2ToolbarItem.button(icon: Fluent2Icon(Fluent2Icons.mail), label: 'Email', onPressed: email)])
/// ```
class Fluent2ToolbarGroup extends StatelessWidget {
  /// A group with [items].
  const Fluent2ToolbarGroup({
    required this.items,
    required this.semanticLabel,
    this.vertical = false,
    this.style,
    super.key,
  });

  /// The buttons, toggles and dividers, in order.
  final List<Fluent2ToolbarItem> items;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Whether they are one below the other.
  final bool vertical;

  /// Its style, over [Fluent2ComponentThemes.toolbar], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.toolbar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => _OwnWidth(
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Wrap(
        direction: vertical ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final item in items) _toolbarPart(item, vertical: vertical),
        ],
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2ToolbarItem>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'));
  }
}

/// A toggle of a [Fluent2ToolbarToggleGroup].
///
/// ```dart
/// Fluent2ToolbarToggle('flagged', icon: Fluent2Icon(Fluent2Icons.flag), label: 'Flagged')
/// ```
@immutable
class Fluent2ToolbarToggle<T> {
  /// A toggle for [value].
  const Fluent2ToolbarToggle(
    this.value, {
    this.labelWidget,
    required this.icon,
    required this.label,
    this.checkedIcon,
    this.showLabel = false,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The icon.
  final Widget icon;

  /// The label, shown with [showLabel], and the name for a screen reader.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// The icon while it is selected; when null, the filled version of a
  /// [Fluent2Icon].
  final Widget? checkedIcon;

  /// Whether the label is shown after the icon.
  final bool showLabel;

  /// Whether it can be used.
  final bool enabled;
}

/// Toggles of a toolbar that belong together: only one can be selected, such as
/// the alignment of a text, or several with [multiSelectionEnabled]. Outside a
/// toolbar, use [Fluent2SegmentedButton].
///
/// ```dart
/// Fluent2ToolbarToggleGroup<String>(semanticLabel: 'Show', multiSelectionEnabled: true, toggles: const [Fluent2ToolbarToggle('flagged', icon: Fluent2Icon(Fluent2Icons.flag), label: 'Flagged'), Fluent2ToolbarToggle('attached', icon: Fluent2Icon(Fluent2Icons.attach), label: 'With files')], selected: shown, onSelectionChanged: (next) => setState(() => shown = next))
/// ```
class Fluent2ToolbarToggleGroup<T> extends StatelessWidget {
  /// A group with [toggles], of which [selected] are on.
  const Fluent2ToolbarToggleGroup({
    required this.toggles,
    required this.selected,
    required this.onSelectionChanged,
    required this.semanticLabel,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.vertical = false,
    this.style,
    super.key,
  });

  /// The toggles, in order.
  final List<Fluent2ToolbarToggle<T>> toggles;

  /// The values of the selected toggles.
  final Set<T> selected;

  /// Called with the new selection; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Whether several can be selected at once.
  final bool multiSelectionEnabled;

  /// Whether the selected one can be turned off again, when only one can be
  /// selected.
  final bool emptySelectionAllowed;

  /// Whether they are one below the other.
  final bool vertical;

  /// Its style, over [Fluent2ComponentThemes.toolbar], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.toolbar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final touch = Fluent2Layout.padded(context);
    final byValue = {for (final toggle in toggles) toggle.value: toggle};
    final values = [for (final toggle in toggles) toggle.value];
    final axis = vertical ? Axis.vertical : Axis.horizontal;
    Widget layout(BuildContext context, List<Widget> items) => Wrap(
      direction: axis,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: items,
    );
    Widget face(T value, Set<WidgetState> states) =>
        _ToggleFace(toggle: byValue[value]!, states: states, touch: touch);

    if (multiSelectionEnabled) {
      return _OwnWidth(
        child: RawSegmentedButton<T>(
          options: values,
          selected: selected,
          onSelectionChanged: onSelectionChanged,
          multiSelectionEnabled: true,
          isEnabled: (value) => byValue[value]!.enabled,
          labelOf: (value) => byValue[value]!.label,
          semanticLabel: semanticLabel,
          direction: axis,
          minimumSize: Size.zero,
          layoutBuilder: layout,
          itemBuilder: (context, value, states) => face(value, states),
        ),
      );
    }

    return _OwnWidth(
      child: _ToolbarRadioGroup<T>(
        toggles: toggles,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        label: semanticLabel,
        emptySelectionAllowed: emptySelectionAllowed,
        layout: layout,
        face: face,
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
      ..add(IterableProperty<Fluent2ToolbarToggle<T>>('toggles', toggles))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiSelectionEnabled',
        ),
      )
      ..add(
        FlagProperty(
          'emptySelectionAllowed',
          value: emptySelectionAllowed,
          ifTrue: 'emptySelectionAllowed',
        ),
      )
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'));
  }
}

/// A group in which one toggle can be selected.
class _ToolbarRadioGroup<T> extends StatefulWidget {
  const _ToolbarRadioGroup({
    required this.toggles,
    required this.selected,
    required this.onSelectionChanged,
    required this.label,
    required this.emptySelectionAllowed,
    required this.layout,
    required this.face,
  });

  final List<Fluent2ToolbarToggle<T>> toggles;
  final Set<T> selected;
  final ValueChanged<Set<T>>? onSelectionChanged;
  final String label;
  final bool emptySelectionAllowed;
  final Widget Function(BuildContext context, List<Widget> items) layout;
  final Widget Function(T value, Set<WidgetState> states) face;

  @override
  State<_ToolbarRadioGroup<T>> createState() => _ToolbarRadioGroupState<T>();
}

class _ToolbarRadioGroupState<T> extends State<_ToolbarRadioGroup<T>> {
  final Map<T, FocusNode> _nodes = {};

  @override
  void initState() {
    super.initState();
    Fluent2KeysShown.addListener(_changed);
  }

  @override
  void dispose() {
    Fluent2KeysShown.removeListener(_changed);
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final toggles = widget.toggles;
    final change = widget.onSelectionChanged;
    final values = [for (final toggle in toggles) toggle.value];
    // A toggle no longer offered gives its node up.
    for (final gone in _nodes.keys.where((v) => !values.contains(v)).toList()) {
      _nodes.remove(gone)!.dispose();
    }
    final enabled = toggles.where((toggle) => toggle.enabled);
    final chosen = values.where(widget.selected.contains).firstOrNull;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      child: CallbackShortcuts(
        bindings: {
          if (enabled.isNotEmpty) ...{
            const SingleActivator(LogicalKeyboardKey.home): () =>
                _nodes[enabled.first.value]?.requestFocus(),
            const SingleActivator(LogicalKeyboardKey.end): () =>
                _nodes[enabled.last.value]?.requestFocus(),
          },
        },
        child: RadioGroup<T>(
          groupValue: chosen,
          // RadioGroup takes no null: a group out of use gives a no-op, and
          // turns each toggle off. Null is a press on the chosen toggle of a
          // group that may be left with none.
          onChanged: (value) {
            if (change == null) return;
            if (value == null) {
              change(<T>{});
            } else if (value != chosen) {
              change({value});
            }
          },
          child: RawRadioGroupTraversal<T>(
            child: Builder(
              builder: (context) {
                final registry = RadioGroup.maybeOf<T>(context);
                return widget.layout(context, [
                  for (final toggle in toggles)
                    _toggle(toggle, registry, change != null && toggle.enabled),
                ]);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggle(
    Fluent2ToolbarToggle<T> toggle,
    RadioGroupRegistry<T>? registry,
    bool enabled,
  ) {
    final value = toggle.value;
    return _ToolbarRadio(
      key: ValueKey<T>(value),
      builder: (context, hovered, region) => MergeSemantics(
        child: RawRadio<T>(
          value: value,
          mouseCursor: WidgetStateMouseCursor.clickable,
          toggleable: widget.emptySelectionAllowed,
          focusNode: _nodes.putIfAbsent(value, FocusNode.new),
          autofocus: false,
          groupRegistry: registry,
          enabled: enabled,
          builder: (context, radio) => Semantics(
            label: toggle.label,
            child: ExcludeSemantics(
              child: region(
                widget.face(value, {
                  for (final state in radio.states)
                    if (state != WidgetState.hovered &&
                        (state != WidgetState.focused ||
                            Fluent2KeysShown.shown))
                      state,
                  if (enabled && hovered) WidgetState.hovered,
                  if (enabled && radio.downPosition != null)
                    WidgetState.pressed,
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tells [builder] whether the pointer is over the toggle.
class _ToolbarRadio extends StatefulWidget {
  const _ToolbarRadio({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    bool hovered,
    Widget Function(Widget face) region,
  )
  builder;

  @override
  State<_ToolbarRadio> createState() => _ToolbarRadioState();
}

class _ToolbarRadioState extends State<_ToolbarRadio> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _hover,
    (face) => MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: MetaData(behavior: HitTestBehavior.opaque, child: face),
    ),
  );
}

/// How a toggle looks in its state.
class _ToggleFace<T> extends StatelessWidget {
  const _ToggleFace({
    required this.toggle,
    required this.states,
    required this.touch,
  });

  final Fluent2ToolbarToggle<T> toggle;
  final Set<WidgetState> states;
  final bool touch;

  @override
  Widget build(BuildContext context) {
    final on = states.contains(WidgetState.selected);
    final look = Fluent2ButtonLook(
      context.fluent2Theme,
      appearance: Fluent2ButtonAppearance.subtle,
      size: _toolbarButtonSize,
      icon: !toggle.showLabel,
      touch: touch,
    );
    final face = Fluent2Eased<Fluent2ButtonColors>(
      value: look.colors(states, checked: on),
      lerp: Fluent2ButtonColors.lerp,
      builder: (context, face) {
        final glyph = fluent2IconSlot(
          on ? (toggle.checkedIcon ?? toggle.icon) : toggle.icon,
          size: look.glyph(states),
          color: face.glyph,
          active: on || fluent2IconActiveOn(states),
        );
        if (!toggle.showLabel) {
          return look.box(
            states,
            colors: face,
            width: look.minWidth(states, look.height),
            child: glyph,
          );
        }
        return look.box(
          states,
          colors: face,
          minWidth: look.metrics.minWidth,
          padding: EdgeInsets.symmetric(horizontal: look.sidePadding),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: look.metrics.gap,
            children: [
              glyph,
              Flexible(
                child: fluent2CapCentred(
                  fluent2Text(
                    toggle.labelWidget ?? Text(toggle.label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: look.type(states, face.foreground),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!states.contains(WidgetState.focused)) return face;
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        face,
        Positioned.fill(
          child: IgnorePointer(
            child: Fluent2FocusRing(
              radius: look.radius,
              shape: look.outline(states),
            ),
          ),
        ),
      ],
    );
  }
}

/// The button that opens the menu with the other buttons.
class _More extends StatefulWidget {
  const _More({required this.items, required this.size});

  final List<Fluent2ToolbarItem> items;
  final Fluent2ButtonSize size;

  @override
  State<_More> createState() => _MoreState();
}

class _MoreState extends State<_More> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return RawOpener(
      isOpen: _open,
      child: Builder(
        builder: (anchor) => Fluent2IconButton(
          const Fluent2Icon(Fluent2Icons.moreHorizontal),
          semanticLabel: RawWidgetsLocalizations.of(anchor).moreButtonTooltip,
          size: widget.size,
          // Built while nothing is folded too (the row measures it), out of use.
          onPressed: items.isEmpty
              ? null
              : () async {
                  final menu = <Fluent2MenuItem<int>>[];
                  var divider = false;
                  for (final (i, item) in items.indexed) {
                    if (item._isDivider) {
                      divider = menu.isNotEmpty;
                      continue;
                    }
                    final toggle = item._kind == _ToolbarKind.toggle;
                    menu.add(
                      Fluent2MenuItem(
                        i,
                        item.label!,
                        labelWidget: item.labelWidget,
                        icon: item.icon,
                        checked: toggle ? item.checked : null,
                        divider: divider,
                        enabled: toggle
                            ? item.onChanged != null
                            : item.onPressed != null,
                      ),
                    );
                    divider = false;
                  }
                  setState(() => _open = true);
                  final picked = await Fluent2Menu.show<int>(
                    anchor,
                    items: menu,
                  );
                  if (mounted) setState(() => _open = false);
                  if (picked == null) return;
                  final item = items[picked];
                  if (item._kind == _ToolbarKind.toggle) {
                    item.onChanged?.call(!item.checked);
                  } else {
                    item.onPressed?.call();
                  }
                },
        ),
      ),
    );
  }
}

/// A line between two groups of buttons.
class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider({required this.vertical});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final line = ColoredBox(color: fluent2Step(t, t.colors.neutralStroke2));
    return vertical
        ? Padding(
            padding: EdgeInsets.symmetric(horizontal: t.spacing.m),
            child: SizedBox(width: 1, height: 20, child: line),
          )
        : Padding(
            padding: EdgeInsets.symmetric(vertical: t.spacing.m),
            child: SizedBox(width: 20, height: 1, child: line),
          );
  }
}

/// Keeps [child] at its own width.
class _OwnWidth extends StatelessWidget {
  const _OwnWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    widthFactor: 1,
    heightFactor: 1,
    child: child,
  );
}
