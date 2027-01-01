import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/named.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../menu/menu.dart';
import '../pressable/pressable.dart';
import '../tooltip/tooltip.dart';

import 'package:ui_core/ui_core.dart';

import '../icon/icon.dart';
import '../../parts/words.dart';

/// The space around the buttons of a toolbar. The buttons are always 32 tall,
/// and 36 on Windows.
enum Fluent2ToolbarSize {
  /// 4 at the sides, none above and below. On Windows 40 tall in all.
  small,

  /// 8 at the sides, 4 above and below; the default. On Windows 48 tall in all,
  /// as its command bar.
  medium,

  /// 20 at the sides, 4 above and below. On Windows 48 tall in all.
  large,
}

enum _ToolbarKind { button, toggle, menu, divider }

/// A button, a toggle, a button with a menu or a divider in a [Fluent2Toolbar]
/// or a [Fluent2ToolbarGroup].
///
/// An item that shows only its icon has its [label] in a tooltip.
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
    this.shortcut,
    this.tooltip,
  }) : _kind = _ToolbarKind.button,
       checked = false,
       onChanged = null,
       checkedIcon = null,
       entries = const [];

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
    this.shortcut,
    this.tooltip,
  }) : _kind = _ToolbarKind.toggle,
       onPressed = null,
       entries = const [];

  /// A button that opens a menu with [entries], with [icon]. [label] is its
  /// name, shown only with [showLabel].
  ///
  /// ```dart
  /// Fluent2ToolbarItem.menu(icon: Fluent2Icon(Fluent2Icons.add), label: 'New', showLabel: true, entries: [RawMenuEntry(label: 'Folder', onPressed: addFolder), RawMenuEntry(label: 'Document', onPressed: addDocument)])
  /// ```
  const Fluent2ToolbarItem.menu({
    this.labelWidget,
    required Widget this.icon,
    required String this.label,
    required this.entries,
    this.showLabel = false,
    this.tooltip,
  }) : _kind = _ToolbarKind.menu,
       onPressed = null,
       checked = false,
       onChanged = null,
       checkedIcon = null,
       shortcut = null;

  /// A line between two groups of buttons.
  const Fluent2ToolbarItem.divider({this.labelWidget})
    : _kind = _ToolbarKind.divider,
      icon = null,
      label = null,
      onPressed = null,
      checked = false,
      onChanged = null,
      checkedIcon = null,
      showLabel = false,
      shortcut = null,
      tooltip = null,
      entries = const [];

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

  /// Its keyboard shortcut as text, such as "Ctrl+S", shown in the tooltip and
  /// in the menu of a toolbar without room for the button. Set it up with
  /// [Shortcuts] or [CallbackShortcuts].
  final String? shortcut;

  /// The tooltip, for more than the [label] says; null shows the label of an
  /// item that shows only its icon, and the [shortcut].
  final String? tooltip;

  /// What is in the menu of a button that opens one, in order;
  /// [RawMenuEntry.divider] is a line between them. When empty, the button is
  /// disabled.
  final List<RawMenuEntry> entries;

  bool get _isDivider => _kind == _ToolbarKind.divider;

  // As WinUI writes one: "Save (Ctrl+S)".
  String? get _tip {
    final shortcut = this.shortcut;
    final says = tooltip ?? (showLabel && shortcut == null ? null : label);
    return shortcut == null || says == null ? says : '$says ($shortcut)';
  }

  // The same in the menu of a toolbar without room for it.
  RawMenuEntry get _entry => switch (_kind) {
    _ToolbarKind.divider => const RawMenuEntry.divider(),
    _ToolbarKind.menu => RawMenuEntry(
      label: label!,
      labelWidget: labelWidget,
      leading: icon,
      children: entries,
    ),
    _ToolbarKind.button => RawMenuEntry(
      label: label!,
      labelWidget: labelWidget,
      leading: icon,
      shortcut: shortcut,
      onPressed: onPressed,
    ),
    _ToolbarKind.toggle => RawMenuEntry(
      label: label!,
      labelWidget: labelWidget,
      leading: icon,
      shortcut: shortcut,
      checked: checked,
      onPressed: switch (onChanged) {
        final change? => () => change(!checked),
        null => null,
      },
    ),
  };
}

/// A row of buttons for a page or an editor, such as the command bar of an app
/// on Windows. The ones that don't fit move into a menu at the end, where
/// [moreEntries] always are.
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
    this.moreEntries = const [],
    this.size = Fluent2ToolbarSize.medium,
    this.vertical = false,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The buttons, toggles and dividers, in order.
  final List<Fluent2ToolbarItem> items;

  /// What is always in the menu of the More button at the end, for commands
  /// that are used less. Without any the button is there only when [items]
  /// don't fit.
  final List<RawMenuEntry> moreEntries;

  /// The space around the buttons.
  final Fluent2ToolbarSize size;

  /// Whether they are one below the other.
  final bool vertical;

  /// The name for a screen reader; "Toolbar" in the app's language when null.
  final String? semanticLabel;

  double _sides(Fluent2ThemeData t) => switch (size) {
    Fluent2ToolbarSize.small when fluent2OnWindows(t) => 0,
    Fluent2ToolbarSize.medium when fluent2OnWindows(t) =>
      Fluent2WinMetrics.commandBarEdge,
    Fluent2ToolbarSize.small => Fluent2Spacing.xs,
    Fluent2ToolbarSize.medium => Fluent2Spacing.s,
    Fluent2ToolbarSize.large => Fluent2Spacing.xl,
  };

  double _over(BuildContext context) {
    final t = context.fluent2Theme;
    final small = size == Fluent2ToolbarSize.small;
    final windows = fluent2OnWindows(t);
    final height = windows
        ? Fluent2WinMetrics.commandButton
        : Fluent2ButtonMetrics.of(_toolbarButtonSize, t).height;
    final base = windows
        ? small
              ? Fluent2WinMetrics.commandMargin
              : (Fluent2WinMetrics.commandBar - height) / 2
        : small
        ? 0.0
        : Fluent2Spacing.xs;
    // A narrow toolbar is a touch row: its commands' targets (the floor)
    // fit in it. Under a finger the commands stand in their own already.
    if (Fluent2Layout.isWide(context) || Fluent2Layout.padded(context)) {
      return base;
    }
    return math.max(base, (Fluent2Layout.hitTargetOf(context) - height) / 2);
  }

  /// Its style, over [Fluent2ComponentThemes.toolbar], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.toolbar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final over = _over(context);
    final always = moreEntries.isNotEmpty;
    final label = semanticLabel ?? Fluent2Localizations.of(context).toolbar;
    // One Tab stop; the arrows, Home and End move between the commands.
    if (vertical) {
      return RawToolbar(
        orientation: Axis.vertical,
        semanticLabel: label,
        child: Padding(
          padding: EdgeInsets.all(over),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in items) _Tool(item, vertical: true),
              if (always) _More(entries: moreEntries, vertical: true),
            ],
          ),
        ),
      );
    }
    // The commands that don't fit, measured at their own size (so at any
    // text size), fold into the more button at the row's end.
    return RawToolbar(
      semanticLabel: label,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _sides(context.fluent2Theme),
          vertical: over,
        ),
        child: RawToolbarOverflow(
          isSeparator: (i) => items[i]._isDivider,
          alwaysShowsOverflow: always,
          overflowBuilder: (context, hidden) => _More(
            entries: [
              for (final i in hidden) items[i]._entry,
              const RawMenuEntry.divider(),
              ...moreEntries,
            ],
          ),
          children: [for (final item in items) _Tool(item)],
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
        IterableProperty<RawMenuEntry>(
          'moreEntries',
          moreEntries,
          defaultValue: const <RawMenuEntry>[],
        ),
      )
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

/// What a button of a toolbar has on Windows, or null.
Fluent2Style? _commandStyle(
  Fluent2ThemeData t, {
  bool labelled = false,
  bool open = false,
}) {
  if (!fluent2OnWindows(t)) return null;
  final height = t.density.height(Fluent2WinMetrics.commandButton, least: 20);
  return Fluent2Style(
    minimumSize: WidgetStatePropertyAll(Size.square(height)),
    iconSize: const WidgetStatePropertyAll(Fluent2WinMetrics.commandGlyph),
    padding: labelled
        ? const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: Fluent2WinMetrics.commandPadding),
          )
        : null,
    backgroundColor: open
        ? WidgetStatePropertyAll(
            Fluent2WinColors.of(t).subtleFillColorSecondary,
          )
        : null,
  );
}

/// The appearance of a button of a toolbar: one that is on is filled on
/// Windows.
Fluent2ButtonAppearance _commandAppearance(
  Fluent2ThemeData t, {
  required bool on,
}) => on && fluent2OnWindows(t)
    ? Fluent2ButtonAppearance.primary
    : Fluent2ButtonAppearance.subtle;

/// [button] with [tip] and its place in the toolbar.
Widget _placed(
  BuildContext context,
  Widget button, {
  required bool vertical,
  String? tip,
  bool excludeFromSemantics = false,
}) {
  final child = tip == null
      ? button
      : fluent2Named(
          context,
          tip,
          button,
          position: vertical
              ? Fluent2TooltipPosition.after
              : Fluent2TooltipPosition.above,
          excludeFromSemantics: excludeFromSemantics,
        );
  if (!fluent2OnWindows(context.fluent2Theme)) return child;
  const margin = Fluent2WinMetrics.commandMargin;
  return Padding(
    padding: vertical
        ? const EdgeInsets.symmetric(vertical: margin)
        : const EdgeInsets.symmetric(horizontal: margin),
    child: child,
  );
}

/// A button, a toggle, a button with a menu or a divider.
class _Tool extends StatelessWidget {
  const _Tool(this.item, {this.vertical = false});

  final Fluent2ToolbarItem item;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    if (item._isDivider) return _ToolbarDivider(vertical: !vertical);
    final t = context.fluent2Theme;
    final label = item.label!;
    final labelled = item.showLabel;
    final style = _commandStyle(t, labelled: labelled);
    final icon = labelled && fluent2OnWindows(t)
        ? Padding(
            padding: EdgeInsetsDirectional.only(
              end:
                  Fluent2WinMetrics.commandGap -
                  Fluent2ButtonMetrics.of(_toolbarButtonSize, t).gap,
            ),
            child: item.icon,
          )
        : item.icon!;
    final words = item.labelWidget ?? Text(label);
    final appearance = _commandAppearance(t, on: item.checked);
    final change = item.onChanged;
    var button = switch (item._kind) {
      _ToolbarKind.toggle when labelled => Fluent2ToggleButton(
        value: item.checked,
        appearance: appearance,
        size: _toolbarButtonSize,
        icon: icon,
        checkedIcon: item.checkedIcon,
        style: style,
        onChanged: change,
        child: words,
      ),
      _ToolbarKind.toggle => Fluent2IconButton(
        icon,
        semanticLabel: label,
        appearance: appearance,
        size: _toolbarButtonSize,
        selected: item.checked,
        filled: item.checkedIcon,
        style: style,
        onPressed: change == null ? null : () => change(!item.checked),
      ),
      _ToolbarKind.menu => _MenuOpener(
        entries: item.entries,
        builder: (context, isOpen, open) {
          final style = _commandStyle(t, labelled: true, open: isOpen);
          return labelled
              ? Fluent2MenuButton(
                  icon: icon,
                  semanticLabel: label,
                  appearance: Fluent2ButtonAppearance.subtle,
                  size: _toolbarButtonSize,
                  style: style,
                  onPressed: open,
                  child: words,
                )
              : Fluent2MenuButton.iconOnly(
                  icon,
                  semanticLabel: label,
                  appearance: Fluent2ButtonAppearance.subtle,
                  size: _toolbarButtonSize,
                  style: style,
                  onPressed: open,
                );
        },
      ),
      _ when labelled => Fluent2Button(
        icon: icon,
        appearance: Fluent2ButtonAppearance.subtle,
        size: _toolbarButtonSize,
        style: style,
        onPressed: item.onPressed,
        child: words,
      ),
      _ => Fluent2IconButton(
        icon,
        semanticLabel: label,
        size: _toolbarButtonSize,
        style: style,
        onPressed: item.onPressed,
      ),
    };
    // A screen reader says the shortcut after the name, and not both again.
    final named = item.tooltip == null;
    if (named && item.shortcut != null) {
      button = RawTooltipSemantics(
        child: Semantics(tooltip: item.shortcut, child: button),
      );
    }
    return _placed(
      context,
      button,
      vertical: vertical,
      tip: item._tip,
      excludeFromSemantics: named,
    );
  }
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
        children: [for (final item in items) _Tool(item, vertical: vertical)],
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
      children: [
        for (final (i, item) in items.indexed)
          _placed(
            context,
            item,
            vertical: vertical,
            tip: toggles[i].showLabel ? null : toggles[i].label,
            excludeFromSemantics: true,
          ),
      ],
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
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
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
        child: RawRadioButton<T>(
          value: value,
          toggleable: widget.emptySelectionAllowed,
          focusNode: _nodes.putIfAbsent(value, FocusNode.new),
          groupRegistry: registry,
          enabled: enabled,
          builder: (context, radio, radioStates) => Semantics(
            label: toggle.label,
            child: ExcludeSemantics(
              child: region(
                widget.face(value, {
                  ...radioStates.difference(const {WidgetState.hovered}),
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
    final t = context.fluent2Theme;
    final look = Fluent2ButtonLook(
      t,
      appearance: _commandAppearance(t, on: on),
      size: _toolbarButtonSize,
      style: _commandStyle(t, labelled: toggle.showLabel),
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
          active: on || fluent2IconActiveOn(states, t),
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
            spacing: fluent2OnWindows(t)
                ? Fluent2WinMetrics.commandGap
                : look.metrics.gap,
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
class _More extends StatelessWidget {
  const _More({required this.entries, this.vertical = false});

  final List<RawMenuEntry> entries;
  final bool vertical;

  @override
  Widget build(BuildContext context) => _MenuOpener(
    // Built while nothing is folded too (the row measures it), out of use.
    entries: entries.every((entry) => entry.divider) ? const [] : entries,
    builder: (context, isOpen, open) {
      final name = RawWidgetsLocalizations.of(context).moreButtonTooltip;
      return _placed(
        context,
        Fluent2IconButton(
          const Fluent2Icon(Fluent2Icons.moreHorizontal),
          semanticLabel: name,
          size: _toolbarButtonSize,
          style: _commandStyle(context.fluent2Theme, open: isOpen),
          onPressed: open,
        ),
        vertical: vertical,
        tip: name,
        excludeFromSemantics: true,
      );
    },
  );
}

/// Opens a menu with [entries] under the button that [builder] builds, which
/// gets null for its `open` when there are none.
class _MenuOpener extends StatefulWidget {
  const _MenuOpener({required this.entries, required this.builder});

  final List<RawMenuEntry> entries;
  final Widget Function(BuildContext context, bool isOpen, VoidCallback? open)
  builder;

  @override
  State<_MenuOpener> createState() => _MenuOpenerState();
}

class _MenuOpenerState extends State<_MenuOpener> {
  bool _open = false;

  Future<void> _show(BuildContext anchor) async {
    setState(() => _open = true);
    final picked = await Fluent2Menu.show<VoidCallback>(
      anchor,
      items: _rows(widget.entries),
    );
    if (mounted) setState(() => _open = false);
    picked?.call();
  }

  static List<Fluent2MenuItem<VoidCallback>> _rows(List<RawMenuEntry> entries) {
    final rows = <Fluent2MenuItem<VoidCallback>>[];
    var divider = false;
    for (final entry in entries) {
      if (entry.divider) {
        divider = rows.isNotEmpty;
        continue;
      }
      rows.add(
        Fluent2MenuItem(
          entry.onPressed ?? () {},
          entry.label,
          key: switch (entry.data) {
            final Key key => key,
            _ => null,
          },
          labelWidget: entry.labelWidget,
          icon: entry.leading,
          secondary: entry.shortcut,
          checked: entry.checked,
          isRadio: entry.isRadio,
          danger: entry.isDestructiveAction,
          divider: divider,
          enabled: entry.enabled,
          children: switch (entry.children) {
            final children? => _rows(children),
            null => null,
          },
        ),
      );
      divider = false;
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) => RawOpener(
    isOpen: _open,
    child: Builder(
      builder: (anchor) => widget.builder(
        anchor,
        _open,
        widget.entries.isEmpty ? null : () => _show(anchor),
      ),
    ),
  );
}

/// A line between two groups of buttons.
class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider({required this.vertical});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (fluent2OnWindows(t)) {
      const long = Fluent2WinMetrics.commandLine;
      const margin = EdgeInsets.all(Fluent2WinMetrics.commandMargin);
      return Padding(
        padding: vertical
            ? margin.copyWith(top: 0, bottom: 0)
            : margin.copyWith(left: 0, right: 0),
        child: SizedBox(
          width: vertical ? 1 : long,
          height: vertical ? long : 1,
          child: ColoredBox(
            color: Fluent2WinColors.of(t).dividerStrokeColorDefault,
          ),
        ),
      );
    }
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
