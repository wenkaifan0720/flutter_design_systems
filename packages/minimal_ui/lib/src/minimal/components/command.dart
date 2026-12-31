/// A command palette.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'code.dart';
import 'search.dart';
import 'states.dart';

/// Sizes of the palette.
abstract final class _CommandMetrics {
  static const double listShare = 0.55;
  static const double listMax = 420;
  static const double rowPad = 8;
  static const double width = 560;
}

/// A command in a [MinimalCommand].
///
/// ```dart
/// MinimalCommandItem('New habit', icon: Icon(LucideIcons.plus), group: 'Habits', shortcut: 'N', onSelected: create)
/// ```
@immutable
class MinimalCommandItem {
  /// A command labelled [label].
  const MinimalCommandItem(
    this.label, {
    this.icon,
    this.group,
    this.detail,
    this.shortcut,
    this.keywords = const <String>[],
    this.onSelected,
  });

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// The heading it is listed under.
  final String? group;

  /// A second text after the label, such as an id. The search finds it too.
  final String? detail;

  /// The keys of its shortcut with spaces between them, such as `'⌘ K'`. They
  /// are only shown: your app sets up the shortcut itself.
  final String? shortcut;

  /// The keys of [shortcut].
  List<String> get _keys => shortcut == null
      ? const <String>[]
      : shortcut!.split(' ').where((k) => k.isNotEmpty).toList();

  /// More words the search finds it by.
  final List<String> keywords;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onSelected;

  /// Whether it can be chosen.
  bool get enabled => onSelected != null;

  /// The command as ui_core's palette takes it.
  RawCommand _design() => RawCommand(
    label: label,
    onPressed: onSelected,
    group: group,
    keywords: [...keywords, ?group, ?detail],
    shortcut: shortcut,
    enabled: enabled,
    data: this,
  );
}

/// A command palette: a search field over a list of everything a page or an app
/// can do. Open it with [show], or put it in the page itself.
///
/// ```dart
/// MinimalCommand.show(context, actions: [MinimalCommandItem('New habit', icon: const Icon(LucideIcons.plus), shortcut: 'N', onSelected: create)])
/// ```
class MinimalCommand extends StatefulWidget {
  /// A command palette with [actions].
  const MinimalCommand({
    super.key,
    required this.actions,
    this.onSelected,
    this.hintText,
    this.initialQuery = '',
    this.autofocus = true,
    this.focusNode,
    this.emptyTitle,
    this.style,
  });

  /// The focus node of the search field; null creates one.
  final FocusNode? focusNode;

  /// The commands.
  final List<MinimalCommandItem> actions;

  /// Called with the chosen command.
  final ValueChanged<MinimalCommandItem>? onSelected;

  /// Shown while the search field is empty; [MinimalLocalizations.commandHint]
  /// when null.
  final String? hintText;

  /// The text in the search field at first.
  final String initialQuery;

  /// Whether the search field takes the focus when it first appears.
  final bool autofocus;

  /// Shown when nothing is found; [MinimalLocalizations.noMatchingCommands]
  /// when null.
  final Widget? emptyTitle;

  /// The style of a command, over [MinimalComponentThemes.command];
  /// [WidgetState.selected] is the one that Enter chooses. `foregroundColor` is
  /// the icon's.
  ///
  /// Doesn't use `depth`, `shadows` and `tapTargetSize`.
  final MinimalStyle? style;

  /// Opens the palette over the app. It closes when a command is chosen, calls
  /// it, and returns it; null when nothing was chosen.
  ///
  /// [title] is its name for a screen reader. [subtitle] is a text above the
  /// search field. The card around it uses [MinimalComponentThemes.dialog].
  static Future<MinimalCommandItem?> show(
    BuildContext context, {
    required List<MinimalCommandItem> actions,
    String? title,
    String? subtitle,
    String? hintText,
    Widget? emptyTitle,
    MinimalStyle? style,
  }) async {
    // The theme round the button that opens it, as the look's dialogs take.
    final t = context.minimalTheme;
    final themes = InheritedTheme.capture(
      from: context,
      to: Navigator.of(context, rootNavigator: true).context,
    );
    final words = MinimalLocalizations.of(context);
    MinimalCommandItem? chosen;
    await showRawCommandPalette(
      context: context,
      barrierColor: t.overlay,
      barrierLabel: words.close,
      alignment: const Alignment(0, -0.5),
      palette: (run) => _palette(
        context,
        actions: actions,
        hint: hintText,
        emptyTitle: emptyTitle,
        style: style,
        label: title ?? words.commands,
        onSelected: (c) {
          chosen = c.data as MinimalCommandItem?;
          run(c);
        },
      ),
      surfaceBuilder: (context, palette) =>
          themes.wrap(_Card(subtitle: subtitle, child: palette)),
    );
    return chosen;
  }

  @override
  State<MinimalCommand> createState() => _MinimalCommandState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<MinimalCommandItem>('actions', actions))
      ..add(
        ObjectFlagProperty<ValueChanged<MinimalCommandItem>>.has(
          'onSelected',
          onSelected,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('initialQuery', initialQuery, defaultValue: ''))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifFalse: 'autofocus: false',
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'emptyTitle',
          emptyTitle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// ui_core's palette with Minimal's look.
RawCommandPalette _palette(
  BuildContext context, {
  required List<MinimalCommandItem> actions,
  required String label,
  String? hint,
  Widget? emptyTitle,
  MinimalStyle? style,
  TextEditingController? controller,
  ValueChanged<RawCommand>? onSelected,
  bool autofocus = true,
  FocusNode? focusNode,
}) {
  final words = MinimalLocalizations.of(context);
  final listMax = math.min(
    _CommandMetrics.listMax,
    MediaQuery.sizeOf(context).height * _CommandMetrics.listShare,
  );
  return RawCommandPalette(
    // The arrow, as over every Minimal control but a link.
    mouseCursor: SystemMouseCursors.basic,
    commands: [for (final a in actions) a._design()],
    controller: controller,
    onSelected: onSelected,
    autofocus: autofocus,
    focusNode: focusNode,
    maxHeight: listMax,
    semanticLabel: label,
    resultsMessage: words.results,
    fieldBuilder: (context, f) => Padding(
      padding: const EdgeInsets.only(bottom: MinimalSpacing.s4),
      child: MinimalSearchField(
        controller: f.controller,
        focusNode: f.focusNode,
        hintText: hint ?? words.commandHint,
        // Enter in onEditingComplete, with no onSubmitted: the field keeps the
        // focus, and Flutter restarts the text input of a field told of a submit
        // that still holds it, which in a browser then takes no typing.
        onEditingComplete: f.submit,
        clearable: true,
      ),
    ),
    groupBuilder: (context, group) => _GroupHeader(label: group),
    emptyBuilder: (context) => MinimalEmptyState(
      icon: const Icon(LucideIcons.searchX),
      title: emptyTitle ?? Text(words.noMatchingCommands),
      body: controller == null
          ? null
          : Text(words.nothingMatches(controller.text.trim())),
    ),
    itemBuilder: (context, command, states) => _ResultRow(
      action: command.data! as MinimalCommandItem,
      highlighted: states.contains(WidgetState.focused),
      states: states,
      style: style,
    ),
  );
}

class _MinimalCommandState extends State<MinimalCommand> {
  late final TextEditingController _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // After the palette's own post-frame focus: the start query filters
      // as typing would.
      scheduleMicrotask(() {
        if (!mounted) return;
        if (widget.initialQuery.isNotEmpty) _query.text = widget.initialQuery;
      });
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onSelected = widget.onSelected;
    // No Material round it (its search field brings its own): a
    // transparent Material is a square clip, a square shape inside the
    // round card the palette stands in.
    return _palette(
      context,
      actions: widget.actions,
      hint: widget.hintText,
      emptyTitle: widget.emptyTitle,
      style: widget.style,
      controller: _query,
      label: MinimalLocalizations.of(context).commands,
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      onSelected: onSelected == null
          ? null
          : (c) => onSelected(c.data! as MinimalCommandItem),
    );
  }
}

/// The space that the search field keeps free above and below its box, for a
/// finger.
double _fieldAir(BuildContext context) {
  final t = context.minimalTheme;
  final box = minimalGrownHeight(
    context,
    t.density.height(MinimalChromeMetrics.control),
  );
  return math.max(0, (minimalTapTargetHeight(context) - box) / 2);
}

/// The card around the palette, with [subtitle] above the search field.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.subtitle});

  final Widget child;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([t.components.dialog], const {});
    final shape = so.outline(t, RawCorner.large);
    final rim = so.borderSide(t.border, t.borderWidth);
    final subtitle = this.subtitle;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MinimalChromeMetrics.gutter,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _CommandMetrics.width),
        child: DefaultTextStyle(
          style: minimalMaterialBody(context.minimalTheme),
          child: DecoratedBox(
            decoration: minimalFrame(
              shape,
              fill: so.backgroundColor ?? t.card,
              side: rim,
              shadows: so.lift(t, t.shadowLg),
            ),
            child: minimalClip(
              shape,
              child: Padding(
                // The field's band (the tap floor) keeps air over its box; the card
                // takes it off its own top, so the field stands 8 px from
                // the card's top as from its sides. A pill over it stands
                // on the full 8.
                padding: EdgeInsets.fromLTRB(
                  MinimalSpacing.s8,
                  subtitle == null
                      ? math.max(0, MinimalSpacing.s8 - _fieldAir(context))
                      : MinimalSpacing.s8,
                  MinimalSpacing.s8,
                  MinimalSpacing.s8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (subtitle != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          margin: const EdgeInsets.only(
                            bottom: MinimalSpacing.s8,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: MinimalSpacing.s8,
                            vertical: MinimalSpacing.s2,
                          ),
                          decoration: minimalFrame(
                            t.shapes.pill,
                            fill: t.muted,
                          ),
                          child: Text(
                            subtitle,
                            style: t.caption.medium.c(t.mutedForeground),
                          ),
                        ),
                      ),
                    Flexible(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // ui_core marks it a heading. Every group opens on the same air, more
    // than lies between two rows, so a label reads as a break and stands
    // close over its own rows.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        _CommandMetrics.rowPad,
        MinimalSpacing.s16,
        _CommandMetrics.rowPad,
        MinimalSpacing.s4,
      ),
      child: Text(
        upperCaseFor(label, Localizations.maybeLocaleOf(context)),
        semanticsLabel: label,
        style: t.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.action,
    required this.highlighted,
    required this.states,
    this.style,
  });

  final MinimalCommandItem action;
  final bool highlighted;
  final Set<WidgetState> states;
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final icon = action.icon;
    final detail = action.detail;
    final keys = action._keys;
    final so = RawStyleOf(
      [style, t.components.command],
      {
        ...states.where(
          (s) => s != WidgetState.selected && s != WidgetState.focused,
        ),
        if (highlighted) WidgetState.selected,
      },
    );
    final shape = so.outline(t, RawCorner.small);
    final pressed = states.contains(WidgetState.pressed);
    return Semantics(
      label: keys.isEmpty
          ? action.label
          : '${action.label}, '
                '${keys.map(MinimalLocalizations.of(context).keyName).join(' ')}',
      child: ExcludeSemantics(
        child: Opacity(
          opacity: action.enabled ? 1 : t.disabledOpacity,
          child: Container(
            // Larger text grows the row, so its words keep their air; at a
            // finger it stands at least the tap floor.
            // A style's `minimumSize`, `fixedSize` and `maximumSize` hold
            // the row (the tap floor still holds under a finger).
            constraints: so
                .boxConstraints(
                  BoxConstraints(
                    minHeight: minimalGrownHeight(context, t.rowHeightCompact),
                  ),
                )
                .enforce(
                  BoxConstraints(minHeight: minimalTapTargetHeight(context)),
                ),
            padding:
                so.paddingIn(context) ??
                const EdgeInsets.symmetric(horizontal: _CommandMetrics.rowPad),
            decoration: minimalFrame(
              shape,
              fill: so.backgroundColor ?? (highlighted ? t.selection : null),
              side: so.borderSide(null, t.borderWidth),
            ),
            foregroundDecoration: pressed
                ? minimalFrame(
                    shape,
                    fill:
                        so.resolvedOverlayColor ??
                        t.foreground.withValues(alpha: 0.06),
                  )
                : null,
            child: Row(
              children: [
                if (icon != null) ...[
                  minimalGlyph(
                    icon,
                    size: so.iconSize ?? MinimalIconSize.i16,
                    color:
                        so.foregroundColor ??
                        (highlighted ? t.foreground : t.mutedForeground),
                  ),
                  const SizedBox.square(
                    dimension: MinimalSpacing.s8 + MinimalSpacing.s2,
                  ),
                ],
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: action.label,
                          style: so.textStyle == null
                              ? t.body
                              : t.body.merge(so.textStyle),
                        ),
                        if (detail != null)
                          TextSpan(
                            text: '  $detail',
                            style: t.mono.c(t.mutedForeground),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (keys.isNotEmpty) ...[
                  const SizedBox.square(dimension: MinimalSpacing.s8),
                  MinimalKbd.chord(action.shortcut!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
