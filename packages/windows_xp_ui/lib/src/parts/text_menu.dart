import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';
import 'menu.dart';

/// The menu of a text field. On a desktop it is a list at the pointer with Undo,
/// Cut, Copy, Paste, Delete and Select All, grey when there is nothing for them
/// to do. On a phone it is a bar above the selected text with what can be done.
///
/// [WinXpTextField] already has it. For another field, give it as the
/// `contextMenuBuilder`:
///
/// ```dart
/// RawTextField(contextMenuBuilder: WinXpTextContextMenu.editable)
/// ```
///
/// {@category Forms}
class WinXpTextContextMenu extends StatelessWidget {
  /// A menu with [buttonItems] at [anchors].
  const WinXpTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
    this.style,
  });

  /// The place of the selection or of the pointer.
  final TextSelectionToolbarAnchors anchors;

  /// The commands. On a desktop one without an `onPressed` is grey.
  final List<ContextMenuButtonItem> buttonItems;

  /// Its style, over [WinXpThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a command under the pointer.
  final WinXpStyle? style;

  /// The menu of the field of [editableTextState], for its `contextMenuBuilder`.
  ///
  /// Undo is there when the field has an `undoController`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => WinXpTextContextMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: switch (RawPlatformScope.of(context)) {
      TargetPlatform.android ||
      TargetPlatform.fuchsia ||
      TargetPlatform.iOS => editableTextState.contextMenuButtonItems,
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows => _commandsOf(context, editableTextState),
    },
  );

  static List<ContextMenuButtonItem> _commandsOf(
    BuildContext context,
    EditableTextState field,
  ) {
    const cause = SelectionChangedCause.toolbar;
    final value = field.textEditingValue, selection = value.selection;
    final selected = selection.isValid && !selection.isCollapsed;
    final shown = selected && !field.widget.obscureText;
    final writes = !field.widget.readOnly;
    final undo = field.widget.undoController;
    return [
      if (undo != null)
        ContextMenuButtonItem(
          label: RawWidgetsLocalizations.of(context).undoButtonLabel,
          onPressed: undo.value.canUndo
              ? () {
                  undo.undo();
                  field.hideToolbar();
                }
              : null,
        ),
      ContextMenuButtonItem(
        type: ContextMenuButtonType.cut,
        onPressed: shown && writes ? () => field.cutSelection(cause) : null,
      ),
      ContextMenuButtonItem(
        type: ContextMenuButtonType.copy,
        onPressed: shown ? () => field.copySelection(cause) : null,
      ),
      ContextMenuButtonItem(
        type: ContextMenuButtonType.paste,
        onPressed: field.pasteEnabled ? () => field.pasteText(cause) : null,
      ),
      ContextMenuButtonItem(
        type: ContextMenuButtonType.delete,
        onPressed: selected && writes
            ? () {
                field
                  ..userUpdateTextEditingValue(
                    value.replaced(selection, ''),
                    cause,
                  )
                  ..hideToolbar();
              }
            : null,
      ),
      ContextMenuButtonItem(
        type: ContextMenuButtonType.selectAll,
        onPressed:
            value.text.isEmpty ||
                selection.start == 0 && selection.end == value.text.length
            ? null
            : () {
                field
                  ..selectAll(cause)
                  ..hideToolbar();
              },
      ),
    ];
  }

  // The commands in English with their access keys.
  static const Map<String, String> _letters = {
    'Undo': '&Undo',
    'Cut': 'Cu&t',
    'Copy': '&Copy',
    'Paste': '&Paste',
    'Delete': '&Delete',
    'Select all': 'Select &All',
    'Select All': 'Select &All',
  };

  // Which of the groups, with a line between them, a command is in.
  static int _groupOf(RawTextSelectionMenuItem item, {required String undo}) =>
      switch (item.type) {
        ContextMenuButtonType.custom when item.label == undo => 0,
        ContextMenuButtonType.cut ||
        ContextMenuButtonType.copy ||
        ContextMenuButtonType.paste ||
        ContextMenuButtonType.delete => 1,
        ContextMenuButtonType.selectAll => 2,
        _ => 3,
      };

  @override
  Widget build(BuildContext context) {
    final undo = RawWidgetsLocalizations.of(context).undoButtonLabel;
    final menu = RawTextSelectionMenu(
      anchors: anchors,
      buttonItems: buttonItems,
      builder: (context, menu) => switch (menu.layout) {
        RawTextSelectionMenuLayout.bar => _Bar(items: menu.items, style: style),
        RawTextSelectionMenuLayout.list => WinXpFieldMenu(
          style: style,
          entries: [
            for (final (index, item) in menu.items.indexed) ...[
              if (index > 0 &&
                  _groupOf(item, undo: undo) !=
                      _groupOf(menu.items[index - 1], undo: undo))
                const WinXpMenuEntry.divider(),
              WinXpMenuEntry(
                label: _letters[item.label] ?? item.label.replaceAll('&', '&&'),
                onPressed: item.onPressed,
              ),
            ],
          ],
        ),
      },
    );
    return switch (RawPlatformScope.of(context)) {
      TargetPlatform.android ||
      TargetPlatform.fuchsia ||
      TargetPlatform.iOS => menu,
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows => _Unfaded(child: menu),
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('buttonItems', buttonItems.length))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [child], the menu of [field], in its own size: it follows the text,
/// which is laid out in device pixels and made smaller.
Widget winXpUnscaledMenu(EditableTextState field, Widget child) {
  final text = field.renderEditable;
  if (!text.attached) return child;
  final toScreen = text.getTransformTo(null);
  final origin = MatrixUtils.transformPoint(toScreen, Offset.zero);
  final follows = toScreen.clone()
    ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  final undo = follows.isIdentity() ? null : Matrix4.tryInvert(follows);
  return undo == null ? child : Transform(transform: undo, child: child);
}

// Flutter fades the menu of a field in. This draws [child] over it instead, so
// that it is never seen through.
class _Unfaded extends StatefulWidget {
  const _Unfaded({required this.child});

  final Widget child;

  @override
  State<_Unfaded> createState() => _UnfadedState();
}

class _UnfadedState extends State<_Unfaded> {
  final OverlayPortalController _portal = OverlayPortalController()..show();

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    // A click in it is one in the field, as in the menu that Flutter places.
    overlayChildBuilder: (context) => TapRegion(
      groupId: SelectableRegion,
      child: TextFieldTapRegion(child: widget.child),
    ),
  );
}

// The menu of a phone: a bar of words.
class _Bar extends StatelessWidget {
  const _Bar({required this.items, required this.style});

  final List<RawTextSelectionMenuItem> items;
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([style, theme.menuStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    Widget turn(VoidCallback onPressed, {required bool forward}) => _BarButton(
      label: forward ? words.nextPageTooltip : words.previousPageTooltip,
      isForward: forward,
      onPressed: onPressed,
      style: style,
    );
    final bar = WinXpPaint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.field,
        )
        ..outline(0, 0, canvas.width, canvas.height, c.line),
      child: winXpPadding(
        context,
        RawTextSelectionMenuBar(
          previousBuilder: (context, onPressed) =>
              turn(onPressed, forward: false),
          nextBuilder: (context, onPressed) => turn(onPressed, forward: true),
          motion: RawMotion.none,
          children: [
            for (final item in items)
              _BarButton(
                label: item.label,
                onPressed: item.onPressed,
                style: style,
              ),
          ],
        ),
        start: 3,
        top: 3,
        end: 3,
        bottom: 3,
      ),
    );
    // Clear of the edge of the field and of the handle over the text.
    return winXpPadding(context, bar, bottom: 10);
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.label,
    this.isForward,
    required this.onPressed,
    required this.style,
  });

  final String label;

  // Whether it has an arrow to the next commands, or to those before, in place of
  // its label; null for none.
  final bool? isForward;
  final VoidCallback? onPressed;
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    mouseCursor: SystemMouseCursors.basic,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final theme = WinXpTheme.of(context);
      final c = theme.colors;
      final look = WinXpStyleOf([style, theme.menuStyle], states);
      final words = look.text(theme.textTheme.body);
      final lit =
          states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused);
      final ink = states.contains(WidgetState.disabled)
          ? c.disabledText
          : look.foregroundColor ?? (lit ? c.onSelection : c.text);
      final height = winXpRowHeight(context, 4 + winXpLineOf(context, words));
      final isForward = this.isForward;
      return WinXpPaint(
        minSize: (height, height),
        painter: (canvas) {
          if (lit) {
            canvas.rect(
              0,
              0,
              canvas.width,
              canvas.height,
              look.backgroundColor ?? c.selection,
            );
          }
          if (isForward != null) {
            canvas.surface(
              winXpSubmenuSign(ink, isBack: !isForward),
              area: (
                x: (canvas.width - 4) ~/ 2,
                y: (canvas.height - 7) ~/ 2,
                w: 4,
                h: 7,
              ),
            );
          }
        },
        child: isForward != null
            ? null
            : IntrinsicWidth(
                child: winXpPadding(
                  context,
                  winXpLabel(
                    context,
                    Text(label),
                    style: words,
                    color: ink,
                    alignment: Alignment.center,
                  ),
                  start: 12,
                  end: 12,
                ),
              ),
      );
    },
  );
}
