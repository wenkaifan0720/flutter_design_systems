import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'row_face.dart';
import 'row_layout.dart';
import 'row_place.dart';

/// A row of a list, with a title, a second line, and something at its start and
/// its end. For a row with a switch, use [NothingListTile.toggle].
///
/// ```dart
/// NothingListTile(
///   title: const Text('Proof the studio map'),
///   subtitle: const Text('Open studio'),
///   trailing: const Text('2h'),
///   onTap: openTask,
/// )
/// ```
///
/// {@category Containers}
class NothingListTile extends StatelessWidget {
  /// A row with [title].
  const NothingListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : value = null,
       onChanged = null,
       isMain = false;

  /// A row with a switch. A press anywhere on it changes the switch; with
  /// [onTap], a press on the text calls that instead.
  ///
  /// With [isMain] it is the switch that a whole page is about, on a card above
  /// the groups.
  ///
  /// ```dart
  /// NothingListTile.toggle(
  ///   title: const Text('Reminders'),
  ///   value: reminders,
  ///   onChanged: (next) => setState(() => reminders = next),
  /// )
  /// ```
  const NothingListTile.toggle({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required bool this.value,
    required this.onChanged,
    this.onTap,
    this.isMain = false,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : trailing = null,
       onLongPress = null,
       selected = false,
       enabled = true;

  /// The title.
  final Widget title;

  /// The second line.
  final Widget? subtitle;

  /// What is before the title, such as an icon or a picture.
  final Widget? leading;

  /// What is at the end, such as a switch or a value.
  final Widget? trailing;

  /// Called when pressed; null: it can't be pressed.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether its switch is on; null for a row without a switch.
  final bool? value;

  /// Called with the new value of its switch; null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Whether it is the switch that the page is about.
  final bool isMain;

  /// Whether it is the chosen one.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; null reads the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [NothingThemeData.listTileStyle]: the background, the
  /// text, the icons, the corners, the space inside, the smallest size and the
  /// mouse cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).listTileStyle];
    if (value case final on?) {
      if (onTap == null) return _switches(context, layers, on);
      return _split(
        context,
        layers,
        NothingSwitch(value: on, onChanged: onChanged, semanticLabel: _name),
      );
    }
    if (trailing case final NothingSwitch end when onTap != null) {
      return _split(context, layers, end);
    }
    if (onTap == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          context,
          NothingPart(context, layers, {
            if (selected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      // A control at the row's end, such as its menu, is reached apart from it.
      mergeSemantics: trailing == null,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: NothingPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) {
        final row = _row(context, NothingPart(context, layers, states));
        // A row is as tall as a finger needs; what makes a target larger would
        // make one node of the row and its control.
        return trailing == null ? NothingPressable(child: row) : row;
      },
    );
  }

  // What a screen reader calls the switch.
  String? get _name =>
      semanticLabel ??
      switch (title) {
        Text(:final data?) => data,
        _ => null,
      };

  // The whole row is the switch.
  Widget _switches(BuildContext context, List<NothingStyle?> layers, bool on) {
    final change = onChanged;
    final switchStyle = NothingTheme.of(context).switchStyle;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!on),
      checked: on,
      selected: on,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: NothingPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) => NothingPressable(
        child: _row(
          context,
          NothingPart(
            context,
            layers,
            states.difference(const {WidgetState.selected}),
          ),
          end: nothingSwitchFace(
            context,
            NothingPart(context, [
              switchStyle,
            ], states.difference(const {WidgetState.focused})),
            value: on,
            onChanged: change,
          ),
        ),
      ),
    );
  }

  // The words are one button, [control] another, a line between them.
  Widget _split(
    BuildContext context,
    List<NothingStyle?> layers,
    Widget control,
  ) {
    final part = NothingPart(context, layers, {
      if (!enabled) WidgetState.disabled,
    });
    final c = part.colors;
    final place = NothingRowPlace.maybeOf(context)?.resolve(part.direction);
    final all =
        place ??
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.group);
    final ltr = part.direction == TextDirection.ltr;
    // What a finger's target takes on either side of the switch.
    final spare = math.max(
      0.0,
      (RawTapTargets.of(context).sizeOn().width - 40) / 2,
    );
    final chosen = selected ? _chosenFill(context, layers) : null;
    return NothingSurface(
      face: NothingFace(
        fill:
            chosen ??
            (isMain
                ? part.look.backgroundColor ?? c.plate
                : c.card.withValues(alpha: 0)),
        corners: all,
      ),
      child: Row(
        children: [
          Expanded(
            child: RawButton(
              onPressed: enabled ? onTap : null,
              onLongPress: enabled ? onLongPress : null,
              selected: selected,
              semanticSelected: selected ? true : null,
              semanticLabel: semanticLabel,
              focusNode: focusNode,
              statesController: statesController,
              mouseCursor: NothingPart.cursor(layers, enabled: enabled),
              builder: (context, states, _) => NothingPressable(
                child: _row(
                  context,
                  NothingPart(context, layers, states),
                  corners: ltr
                      ? BorderRadius.horizontal(left: all.topLeft)
                            .copyWith(bottomLeft: all.bottomLeft)
                      : BorderRadius.horizontal(right: all.topRight)
                            .copyWith(bottomRight: all.bottomRight),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 1,
            height: 26,
            child: ColoredBox(
              color: isMain
                  ? c.onPlate.withValues(alpha: 0.2)
                  : selected
                  ? c.onMain.withValues(alpha: 0.34)
                  : c.rim,
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: math.max(0, 20 - spare),
              end: math.max(0, 16 - spare),
            ),
            child: NothingTurn(
              part: part,
              on: selected,
              builder: (context, _, on) => NothingOnFill(
                fill: on ? _chosenFill(context, layers) : null,
                ink: c.onMain,
                child: control,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // What the chosen row is filled with at rest.
  Color _chosenFill(BuildContext context, List<NothingStyle?> layers) {
    final part = NothingPart(context, layers, {
      WidgetState.selected,
      if (!enabled) WidgetState.disabled,
    });
    return part.look.backgroundColor ?? part.colors.main;
  }

  Widget _row(
    BuildContext context,
    NothingPart part, {
    Widget? end,
    BorderRadius? corners,
  }) {
    final c = part.colors;
    final least = part.look.minimumSize;
    final two = subtitle != null;
    final face = nothingRowFace(part, selected: selected);
    return part.surface(
      face.copyWith(
        fill: isMain ? part.overSolid(c.plate) : null,
        corners:
            corners ??
            NothingRowPlace.maybeOf(context)?.resolve(part.direction),
      ),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight:
              least?.height ??
              (isMain
                  ? part.isCompact
                        ? 56
                        : 76
                  : two
                  ? part.tallRowHeight
                  : part.rowHeight),
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(
              horizontal: 16,
              vertical: two && !part.isCompact ? 14 : 9,
            ),
          ),
          child: NothingTurn(
            part: part,
            on: selected,
            builder: (context, part, on) =>
                _content(part, on, end ?? (corners == null ? trailing : null)),
          ),
        ),
      ),
    );
  }

  // The words and signs of a row that is chosen when [on].
  Widget _content(NothingPart part, bool on, Widget? after) {
    final c = part.colors;
    final type = part.type;
    final first = isMain
        ? c.onPlate
        : on
        ? c.onMain
        : c.ink;
    final second = isMain || on ? first.withValues(alpha: 0.76) : part.quietInk;
    final quiet = part.isDisabled
        ? second.withValues(alpha: second.a * 0.38)
        : second;
    return IconTheme.merge(
      data: IconThemeData(
        color: part.iconInk(first),
        size: part.look.iconSize ?? part.iconSize,
      ),
      child: NothingOnFill(
        fill: on ? part.look.backgroundColor ?? c.main : null,
        ink: part.look.foregroundColor ?? first,
        child: NothingRowLayout(
          lead: leading,
          words: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DefaultTextStyle(
                style: part.text(type.body, part.ink(first)),
                child: title,
              ),
              if (subtitle case final line?)
                Padding(
                  padding: EdgeInsets.only(top: part.isCompact ? 1 : 2.5),
                  child: DefaultTextStyle(
                    style: type.secondary.copyWith(color: quiet),
                    child: line,
                  ),
                ),
            ],
          ),
          end: after == null
              ? null
              : DefaultTextStyle(
                  style: type.secondary.copyWith(
                    color: quiet,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  child: after,
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(FlagProperty('isMain', value: isMain, ifTrue: 'main'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
