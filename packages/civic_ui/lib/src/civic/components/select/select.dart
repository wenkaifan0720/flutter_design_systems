import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/list_option.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// An option of a [CivicSelect].
@immutable
class CivicSelectItem<T> {
  /// An option with [label].
  const CivicSelectItem({
    required this.value,
    required this.label,
    this.labelWidget,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// Whether it can be selected.
  final bool enabled;
}

/// A field that opens a list to select one option.
///
/// For up to seven options use a [CivicRadioGroup], which shows them all; for a
/// very long list, a [CivicCombobox].
///
/// ```dart
/// CivicSelect<String>(
///   labelText: 'Permit zone',
///   value: zone,
///   onChanged: (value) => setState(() => zone = value),
///   items: const [
///     CivicSelectItem(value: 'a', label: 'Zone A: Old Town'),
///     CivicSelectItem(value: 'b', label: 'Zone B: Harbourside'),
///   ],
/// )
/// ```
class CivicSelect<T> extends StatefulWidget {
  /// A field to select one of the [items].
  const CivicSelect({
    super.key,
    required this.value,
    required this.onChanged,
    required this.items,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.hint,
    this.hintText,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The options, in order.
  final List<CivicSelectItem<T>> items;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// A widget as the label, instead of [labelText].
  final Widget? label;

  /// A widget as the help text, instead of [helperText].
  final Widget? helper;

  /// A widget as the error text, instead of [errorText]. When it isn't a
  /// [Text], set [errorText] too, for a screen reader.
  final Widget? error;

  /// Shown while nothing is selected.
  final String? hintText;

  /// A widget to show while nothing is selected, instead of [hintText].
  final Widget? hint;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Its style, over [CivicThemeData.selectStyle].
  final CivicStyle? style;

  @override
  State<CivicSelect<T>> createState() => _CivicSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(IterableProperty<CivicSelectItem<T>>('items', items))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicSelectState<T> extends State<CivicSelect<T>> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  CivicSelectItem<T>? get _chosen {
    for (final item in widget.items) {
      if (item.value == widget.value) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final enabled = widget.onChanged != null;
    final chosen = _chosen;
    final said = civicFieldText(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
    );
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final hint =
        widget.hint ??
        switch (widget.hintText) {
          final words? => Text(words),
          null => null,
        };
    return RawInputDecorator(
      labelText: said.label,
      helperText: said.helper,
      errorText: said.error,
      enabled: enabled,
      focusNode: _focus,
      builder: (context, parts) => CivicFieldFrame(
        parts: civicFieldSlots(
          context,
          parts,
          label: widget.label,
          helper: widget.helper,
          error: widget.error,
          focusNode: _focus,
        ),
        labelFocuses: true,
      ),
      child: civicWidthOf(
        RawStyleOf([widget.style, t.selectStyle], const {}),
        RawPopover(
          arrowKeyNavigation: true,
          semanticLabel: said.label,
          placement: const RawPopoverPlacement(
            gap: CivicSpacing.s8,
            preferredExtent: 240,
          ),
          // Down or Up on the field opens the list, as Enter and Space do.
          anchorBuilder: (context, anchor) => CallbackShortcuts(
            bindings: {
              for (final key in [
                LogicalKeyboardKey.arrowDown,
                LogicalKeyboardKey.arrowUp,
              ])
                SingleActivator(key): () {
                  if (enabled && !anchor.isOpen) anchor.open();
                },
            },
            child: RawButton(
              onPressed: enabled ? anchor.toggle : null,
              focusNode: _focus,
              autofocus: widget.autofocus,
              isError: wrong,
              expanded: anchor.isOpen,
              semanticValue: chosen?.label,
              mouseCursor: enabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              builder: (context, states, _) {
                final so = RawStyleOf([widget.style, t.selectStyle], states);
                final disabled = states.contains(WidgetState.disabled);
                final ink =
                    so.foregroundColor ??
                    (disabled ? t.textDisabled : t.textPrimary);
                final edge =
                    so.sideColor ??
                    (disabled
                        ? t.rule
                        : wrong
                        ? t.danger
                        : civicFieldEdgeColorOf(t, so));
                final height = civicGrownControlHeightOf(context, so);
                final outline = civicFieldOutline(t, so, most: height / 2);
                final direction = Directionality.of(context);
                // A keyboard focus rings it, and so do its open list and a
                // press held on it: a field takes its ring as the pointer
                // goes down, as a text field does.
                final ringed =
                    states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.pressed) ||
                    anchor.isOpen;
                return CivicSpringValue(
                  value: ringed ? 1 : 0,
                  role: CivicMotionRole.focus,
                  effects: true,
                  builder: (context, focus, _) => civicCast(
                    so.shadows,
                    outline ?? const RoundedRectangleBorder(),
                    CustomPaint(
                      painter: CivicWellPainter(
                        fill:
                            so.backgroundColor ??
                            (disabled ? t.disabledFill : t.background),
                        edgeColor: edge,
                        stateSide: civicSignalSide(t, so),
                        edge: civicFieldEdgeOf(t, so),
                        focus: focus,
                        focusColor: t.focus,
                        focusEdgeColor: t.border,
                        shape: outline,
                        textDirection: direction,
                      ),
                      child: SizedBox(
                        height: height,
                        child: Padding(
                          // The words stand where a text field's do, past the
                          // edge, so a form's answers line up down the page and
                          // the open list's words stand on them.
                          padding:
                              so.padding(direction) ??
                              EdgeInsetsDirectional.only(
                                start:
                                    civicFieldEdgeOf(t, so) + CivicSpacing.s12,
                                end: CivicSpacing.s8,
                              ),
                          child: Row(
                            spacing: CivicSpacing.s8,
                            children: [
                              Expanded(
                                child: RawCapCenter(
                                  capHeightFactor: context.civicText.capHeight,
                                  child: civicText(
                                    switch ((chosen, hint)) {
                                      (final item?, _) =>
                                        item.labelWidget ?? Text(item.label),
                                      (null, final shown?) => shown,
                                      (null, null) => const Text(''),
                                    },
                                    text.body
                                        .merge(so.textStyle)
                                        .copyWith(
                                          color: chosen == null
                                              ? t.textSecondary
                                              : ink,
                                        ),
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              CivicGlyph(
                                anchor.isOpen
                                    ? RawGlyph.collapse
                                    : RawGlyph.dropdown,
                                size: so.iconSize ?? 24,
                                color: ink,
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
          ),
          // The overlay sizes the list from its first frame: the field's
          // width, wider only for its longest item, up to 320 (a field wider
          // than that keeps its own), so it starts where the field starts and
          // never spans the screen. A longer item wraps.
          overlayBuilder: (context, info) => FadeTransition(
            opacity: info.animation.drive(_unit),
            child: _CivicSelectList<T>(
              field: [widget.style, t.selectStyle],
              items: widget.items,
              value: widget.value,
              maxHeight: info.maxSize.height,
              onChosen: (value) {
                info.close();
                widget.onChanged?.call(value);
              },
            ),
          ),
        ),
      ),
    );
  }

  static final Animatable<double> _unit = Animatable<double>.fromCallback(
    (v) => v.clamp(0.0, 1.0),
  );
}

class _CivicSelectList<T> extends StatefulWidget {
  const _CivicSelectList({
    required this.field,
    required this.items,
    required this.value,
    required this.maxHeight,
    required this.onChosen,
  });

  final List<CivicStyle?> field;
  final List<CivicSelectItem<T>> items;
  final T? value;
  final double maxHeight;
  final ValueChanged<T> onChosen;

  @override
  State<_CivicSelectList<T>> createState() => _CivicSelectListState<T>();
}

class _CivicSelectListState<T> extends State<_CivicSelectList<T>> {
  final List<FocusNode> _nodes = [];

  // Letters typed within a second of each other spell an answer's start.
  String _typed = '';
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_CivicSelectList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _typing?.cancel();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _sync() {
    while (_nodes.length < widget.items.length) {
      _nodes.add(FocusNode(debugLabel: 'CivicSelect answer'));
    }
    while (_nodes.length > widget.items.length) {
      _nodes.removeLast().dispose();
    }
  }

  void _reach(int i) {
    final node = _nodes[i];
    node.requestFocus();
    final at = node.context;
    if (at != null) Scrollable.ensureVisible(at, alignment: 0.5);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final char = event.character;
    final keys = HardwareKeyboard.instance;
    if (char == null ||
        char.length != 1 ||
        char.codeUnitAt(0) <= 0x20 ||
        char.codeUnitAt(0) == 0x7f ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    _typing?.cancel();
    _typing = Timer(const Duration(seconds: 1), () => _typed = '');
    final c = char.toLowerCase();
    _typed += c;
    // One letter again and again goes from one answer starting with it to
    // the next; letters that differ spell the start of one.
    final same = _typed.split('').every((x) => x == c);
    final start = same ? c : _typed;
    final items = widget.items;
    final current = _nodes.indexWhere((n) => n.hasFocus);
    final from = same || current < 0 ? current + 1 : current;
    for (var k = 0; k < items.length; k++) {
      final i = (from + k) % items.length;
      final item = items[i];
      if (item.enabled && item.label.toLowerCase().startsWith(start)) {
        _reach(i);
        break;
      }
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      child: CivicOptionSurface(
        field: widget.field,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++)
                  RawButton(
                    focusNode: _nodes[i],
                    // The answer chosen takes the keys as the list opens,
                    // and the popover keeps it in view.
                    autofocus:
                        items[i].enabled && items[i].value == widget.value,
                    onPressed: items[i].enabled
                        ? () => widget.onChosen(items[i].value)
                        : null,
                    selected: items[i].value == widget.value,
                    semanticLabel: items[i].label,
                    semanticSelected: items[i].value == widget.value,
                    excludeSemantics: true,
                    mouseCursor: items[i].enabled
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    builder: (context, states, _) => CivicListOption(
                      label: items[i].label,
                      labelWidget: items[i].labelWidget,
                      chosen: items[i].value == widget.value,
                      hovered: states.contains(WidgetState.hovered),
                      pressed: states.contains(WidgetState.pressed),
                      focused: states.contains(WidgetState.focused),
                      enabled: items[i].enabled,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
