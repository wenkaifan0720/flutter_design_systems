/// How a screen stands while it can't show its content yet: lines of
/// shade where the text will be, and the loading, failed and done states
/// of a whole view; and a field for files.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';

import '../primitives/words.dart';

import 'package:ui_core/ui_core.dart' show RawInputDecorator, RawStyleOf;

import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'button.dart';
import 'chips.dart';
import 'feedback.dart';
import 'pane.dart';

/// Where text will be: [lines] lines of shade a font's height tall, in
/// whole cells, the last one shorter, still (a terminal doesn't shimmer);
/// a screen reader hears [semanticLabel] once.
///
/// ```dart
/// const TermSkeleton(lines: 3)
/// ```
class TermSkeleton extends StatelessWidget {
  /// [lines] lines of shade.
  const TermSkeleton({
    super.key,
    this.lines = 3,
    this.cols,
    this.semanticLabel,
    this.style,
  });

  /// How many lines.
  final int lines;

  /// The lines' width in cells; null: the space there is.
  final int? cols;

  /// What a screen reader hears.
  ///
  /// Null: the reader's text for it ([TermLocalizations.loadingLabel]),
  /// Arabic or German in an app in either; a string is shown as given.
  final String? semanticLabel;

  /// Overrides, over the theme's [TermComponentThemes.skeleton]: `fill`
  /// (the shade).
  ///
  /// Reads only `fill`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `alignment`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.skeleton], const {});
    final grid = context.termGrid;
    final shade =
        RawStyleOf([
          style,
          theme.components.skeleton,
        ], const {}).backgroundColor ??
        Color.alphaBlend(theme.rule.withValues(alpha: 0.35), theme.background);
    return termSized(
      rest,
      Semantics(
        label: semanticLabel ?? TermLocalizations.of(context).loadingLabel,
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, c) {
            final room =
                cols ?? (c.maxWidth.isFinite ? grid.colsIn(c.maxWidth) : 40);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < lines; i++)
                  SizedBox(
                    height: grid.lineHeight,
                    child: Center(
                      child: Container(
                        width: grid.cols(
                          i == lines - 1 && lines > 1
                              ? (room * 0.6).round()
                              : room,
                        ),
                        height: grid.fontSize,
                        color: shade,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// How a [TermStatusView] stands.
enum TermStatus {
  /// Working: the spinner.
  loading,

  /// It failed: `✗` in red.
  error,

  /// It worked: `✓` in green.
  success,
}

/// A whole view's state, in the middle of its space: the spinner (or `✗`,
/// or `✓`) and [title] on one line, [message] dim under it, and [action]
/// (a retry, say) under that. A screen reader hears the change as it
/// happens.
///
/// ```dart
/// TermStatusView(
///   status: TermStatus.error,
///   title: Text("couldn't load runs"),
///   message: Text('the server did not answer in 30s'),
///   action: TermButton(label: Text('retry'), onPressed: reload),
/// )
/// ```
class TermStatusView extends StatelessWidget {
  /// A view [status], saying [title].
  const TermStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.action,
    this.style,
  });

  /// Where it stands.
  final TermStatus status;

  /// What is happening, or what happened.
  final Widget title;

  /// More, dim.
  final Widget? message;

  /// What to do about it.
  final Widget? action;

  /// Overrides, over the theme's [TermComponentThemes.emptyState]:
  /// `foreground` (the title).
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment` and `textStyle`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.emptyState], const {});
    final Widget mark = switch (status) {
      TermStatus.loading => const TermSpinner(),
      TermStatus.error => Text(
        context.termGlyphs.cross,
        style: theme.boldStyle
            .merge(own.textStyle)
            .copyWith(color: theme.danger),
      ),
      TermStatus.success => Text(
        context.termGlyphs.check,
        style: theme.boldStyle
            .merge(own.textStyle)
            .copyWith(color: theme.success),
      ),
    };
    return termSized(
      own,
      Center(
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(child: mark),
                  SizedBox(width: grid.cellWidth),
                  Flexible(
                    child: termLabel(
                      context,
                      title,
                      style: theme.boldStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: own.foregroundColor ?? theme.foreground,
                          ),
                    ),
                  ),
                ],
              ),
              if (message != null)
                termLabel(
                  context,
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.dimStyle.merge(own.textStyle),
                ),
              if (action != null) ...[
                SizedBox(height: grid.lineHeight),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<TermStatus>('status', status))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A field for files: a framed box titled [labelText] saying where they
/// come from, a `browse` button that calls [onBrowse] (the app opens its
/// own picker), and each file chosen as a tag with `×` to take it away. An
/// app that takes drops sets [dragging] while a file is over the box, and
/// its frame doubles in the accent, as a field's does with focus.
///
/// ```dart
/// TermFileField(
///   labelText: 'attach logs',
///   files: picked,
///   onBrowse: pickFiles,
///   onRemoved: (i) => setState(() => picked.removeAt(i)),
/// )
/// ```
class TermFileField extends StatelessWidget {
  /// A field holding [files].
  const TermFileField({
    super.key,
    required this.files,
    required this.onBrowse,
    this.onRemoved,
    this.labelText,
    this.hintText,
    this.helperText,
    this.label,
    this.hint,
    this.helper,
    this.style,
    this.errorText,
    this.dragging = false,
  });

  /// The files' names.
  final List<String> files;

  /// Opens the app's picker; null disables the field.
  final VoidCallback? onBrowse;

  /// Takes the file at an index away; null: they stay.
  final ValueChanged<int>? onRemoved;

  /// What the field is for, cut into its top line.
  final String? labelText;

  /// What it says with no file.
  ///
  /// Null: the reader's text for it ([TermLocalizations.noFileLabel]),
  /// Arabic or German in an app in either; a string is shown as given.
  final String? hintText;

  /// Help, dim, under the box.
  final String? helperText;

  /// The label as a widget, in place of [labelText]'s text (see
  /// [TermTextField.label]).
  final Widget? label;

  /// The hint as a widget, in place of [hintText].
  final Widget? hint;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// Overrides, over the theme's [TermComponentThemes.textField]: `edge`
  /// (the frame) and `foreground` (the names).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `mouseCursor` and `shadows`.
  final TermStyle? style;

  /// What is wrong, under the box after a `✗` in place of the help, the box
  /// in the danger colour, as a field's error; a screen reader hears the
  /// field as invalid. A field round it in error (a `RawInputDecorator`)
  /// turns it the same, its message the field's.
  final String? errorText;

  /// Whether a dragged file is over the box: its frame doubles in the
  /// accent, as a field's does with focus, until the file leaves or is let
  /// go. A field that is off stays as it is.
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    // In error the box takes the danger colour, unless the app's style
    // gives it a line of its own.
    final layered = TermStyle.layered([
      style,
      if (wrong) TermStyle.from(sideColor: theme.danger),
      theme.components.textField,
    ]);
    final grid = context.termGrid;
    final message = errorText;
    return Semantics(
      container: true,
      label: labelText ?? termTextOf(label),
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TermPane(
            title: label ?? (labelText == null ? null : Text(labelText!)),
            style: layered,
            // A dragged file over it shows it as focus does.
            focused: dragging && onBrowse != null ? true : null,
            child: Wrap(
              spacing: grid.cellWidth,
              runSpacing: grid.lineHeight / 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (files.isEmpty)
                  termLabel(
                    context,
                    hint ??
                        Text(
                          hintText ?? TermLocalizations.of(context).noFileLabel,
                        ),
                    style: theme.dimStyle,
                  )
                else
                  for (final (i, f) in files.indexed)
                    TermTag(
                      label: Text(f),
                      onDeleted: onRemoved == null ? null : () => onRemoved!(i),
                    ),
                TermButton(
                  label: Text(TermLocalizations.of(context).browseLabel),
                  onPressed: onBrowse,
                  // The pointer over Browse: the field's cursor, where its
                  // style or slot gives one.
                  style: TermStyle.from(
                    enabledMouseCursor: RawStyleOf([
                      style,
                      theme.components.textField,
                    ], const {}).mouseCursor,
                    disabledMouseCursor: RawStyleOf(
                      [style, theme.components.textField],
                      const {WidgetState.disabled},
                    ).mouseCursor,
                  ),
                ),
              ],
            ),
          ),
          if (message != null)
            Padding(
              padding: EdgeInsetsDirectional.only(start: grid.cols(2)),
              child: Text(
                '${context.termGlyphs.cross} $message',
                semanticsLabel: message,
                style: theme.textStyle.copyWith(color: theme.danger),
              ),
            )
          else if (helper != null || helperText != null)
            Padding(
              padding: EdgeInsetsDirectional.only(start: grid.cols(2)),
              child: termLabel(
                context,
                helper ?? Text(helperText!),
                style: theme.dimStyle,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('files', files.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'));
  }
}
