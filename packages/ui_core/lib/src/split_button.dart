/// A split button, headless: a main action and, beside it, a toggle that
/// opens a menu of the others (a [RawPopover] with arrow keys).
/// Both halves are tab stops; Down (with Alt or without) on either half
/// opens the menu at its first item; Escape closes it and focus goes back
/// to the half that opened it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'internal/menu_items.dart';
import 'localizations.dart';
import 'open_request.dart';
import 'pressable.dart';

/// An action in a split button's menu.
///
/// {@category Controls}
@immutable
class RawSplitAction {
  /// An action [label]led, that [onPressed] runs; null disables it.
  const RawSplitAction({
    required this.label,
    required this.onPressed,
    this.labelWidget,
    this.leading,
    this.data,
  });

  /// Its name: what the menu shows when [labelWidget] is null, and what
  /// type-ahead matches.
  final String label;

  /// What the design system paints in place of [label]; null: [label].
  /// [label] stays its name and what type-ahead matches.
  final Widget? labelWidget;

  /// What the design system paints before the label (an icon); null: none.
  final Widget? leading;

  /// Runs it, after the menu closed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it can be pressed: it has [onPressed].
  bool get enabled {
    return onPressed != null;
  }

  /// Anything the design system needs to paint it (an icon).
  final Object? data;
}

/// Which part of a split button a builder paints.
///
/// {@category Controls}
enum RawSplitPart {
  /// The main action.
  main,

  /// The toggle that opens the menu.
  toggle,
}

/// What [RawSplitButton.buttonBuilder] paints a split button's half from.
///
/// {@category Controls}
@immutable
class RawSplitButtonDetails {
  /// The half's state; the button makes it.
  const RawSplitButtonDetails({
    required this.part,
    required this.states,
    required this.isOpen,
    this.labelWidget,
  });

  /// Which half: the main action or the toggle.
  final RawSplitPart part;

  /// The half's pressable states; the toggle is [WidgetState.selected] while
  /// the menu shows.
  final Set<WidgetState> states;

  /// Whether the menu shows.
  final bool isOpen;

  /// The main half's [RawSplitButton.labelWidget]; null on the toggle.
  final Widget? labelWidget;
}

/// Paints a split button's half from its [RawSplitButtonDetails].
///
/// {@category Controls}
typedef RawSplitButtonBuilder = Widget Function(
  BuildContext context,
  RawSplitButtonDetails details,
);

/// A main action with a menu of [actions] beside it.
///
/// ```dart
/// RawSplitButton(
///   label: 'Save',
///   onPressed: () {},
///   actions: [RawSplitAction(label: 'Save as', onPressed: () {})],
///   buttonBuilder: (context, details) => Text(details.part.name),
///   itemBuilder: (context, action, states) => Text(action.label),
///   surfaceBuilder: (context, info, items) =>
///       Column(mainAxisSize: MainAxisSize.min, children: items),
/// )
/// ```
///
/// {@category Controls}
class RawSplitButton extends StatelessWidget {
  /// A split button whose main action is [onPressed].
  const RawSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    required this.buttonBuilder,
    required this.itemBuilder,
    required this.surfaceBuilder,
    this.menuLabel,
    this.layoutBuilder,
    this.minimumSize = const Size(40, 40),
    this.controller,
    this.placement = const RawPopoverPlacement(align: RawPopoverAlign.end),
    this.highlightFollowsPointer = true,
    this.labelWidget,
    this.mouseCursor,
    this.onOpenChangeRequested,
  });

  /// The main action's name.
  final String label;

  /// The main action. Null disables the main half, which leaves the focus
  /// order and reads as disabled; the menu half stays.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<RawSplitAction> actions;

  /// What the design system paints in place of [label] on the main half,
  /// given to [buttonBuilder] as [RawSplitButtonDetails.labelWidget]; null:
  /// the design system's own. [label] stays the main action's name.
  final Widget? labelWidget;

  /// The cursor over either half and the menu's items; a
  /// [WidgetStateMouseCursor] resolves per state. Null: a click cursor over
  /// what presses, the one under it over what does not.
  final MouseCursor? mouseCursor;

  /// Paints a half, from which half it is, its states and whether the menu
  /// shows.
  final RawSplitButtonBuilder buttonBuilder;

  /// Paints a menu item.
  final Widget Function(
    BuildContext context,
    RawSplitAction action,
    Set<WidgetState> states,
  )
  itemBuilder;

  /// Paints the menu's panel around its `items`.
  final Widget Function(
    BuildContext context,
    RawPopoverInfo info,
    List<Widget> items,
  )
  surfaceBuilder;

  /// What a screen reader calls the toggle; null:
  /// [RawWidgetsLocalizations.splitButtonMenuLabel].
  final String? menuLabel;

  /// Lays out the two halves; null: a row.
  final Widget Function(BuildContext context, Widget main, Widget toggle)?
  layoutBuilder;

  /// Each half's least target.
  final Size minimumSize;

  /// The menu's controller; null: its own.
  final MenuController? controller;

  /// Where the menu opens relative to both halves of the button. Its trailing
  /// edge aligns with the button by default. The menu is at least as wide
  /// as the button when the screen has room.
  final RawPopoverPlacement placement;

  /// Whether a pointer over a menu item moves keyboard focus there; true by
  /// default, as `RawMenuBar.highlightFollowsPointer`: one item highlighted,
  /// the current one (hovered when the pointer moved last, focused when the
  /// keyboard did), and none once the pointer leaves the menu. A menu a click
  /// opened highlights none until the pointer or a key picks one.
  final bool highlightFollowsPointer;

  /// Asked before a person opens or closes the menu, with what asked: the
  /// toggle's press or Down ([RawOpenChangeReason.anchor]), an action's row
  /// ([RawOpenChangeReason.itemPress]: refused, the menu stays open and the
  /// action still runs), Escape, a press outside and Android's back, as
  /// [RawPopover.onOpenChangeRequested]. Null, the default: nothing is asked.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  Widget build(BuildContext context) {
    return RawPopover(
      controller: controller,
      trigger: RawPopoverTrigger.manual,
      arrowKeyNavigation: true,
      onOpenChangeRequested: onOpenChangeRequested,
      semanticLabel:
          menuLabel ?? RawWidgetsLocalizations.of(context).splitButtonMenuLabel,
      placement: placement,
      anchorBuilder: (context, anchor) {
        KeyEventResult open(FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.arrowDown &&
              !anchor.isOpen) {
            anchor.open();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        }

        final main = RawButton(
          onPressed: onPressed,
          onKeyEvent: open,
          minimumSize: minimumSize,
          mouseCursor: mouseCursor,
          semanticLabel: label,
          excludeSemantics: true,
          builder: (context, states, _) => buttonBuilder(
            context,
            RawSplitButtonDetails(
              part: RawSplitPart.main,
              states: states,
              isOpen: anchor.isOpen,
              labelWidget: labelWidget,
            ),
          ),
        );
        final toggle = RawButton(
          onPressed: actions.isEmpty ? null : anchor.toggle,
          onKeyEvent: open,
          minimumSize: minimumSize,
          mouseCursor: mouseCursor,
          selected: anchor.isOpen,
          expanded: anchor.isOpen,
          semanticLabel:
              menuLabel ??
              RawWidgetsLocalizations.of(context).splitButtonMenuLabel,
          excludeSemantics: true,
          builder: (context, states, _) => buttonBuilder(
            context,
            RawSplitButtonDetails(
              part: RawSplitPart.toggle,
              states: states,
              isOpen: anchor.isOpen,
            ),
          ),
        );
        return layoutBuilder?.call(context, main, toggle) ??
            Row(mainAxisSize: MainAxisSize.min, children: [main, toggle]);
      },
      overlayBuilder: (context, info) => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: info.anchorRect.width.clamp(0.0, info.maxSize.width),
        ),
        child: surfaceBuilder(context, info, [
          for (final a in actions)
            RawMenuRow(
              highlightFollowsPointer: highlightFollowsPointer,
              mouseCursor: mouseCursor,
              onPressed: a.enabled
                  ? () {
                      info.closeFor(RawOpenChangeReason.itemPress);
                      a.onPressed?.call();
                    }
                  : null,
              semanticLabel: a.label,
              builder: (context, states) => itemBuilder(context, a, states),
            ),
        ]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<RawSplitAction>('actions', actions))
      ..add(
        ObjectFlagProperty<RawSplitButtonBuilder>.has(
          'buttonBuilder',
          buttonBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawSplitAction action,
            Set<WidgetState> states,
          )
        >.has('itemBuilder', itemBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawPopoverInfo info,
            List<Widget> items,
          )
        >.has('surfaceBuilder', surfaceBuilder),
      )
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'labelWidget',
          labelWidget,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawPopoverPlacement>(
          'placement',
          placement,
          defaultValue: const RawPopoverPlacement(align: RawPopoverAlign.end),
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Widget main, Widget toggle)
        >.has('layoutBuilder', layoutBuilder),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'minimumSize',
          minimumSize,
          defaultValue: const Size(40, 40),
        ),
      )
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifFalse: 'highlight stays with the keys',
        ),
      )
      ..add(
        ObjectFlagProperty<RawOpenChangeRequestCallback>.has(
          'onOpenChangeRequested',
          onOpenChangeRequested,
        ),
      );
  }
}
