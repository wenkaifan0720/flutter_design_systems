import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../parts/dim.dart';
import '../../parts/flush_end.dart';
import '../../parts/hit_slop.dart';
import '../../parts/row_height.dart';
import '../../theme.dart';
import '../controls/controls.dart';
import '../marks/marks.dart';
import '../pressable/pressable.dart';
import '../structure/structure.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// The title of a card, with a [gap] below it.
class _TileHead extends StatelessWidget {
  const _TileHead(this.title, {required this.gap});

  final Widget title;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final header = Padding(
      padding: EdgeInsetsDirectional.only(bottom: gap),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: FrostedChromeMetrics.tileHead,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            header: true,
            child: frostedText(context, title, t.textTheme.titleLarge),
          ),
        ),
      ),
    );
    // For the contents of a page.
    final name = frostedPlainText(title);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }
}

/// Marks a row that follows another, so that it draws the thin line at its top.
class _Ruled extends InheritedWidget {
  const _Ruled({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ruled>() != null;

  @override
  bool updateShouldNotify(_Ruled oldWidget) => false;
}

// ---------------------------------------------------------------------------
// Settings rows
// ---------------------------------------------------------------------------

/// The layout of a settings row: the title with its text, the [value], and what
/// is at the end. A value that doesn't fit beside the title is below it.
class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.title,
    required this.end,
    this.sub,
    this.value,
    this.excludeWords = false,
  });

  final Widget title;
  final Widget? sub;
  final Widget? value;
  final List<Widget> end;

  /// Whether a screen reader reads the text elsewhere, as with the switch of
  /// the row.
  final bool excludeWords;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    // .set-row { gap: 12px; min-height: 52px; padding: 8px 0 }
    // .set-m { gap: 2px }  .set-t { font: 500 16px/1.25 var(--font-t) }
    // .set-s { font: 400 12px/1.3 var(--font-t); color: var(--ink-3) }
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FrostedChromeMetrics.settingLineGap,
      children: [
        frostedText(context, title, t.textTheme.titleMedium, cap: true),
        if (sub case final sub?)
          frostedText(context, sub, t.textTheme.bodySmall.line(15.6)),
      ],
    );
    // At least 52 with its hairline (a row under another), 8 inside it.
    return Container(
      constraints: BoxConstraints(
        minHeight: frostedRowHeight(context, FrostedChromeMetrics.settingRow),
      ),
      // Drawn over the row, taking no room: the words keep the middle.
      foregroundDecoration: _Ruled.of(context)
          ? BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: t.colorScheme.border,
                  width: FrostedChromeMetrics.outline,
                ),
              ),
            )
          : null,
      // The 8 above and below keep the words off the hairlines; a control's
      // target at the end may reach into them, so a switch row stands at the
      // row height as a value row beside it does.
      child: FrostedRowContent(
        child: Row(
          spacing: FrostedChromeMetrics.settingGap,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: FrostedChromeMetrics.settingInset,
                ),
                child: RawBesideOrUnder(
                  spacing: FrostedChromeMetrics.settingGap,
                  underSpacing: FrostedChromeMetrics.settingLineGap,
                  end: _rowValue(context, value),
                  child: excludeWords ? ExcludeSemantics(child: words) : words,
                ),
              ),
            ),
            // Its controls' faces keep to the row's end keyline, their
            // targets growing inward.
            for (final e in end)
              FrostedTargetSide(
                alignment: AlignmentDirectional.centerEnd,
                child: e,
              ),
          ],
        ),
      ),
    );
  }
}

/// The value of a row in its text style: one line beside the title, or as many
/// as it needs below it ([RawBesideOrUnder]).
// .set-v { font: 400 14px/1.3 var(--font-t); color: var(--ink-2) }
Widget? _rowValue(BuildContext context, Widget? value) => value == null
    ? null
    : frostedText(
        context,
        value,
        context.frostedTheme.textTheme.bodyMedium.line(18.2),
        cap: true,
      );

/// A settings row with a [label], a [note] and a [FrostedSwitch] at the end. A
/// press anywhere on the row changes it.
///
/// With null as [onChanged] the row is disabled, or with [readOnly] it only
/// shows the value. A screen reader reads one switch. Use it in a
/// [FrostedSettingsGroup], which draws the lines between the rows.
///
/// ```dart
/// FrostedSwitchRow(label: Text('Face ID'), note: Text('To open the app and approve payments'), value: faceId, onChanged: (v) => setState(() => faceId = v))
/// ```
class FrostedSwitchRow extends StatelessWidget {
  /// A row with a [label] and a switch.
  const FrostedSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.note,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The label.
  final Widget label;

  /// The text below the label.
  final Widget? note;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether it only shows its value ([FrostedSwitch.readOnly]).
  final bool readOnly;

  /// Its style, over [FrostedComponentThemes.form], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.form],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final live = onChanged != null;
    // Off to use, the row dims as one thing: its words with its switch.
    final row = FrostedDim(
      off: !live && !readOnly,
      child: _SetRow(
        title: label,
        sub: note,
        excludeWords: true,
        end: [
          FrostedSwitch(
            focusNode: focusNode,
            autofocus: autofocus,
            value: value,
            onChanged: onChanged,
            semanticLabel: frostedPlainText(label) ?? '',
            readOnly: readOnly,
          ),
        ],
      ),
    );
    // The label flips the switch, as the source's <label class="set-row">
    // does; the words merge into the switch's one node, off with it.
    return MergeSemantics(
      child: Semantics(
        hint: frostedPlainText(note),
        enabled: live || readOnly ? null : false,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: live ? () => onChanged!(!value) : null,
          child: MouseRegion(
            cursor: live ? SystemMouseCursors.click : MouseCursor.defer,
            child: row,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'));
  }
}

/// A settings row that opens a page, with a [title], a [subtitle] and the
/// current [value]. A value that doesn't fit beside the title is below it.
///
/// With null as [onPressed] it has no action, and with [enabled] false the
/// whole row is pale. Use it in a [FrostedSettingsGroup]. A screen reader reads
/// a link with the value.
///
/// ```dart
/// FrostedValueRow(title: Text('Monthly spending limit'), subtitle: Text(r'$1,259.82 spent in October'), value: Text(r'$2,000'), onPressed: openLimit)
/// ```
class FrostedValueRow extends StatelessWidget {
  /// A row with a [title].
  const FrostedValueRow({
    required this.title,
    required this.onPressed,
    this.subtitle,
    this.value,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? subtitle;

  /// The current value, at the end or below the title.
  final Widget? value;

  /// Called when it is pressed; null for no action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [FrostedComponentThemes.form], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.form],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    Widget row = _SetRow(
      title: title,
      sub: subtitle,
      value: value,
      end: const [_Chevron()],
    );
    row = FrostedDim(off: !enabled, child: row);
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: enabled ? onPressed : null,
      semanticLabel: frostedPlainText(title),
      value: frostedPlainText(value),
      role: FrostedPressRole.link,
      radius: t.corner(RawCorner.medium, FrostedCorners.r14),
      // A row lights from inside its edge, its plate bleeding past the row
      // into the group's inset as a list row's does: the light stays off the
      // row's words (flush with its edge), its neighbours and the group's
      // edge.
      ringInsets: const EdgeInsets.symmetric(
        horizontal: -FrostedChromeMetrics.rowMarkBleed,
      ),
      ringInside: true,
      child: row,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'));
  }
}

/// A card with settings rows, such as [FrostedSwitchRow] and [FrostedValueRow],
/// below a [title], with thin lines between them.
///
/// ```dart
/// FrostedSettingsGroup(title: Text('Security'), children: [FrostedSwitchRow(label: Text('Face ID'), note: Text('To open the app and approve payments'), value: faceId, onChanged: setFaceId), FrostedValueRow(title: Text('Change passcode'), onPressed: openPasscode)])
/// ```
class FrostedSettingsGroup extends StatelessWidget {
  /// A card with rows.
  const FrostedSettingsGroup({
    required this.children,
    this.title,
    this.style,
    super.key,
  });

  /// The rows.
  final List<Widget> children;

  /// The title.
  final Widget? title;

  /// Its style, over [FrostedComponentThemes.form], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.form],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final title = this.title;
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          _TileHead(title, gap: FrostedChromeMetrics.settingsHeadGap),
        for (var i = 0; i < children.length; i++)
          i == 0 ? children[i] : _Ruled(child: children[i]),
      ],
    );
    return FrostedCard(
      // As much under the last row's content as over the head; with no head the
      // first row keeps its room over its words, and the last the same under.
      child: title == null ? rows : FrostedFlushEnd(child: rows),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<Widget>('title', title, defaultValue: null),
    );
  }
}

// ---------------------------------------------------------------------------
// Form rows and sections
// ---------------------------------------------------------------------------

/// A row of a form with a [label], a [detail] below it, an icon before it
/// ([leading]), and at the end a [value] or a control ([trailing]). With
/// [onPressed] it opens a page and has an arrow.
///
/// ```dart
/// FrostedFormRow(label: Text('Currency'), value: Text('USD'), onPressed: pickCurrency)
/// ```
class FrostedFormRow extends StatelessWidget {
  /// A row with a [label].
  const FrostedFormRow({
    required this.label,
    this.detail,
    this.leading,
    this.value,
    this.trailing,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The label.
  final Widget label;

  /// The text below the label.
  final Widget? detail;

  /// The icon before the label.
  final Widget? leading;

  /// The current value, at the end or below the label.
  final Widget? value;

  /// The control at the end, such as a [FrostedSwitch].
  final Widget? trailing;

  /// Called when the row is pressed; null for no action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.form], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.form],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    // .set-row { gap: 12px; min-height: 52px; padding: 8px 0 }
    // .set-t { font: 500 16px/1.25 }  .set-s { font: 400 12px/1.3; ink-3 }
    // .set-v { font: 400 14px/1.3; ink-2 }  .set-row .i-chevron-right { 16px }
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FrostedChromeMetrics.settingLineGap,
      children: [
        frostedText(context, label, t.textTheme.titleMedium, cap: true),
        if (detail case final detail?)
          frostedText(context, detail, t.textTheme.bodySmall.line(15.6)),
      ],
    );
    // The control stands beside the words, or under them where large text
    // leaves it no room beside their longest word.
    final body = RawBesideOrUnder(
      spacing: FrostedChromeMetrics.formRowGap,
      underSpacing: FrostedChromeMetrics.formRowUnder,
      endMayFill: true,
      end: trailing,
      child: words,
    );
    final row = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: frostedRowHeight(context, FrostedChromeMetrics.formRow),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: FrostedChromeMetrics.formRowInset,
        ),
        child: FrostedRowContent(
          child: Row(
            spacing: FrostedChromeMetrics.formRowGap,
            children: [
              if (leading case final leading?)
                FrostedIconMark(
                  leading,
                  quiet: true,
                  size: FrostedMarkSize.small,
                ),
              Expanded(
                child: RawBesideOrUnder(
                  spacing: FrostedChromeMetrics.formRowGap,
                  underSpacing: FrostedChromeMetrics.settingLineGap,
                  end: _rowValue(context, value),
                  child: body,
                ),
              ),
              if (onPressed != null && trailing == null) const _Chevron(),
            ],
          ),
        ),
      ),
    );
    if (onPressed != null) {
      return FrostedPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: frostedPlainText(label),
        value: frostedPlainText(value),
        role: FrostedPressRole.link,
        radius: t.corner(RawCorner.medium, FrostedCorners.r14),
        // Lit from inside, as a settings row is.
        ringInsets: const EdgeInsets.symmetric(
          horizontal: -FrostedChromeMetrics.rowMarkBleed,
        ),
        ringInside: true,
        child: row,
      );
    }
    // A row that holds no control of its own reads as one line.
    return trailing == null ? MergeSemantics(child: row) : row;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('detail', detail, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('leading', leading, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Two fields side by side, each half as wide as the space.
///
/// ```dart
/// FrostedFieldPair(FrostedAmountField(labelText: 'Target', size: FrostedAmountFieldSize.small, value: target, onChanged: setTarget), FrostedTextField(labelText: 'Date', hintText: 'Month and year', value: date, onChanged: setDate))
/// ```
class FrostedFieldPair extends StatelessWidget {
  /// Two fields side by side.
  const FrostedFieldPair(this.first, this.second, {this.style, super.key});

  /// The field at the start.
  final Widget first;

  /// The field at the end.
  final Widget second;

  /// Its style, over [FrostedComponentThemes.form], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.form],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: FrostedChromeMetrics.fieldsGap,
    children: [
      Expanded(child: first),
      Expanded(child: second),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
  }
}

/// The fields of a form in a card with a [title], or with [bare] without the
/// card, as in a sheet.
///
/// ```dart
/// FrostedFormSection(title: Text('New goal'), children: [name, FrostedFieldPair(target, date), icons])
/// ```
class FrostedFormSection extends StatelessWidget {
  /// A card with fields.
  const FrostedFormSection({
    required this.children,
    this.title,
    this.bare = false,
    this.style,
    super.key,
  });

  /// The fields.
  final List<Widget> children;

  /// The title.
  final Widget? title;

  /// Whether there is no card.
  final bool bare;

  /// Its style, over [FrostedComponentThemes.form], for its card, its size, its
  /// text and its icons. With [bare] it has no card, and the style is for the
  /// surface round it.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => bare
      ? FrostedStyled(
          layers: [style, FrostedTheme.of(context).components.form],
          child: _buildPart(context),
        )
      : FrostedStyled.surface(
          layers: [style, FrostedTheme.of(context).components.form],
          child: _buildPart(context),
        );

  Widget _buildPart(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // .form-tile .tile-h { margin-bottom: 16px }  .form { gap: 16px }
        if (title case final title? when !bare)
          _TileHead(title, gap: FrostedChromeMetrics.formGap),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: FrostedChromeMetrics.formGap),
          children[i],
        ],
      ],
    );
    return bare ? column : FrostedCard(child: column);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(FlagProperty('bare', value: bare, ifTrue: 'bare'));
  }
}

/// The arrow at the end of a row. Its box is narrower than the icon, so that
/// the arrow itself ends at the edge.
class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    const size = FrostedChromeMetrics.settingGlyph;
    return SizedBox(
      width: size * 2 / 3,
      height: size,
      child: OverflowBox(
        alignment: AlignmentDirectional.centerStart,
        minWidth: size,
        maxWidth: size,
        child: FrostedGlyph(
          RawGlyph.chevronEnd,
          size: size,
          color: context.frostedTheme.colorScheme.textTertiary,
        ),
      ),
    );
  }
}
