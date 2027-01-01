/// What is shown while a page loads or when it fails, and a field for files.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';

import '../primitives/words.dart';

import 'package:ui_core/ui_core.dart'
    show RawErrorAnnouncer, RawInputDecorator, RawStyleOf;

import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'button.dart';
import 'chips.dart';
import 'feedback.dart';
import 'pane.dart';

/// Grey lines in the place of a text that is loading.
///
/// ```dart
/// const TermSkeleton(lines: 3)
/// ```
class TermSkeleton extends StatelessWidget {
  /// A place for [lines] lines.
  const TermSkeleton({
    super.key,
    this.lines = 3,
    this.cols,
    this.semanticLabel,
    this.style,
  });

  /// How many lines there are.
  final int lines;

  /// Their width in cells; null takes the whole width.
  final int? cols;

  /// The name for a screen reader; null takes [TermLocalizations.loadingLabel].
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.skeleton].
  ///
  /// Uses only `backgroundColor`, `minimumSize`, `maximumSize`, `fixedSize` and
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
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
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

/// What a [TermStatusView] is about.
enum TermStatus {
  /// Something is loading.
  loading,

  /// It failed.
  error,

  /// It is done.
  success,
}

/// What is shown in place of a page while it loads, or when it failed or is
/// done.
///
/// For an empty list, use a [TermEmptyState].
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
  /// A page that says [title].
  const TermStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.action,
    this.style,
  });

  /// Whether it is loading, failed or done.
  final TermStatus status;

  /// What is happening, or what happened.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// A button below the text.
  final Widget? action;

  /// Its style, over [TermComponentThemes.emptyState].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`,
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

/// A field for files, with a button to choose them.
///
/// You open the file dialog yourself in [onBrowse].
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
  /// A field that holds [files].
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

  /// The names of the files.
  final List<String> files;

  /// Called when its button is pressed; null disables it.
  final VoidCallback? onBrowse;

  /// Called with the index of the file whose remove button is pressed; null
  /// shows none.
  final ValueChanged<int>? onRemoved;

  /// The label, in the top of the frame.
  final String? labelText;

  /// Shown while there is no file; null takes [TermLocalizations.noFileLabel].
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// Its style, over [TermComponentThemes.textField]. `sideColor` is the colour
  /// of the frame.
  ///
  /// Also uses `shadows`.
  final TermStyle? style;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether a file is being dragged over it. Set it yourself, if your app lets
  /// files be dropped.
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
    return RawErrorAnnouncer(
      errorText: message,
      child: Semantics(
        container: true,
        label: labelText ?? termTextOf(label),
        hint: message,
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
                            hintText ??
                                TermLocalizations.of(context).noFileLabel,
                          ),
                      style: theme.dimStyle,
                    )
                  else
                    for (final (i, f) in files.indexed)
                      TermTag(
                        label: Text(f),
                        onDeleted: onRemoved == null
                            ? null
                            : () => onRemoved!(i),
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
                child: ExcludeSemantics(
                  child: Text(
                    '${context.termGlyphs.cross} $message',
                    style: theme.textStyle.copyWith(color: theme.danger),
                  ),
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
