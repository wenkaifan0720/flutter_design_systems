/// A button with a second one beside it, which opens a menu with more to do.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'localizations.dart';
import 'menu_row.dart';
import 'motion.dart' show RawMotion;
import 'open_request.dart';
import 'pressable.dart';

/// An item in the menu of a [RawSplitButton].
///
/// {@category Controls}
@immutable
class RawSplitAction {
  /// An item with the name [label].
  const RawSplitAction({
    required this.label,
    required this.onPressed,
    this.labelWidget,
    this.leading,
    this.checked,
    this.data,
  });

  /// The name, also for a screen reader.
  final String label;

  /// Shown in place of [label]; null shows [label]. A screen reader still reads
  /// [label].
  final Widget? labelWidget;

  /// Shown before the label, such as an icon; null for none.
  final Widget? leading;

  /// Called when it is pressed, as the menu closes; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is checked, for an item that turns something on and off; null
  /// for one without a check.
  final bool? checked;

  /// Whether it can be pressed.
  bool get enabled {
    return onPressed != null;
  }

  /// Anything else your builder needs to draw it.
  final Object? data;
}

/// One of the two buttons of a [RawSplitButton].
///
/// {@category Controls}
enum RawSplitPart {
  /// The button that does what the label says.
  main,

  /// The button that opens the menu.
  toggle,
}

/// What [RawSplitButton.buttonBuilder] gets to draw one of the two buttons.
///
/// {@category Controls}
@immutable
class RawSplitButtonDetails {
  /// Made by the split button.
  const RawSplitButtonDetails({
    required this.part,
    required this.states,
    required this.isOpen,
    this.labelWidget,
  });

  /// Which of the two buttons it is.
  final RawSplitPart part;

  /// The button's states. The main button is [WidgetState.selected] while
  /// [RawSplitButton.selected], the one that opens the menu while it is open.
  final Set<WidgetState> states;

  /// Whether the menu is open.
  final bool isOpen;

  /// The [RawSplitButton.labelWidget]; null for the button that opens the menu.
  final Widget? labelWidget;
}

/// Builds one of the two buttons of a [RawSplitButton].
///
/// {@category Controls}
typedef RawSplitButtonBuilder = Widget Function(
  BuildContext context,
  RawSplitButtonDetails details,
);

/// A button with a second one beside it that opens a menu of [actions], such as
/// "Save" with "Save as…" in the menu.
///
/// Down on either button opens the menu too.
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
  /// A split button with the name [label].
  const RawSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    required this.buttonBuilder,
    required this.itemBuilder,
    required this.surfaceBuilder,
    this.selected,
    this.menuLabel,
    this.layoutBuilder,
    this.minimumSize = const Size(40, 40),
    this.controller,
    this.placement = const RawPopoverPlacement(align: RawPopoverAlign.end),
    this.highlightFollowsPointer = true,
    this.labelWidget,
    this.mouseCursor,
    this.onOpenChangeRequested,
    this.motion,
    this.closeMotion,
  });

  /// The name of the main button.
  final String label;

  /// Called when the main button is pressed; null disables that button, but not
  /// the menu.
  final VoidCallback? onPressed;

  /// Whether the main button is on, for one that turns something on and off,
  /// such as a list with the kinds of list in the menu. Change it in
  /// [onPressed]. Null is a button that isn't on or off.
  final bool? selected;

  /// The items of the menu. Without any, the button for the menu is disabled.
  final List<RawSplitAction> actions;

  /// Shown in place of [label], through [RawSplitButtonDetails.labelWidget];
  /// null shows [label]. A screen reader still reads [label].
  final Widget? labelWidget;

  /// The mouse cursor over the buttons and the menu items; a
  /// [WidgetStateMouseCursor] can differ by state. Null uses the click cursor
  /// over what can be pressed.
  final MouseCursor? mouseCursor;

  /// Builds each of the two buttons.
  final RawSplitButtonBuilder buttonBuilder;

  /// Builds an item of the menu.
  final Widget Function(
    BuildContext context,
    RawSplitAction action,
    Set<WidgetState> states,
  )
  itemBuilder;

  /// Builds the surface of the menu round its `items`.
  final Widget Function(
    BuildContext context,
    RawPopoverInfo info,
    List<Widget> items,
  )
  surfaceBuilder;

  /// The name of the button for the menu, for a screen reader; null uses
  /// [RawWidgetsLocalizations.splitButtonMenuLabel].
  final String? menuLabel;

  /// Lays out the two buttons; null puts them in a row.
  final Widget Function(BuildContext context, Widget main, Widget toggle)?
  layoutBuilder;

  /// The smallest tap target of each button.
  final Size minimumSize;

  /// Opens and closes the menu from outside; null creates a controller.
  final MenuController? controller;

  /// Where the menu opens; by default below the buttons, with their ends in
  /// line. It is at least as wide as the two buttons.
  final RawPopoverPlacement placement;

  /// Whether the item under the pointer takes the keyboard focus, so that only
  /// one is highlighted: [WidgetState.hovered] after the pointer moved,
  /// [WidgetState.focused] after a key.
  final bool highlightFollowsPointer;

  /// Asked before the user opens or closes it; return false to refuse. Null
  /// allows everything. A refused item still runs its command. The [controller]
  /// doesn't ask.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  /// How the menu opens and closes, as [RawPopover.motion]. [surfaceBuilder]
  /// draws it with [RawPopoverInfo.animation].
  final RawMotion? motion;

  /// How the menu closes; null uses [motion].
  final RawMotion? closeMotion;

  @override
  Widget build(BuildContext context) {
    return RawPopover(
      motion: motion,
      closeMotion: closeMotion,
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

        final onPressed = this.onPressed;
        final main = RawButton(
          // In the menu's own area, its press is none beside the menu.
          onPressed: onPressed == null
              ? null
              : () {
                  if (anchor.isOpen) anchor.close();
                  onPressed();
                },
          onKeyEvent: open,
          minimumSize: minimumSize,
          mouseCursor: mouseCursor,
          selected: selected ?? false,
          semanticSelected: selected,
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
              checked: a.checked,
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
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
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
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      );
  }
}
