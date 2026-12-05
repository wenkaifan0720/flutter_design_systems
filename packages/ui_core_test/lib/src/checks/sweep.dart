part of '../checks.dart';

/// Any check run over named variants of a screen: a design system's style
/// presets, its palettes, its densities, text scale 2, right to left. For each
/// variant in turn, [show] puts the screen in it (and pumps it), then [run]'s
/// check reads it; one report holds every variant's lines, each headed with the
/// variant's name. A design system proves its presets this way, on its own
/// defaults; an app sweeps only what it ships.
///
/// ```dart
/// final report = await DesignSweep<double>(
///   variants: const {'text scale 1': 1, 'text scale 2': 2},
///   show: (scale) async {
///     await tester.pumpWidget(
///       MediaQuery(
///         data: MediaQueryData(textScaler: TextScaler.linear(scale)),
///         child: const SettingsScreen(),
///       ),
///     );
///     await tester.pumpAndSettle();
///   },
/// ).run(
///   () => const DesignOverflowCheck(
///     label: 'Mine',
///   ).check(tester.element(find.byType(SettingsScreen))),
/// );
/// report.verify();
/// ```
@immutable
class DesignSweep<V> {
  /// A sweep over [variants], each put on screen by [show].
  const DesignSweep({required this.variants, required this.show});

  /// The variants by name, swept in the map's order. The name heads each of
  /// the variant's lines.
  final Map<String, V> variants;

  /// Puts the screen in `variant` and pumps it, before the check reads it.
  final Future<void> Function(V variant) show;

  /// Shows each variant and runs [check] on it: one report, each line headed
  /// with its variant's name ("text scale 2: ..."), under the label the check
  /// gives.
  Future<DesignReport> run(FutureOr<DesignReport> Function() check) async {
    assert(variants.isNotEmpty, 'a sweep needs at least one variant');
    var label = '';
    final problems = <String>[];
    final advisories = <String>[];
    for (final MapEntry(key: name, value: variant) in variants.entries) {
      await show(variant);
      final report = await check();
      label = report.label;
      problems.addAll([for (final line in report.problems) '$name: $line']);
      advisories.addAll([for (final line in report.advisories) '$name: $line']);
    }
    return DesignReport(label, problems, advisories: advisories);
  }
}
