import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';

/// The menu of a text field. On a desktop it is a list at the pointer with Undo,
/// Cut, Copy, Paste, Delete and Select All, grey when there is nothing for them
/// to do. On a phone it is a bar above the selected text with what can be done.
///
/// [Win95TextField] already has it. For another field, give it as the
/// `contextMenuBuilder`:
///
/// ```dart
/// RawTextField(contextMenuBuilder: Win95TextContextMenu.editable)
/// ```
///
/// {@category Forms}
class Win95TextContextMenu extends StatelessWidget {
  /// A menu with [buttonItems] at [anchors].
  const Win95TextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
    this.style,
  });

  /// The place of the selection or of the pointer.
  final TextSelectionToolbarAnchors anchors;

  /// The commands. On a desktop one without an `onPressed` is grey.
  final List<ContextMenuButtonItem> buttonItems;

  /// Its style, over [Win95ThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a command under the pointer.
  final Win95Style? style;

  /// The menu of the field of [editableTextState], for its `contextMenuBuilder`.
  ///
  /// Undo is there when the field has an `undoController`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => Win95TextContextMenu(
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
        RawTextSelectionMenuLayout.list => Win95FieldMenu(
          style: style,
          entries: [
            for (final (index, item) in menu.items.indexed) ...[
              if (index > 0 &&
                  _groupOf(item, undo: undo) !=
                      _groupOf(menu.items[index - 1], undo: undo))
                const Win95MenuEntry.divider(),
              Win95MenuEntry(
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// Shows [child], the menu of [field], in its own size: it follows the text,
/// which is laid out in device pixels and made smaller.
Widget win95UnscaledMenu(EditableTextState field, Widget child) {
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

// The menu of a phone: a raised bar of flat buttons.
class _Bar extends StatelessWidget {
  const _Bar({required this.items, required this.style});

  final List<RawTextSelectionMenuItem> items;
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.menuStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    Widget turn(VoidCallback onPressed, {required bool forward}) => _BarButton(
      label: forward ? words.nextPageTooltip : words.previousPageTooltip,
      arrow: forward ? _forward : _back,
      onPressed: onPressed,
      style: style,
    );
    final bar = Win95Paint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.face,
        )
        ..edge(Win95Edge.window, c),
      child: win95Padding(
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
    return win95Padding(context, bar, bottom: 10);
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.label,
    this.arrow,
    required this.onPressed,
    required this.style,
  });

  final String label;

  // What it shows in place of its label.
  final Win95Bitmap? arrow;
  final VoidCallback? onPressed;
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    mouseCursor: SystemMouseCursors.basic,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final theme = Win95Theme.of(context);
      final c = theme.colors;
      final look = Win95StyleOf([style, theme.menuStyle], states);
      final words = look.text(theme.textTheme.body);
      final lit =
          states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused);
      final ink = states.contains(WidgetState.disabled)
          ? c.disabledText
          : look.foregroundColor ?? (lit ? c.onSelection : c.text);
      final height = win95RowHeight(context, 4 + win95LineOf(context, words));
      final arrow = this.arrow;
      return Win95Paint(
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
          if (arrow != null) {
            canvas.bitmap(
              arrow,
              (canvas.width - arrow.width) ~/ 2,
              (canvas.height - arrow.height) ~/ 2,
              ink,
              directional: true,
            );
          }
        },
        child: arrow != null
            ? null
            : IntrinsicWidth(
                child: win95Padding(
                  context,
                  win95Label(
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

final Win95Bitmap _forward = Win95Bitmap(const [
  '#...',
  '##..',
  '###.',
  '####',
  '###.',
  '##..',
  '#...',
]);
final Win95Bitmap _back = Win95Bitmap(const [
  '...#',
  '..##',
  '.###',
  '####',
  '.###',
  '..##',
  '...#',
]);

/// The handles at the ends of selected text on a phone: the thumb of a
/// [Win95Slider] in the colour of the selection.
///
/// [Win95TextField] already has them. For another field, give them as the
/// `selectionControls`:
///
/// ```dart
/// RawTextField(selectionControls: Win95TextSelectionControls.of(context))
/// ```
///
/// {@category Forms}
abstract final class Win95TextSelectionControls {
  /// The handles for the platform of [context]. A desktop has none.
  static TextSelectionControls of(BuildContext context) =>
      win95SelectionControls(context);
}

/// The handles for a text that is drawn [scale] times as large as it is laid
/// out.
TextSelectionControls win95SelectionControls(
  BuildContext context, {
  double scale = 1,
}) {
  final grid = Win95Grid.of(context);
  final platform = RawPlatformScope.of(context);
  return switch (platform) {
    TargetPlatform.android ||
    TargetPlatform.fuchsia => _Handles(grid, scale, startAbove: false),
    TargetPlatform.iOS => _Handles(grid, scale, startAbove: true),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => RawTextSelectionControls.platform(platform),
  };
}

// A thumb that points up at the end of the text above it, and one that points
// down: the letters are those of the slider's.
final Map<String, Win95Bitmap> _up = Win95Bitmap.layers(const [
  '.....w.....',
  '....wlk....',
  '...wlfsk...',
  '..wlfffsk..',
  '.wlfffffsk.',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wsssssssssk',
  'kkkkkkkkkkk',
]);
final Map<String, Win95Bitmap> _down = Win95Bitmap.layers(const [
  'wwwwwwwwwwk',
  'wllllllllsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  '.wlfffffsk.',
  '..wlfffsk..',
  '...wlfsk...',
  '....wsk....',
  '.....k.....',
]);
const int _width = 11, _height = 16;

class _Handles extends RawTextSelectionControls {
  _Handles(this.grid, this.scale, {required this.startAbove})
    : super(
        handleSize: (lineHeight) => Size.zero,
        handleBuilder: (context, type, lineHeight) => const SizedBox(),
      );

  final Win95Grid grid;
  final double scale;

  // As on iOS: the handle at the start is over the line, and the caret has none.
  final bool startAbove;

  // What a finger needs, with the thumb in its middle.
  static const double _reach = 48;

  Offset get _thumb {
    final free = Offset(
      _reach - grid.size(_width),
      _reach - grid.size(_height),
    );
    final pixel = grid.devicePixels;
    return Offset(
      (free.dx / 2 / pixel).floorToDouble() * pixel,
      (free.dy / 2 / pixel).floorToDouble() * pixel,
    );
  }

  @override
  Size getHandleSize(double textLineHeight) =>
      const Size.square(_reach) / scale;

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) {
    final line = textLineHeight * scale;
    final tip = _thumb + Offset(grid.size(_width ~/ 2), 0);
    final anchor = switch (type) {
      _ when !startAbove => tip,
      TextSelectionHandleType.left =>
        tip + Offset(0, grid.size(_height) + line),
      TextSelectionHandleType.right => tip,
      TextSelectionHandleType.collapsed => Offset(
        _reach / 2,
        (_reach + line) / 2,
      ),
    };
    return anchor / scale;
  }

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final c = Win95Theme.of(context).colors;
    final drawing = startAbove && type == TextSelectionHandleType.left
        ? _down
        : _up;
    final place = _thumb;
    Widget handle = SizedBox.fromSize(
      size: getHandleSize(textLineHeight),
      child: Transform.scale(
        scale: 1 / scale,
        alignment: Alignment.topLeft,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: _reach,
          maxWidth: _reach,
          minHeight: _reach,
          maxHeight: _reach,
          child: startAbove && type == TextSelectionHandleType.collapsed
              ? null
              : Padding(
                  padding: EdgeInsets.only(left: place.dx, top: place.dy),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Win95Paint(
                      minSize: const (_width, _height),
                      painter: (canvas) {
                        for (final MapEntry(key: letter, value: part)
                            in drawing.entries) {
                          canvas.bitmap(part, 0, 0, switch (letter) {
                            'w' => c.light,
                            'l' => c.innerLight,
                            's' => c.shadow,
                            'k' => c.darkShadow,
                            _ => c.selection,
                          });
                        }
                      },
                    ),
                  ),
                ),
        ),
      ),
    );
    if (startAbove && type != TextSelectionHandleType.collapsed) {
      // These take a drag and no tap.
      handle = Listener(behavior: HitTestBehavior.opaque, child: handle);
    }
    return handle;
  }

  @override
  bool operator ==(Object other) =>
      other is _Handles &&
      other.grid == grid &&
      other.scale == scale &&
      other.startAbove == startAbove;

  @override
  int get hashCode => Object.hash(grid, scale, startAbove);
}

/// The magnifier over the text while a finger drags in it.
///
/// [Win95TextField] already has it. For another field, give it as the
/// `magnifierConfiguration`:
///
/// ```dart
/// RawTextField(magnifierConfiguration: Win95TextMagnifier.configuration)
/// ```
///
/// {@category Forms}
abstract final class Win95TextMagnifier {
  /// The magnifier for a field's `magnifierConfiguration`.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, info) {
          final grid = Win95Grid.of(context);
          return switch (RawPlatformScope.of(context)) {
            TargetPlatform.android ||
            TargetPlatform.fuchsia ||
            TargetPlatform.iOS => RawTextMagnifier(
              magnifierInfo: info,
              controller: controller,
              size: Size(grid.size(112), grid.size(40)),
              magnificationScale: 2,
              filterQuality: FilterQuality.none,
              decoration: MagnifierDecoration(
                shape: _Edge(grid, Win95Theme.of(context).colors),
              ),
            ),
            TargetPlatform.macOS ||
            TargetPlatform.linux ||
            TargetPlatform.windows => null,
          };
        },
        // The handles aren't in the picture.
        shouldDisplayHandlesInMagnifier: false,
      );
}

// The edge of a window round a rectangle.
class _Edge extends ShapeBorder {
  const _Edge(this.grid, this.colors);

  final Win95Grid grid;
  final Win95Colors colors;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(grid.size(2));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect.deflate(grid.size(2)));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      Win95Canvas(
        canvas,
        rect.topLeft,
        grid,
        width: grid.round(rect.width),
        height: grid.round(rect.height),
      ).edge(Win95Edge.window, colors);

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _Edge && other.grid == grid && other.colors == colors;

  @override
  int get hashCode => Object.hash(grid, colors);
}
