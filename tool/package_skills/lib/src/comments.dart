import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';

/// What the doc comments of some packages say of their public names, for the
/// skills and for the documentation's pages.
class PackageComments {
  PackageComments._(this._libraries);

  /// Reads the libraries at [uris] (`package:gloss_ui/gloss_ui.dart`) as code in
  /// [folder] would get them.
  static Future<PackageComments> read(
    String folder,
    Iterable<String> uris,
  ) async {
    final session = AnalysisContextCollection(includedPaths: [folder])
        .contextFor(folder)
        .currentSession;
    final libraries = <String, Map<String, Element>>{};
    for (final uri in uris) {
      final result = await session.getLibraryByUri(uri);
      if (result is! LibraryElementResult) {
        throw StateError('$uri does not resolve: $result');
      }
      libraries[uri] = result.element.exportNamespace.definedNames2;
    }
    return PackageComments._(libraries);
  }

  final Map<String, Map<String, Element>> _libraries;

  /// The first sentence of the comment of [name] in the library [uri]: nothing
  /// where it has no comment, null where the library has no such name.
  String? of(String uri, String name) => switch (_libraries[uri]?[name]) {
    final element? => firstSentence(element),
    null => null,
  };

  /// The first sentence said of [entry] on the page of [name]: a parameter of
  /// it, one of another class (`CivicTourStep.side`) or another class itself.
  /// Nothing where it has no comment, null where there is no such name.
  String? ofEntry(String uri, String name, String entry) =>
      switch (entry.split('.')) {
        [final type, final parameter] => ofParameter(uri, type, parameter),
        [final type] when type.startsWith(RegExp('[A-Z]')) => of(uri, type),
        _ => ofParameter(uri, name, entry),
      };

  /// The first sentence said of [parameter], which [name] in the library [uri]
  /// takes: a function, a class by one of its constructors or by a static
  /// function that shows it, or one of these alone (`GlassCalendar.range`).
  /// Nothing where it has no comment, null where there is no such parameter.
  String? ofParameter(String uri, String name, String parameter) {
    final [type, ...rest] = name.split('.');
    final element = _libraries[uri]?[type];
    final makers = <ExecutableElement?>[
      if (element is TopLevelFunctionElement) element,
      if (element is InterfaceElement)
        if (rest.isEmpty) ...[
          ...element.constructors,
          ...element.methods.where((method) => method.isStatic),
        ] else
          namedMember(element, rest.single),
    ];
    String? said;
    for (final maker in makers.nonNulls) {
      for (final q in maker.formalParameters) {
        if (q.name != parameter) continue;
        said = firstSentence(documentedBy(q));
        if (said.isNotEmpty) return said;
      }
    }
    return said;
  }
}

/// The function or the constructor of [type] with this name.
ExecutableElement? namedMember(InterfaceElement type, String name) =>
    type.getMethod(name) ?? type.getNamedConstructor(name);

/// What says what [parameter] is for: the field it sets, or the getter of its
/// name, a super class's where it is passed on.
Element? documentedBy(FormalParameterElement parameter) {
  FormalParameterElement? q = parameter;
  while (q is SuperFormalParameterElement) {
    q = q.superConstructorParameter;
  }
  final type = (q ?? parameter).enclosingElement?.enclosingElement;
  final name = parameter.name!;
  return [
    if (q is FieldFormalParameterElement) q.field,
    if (type is InterfaceElement)
      for (final owner in [
        type,
        for (final type in type.allSupertypes) type.element,
      ]) ...[owner.getField(name), owner.getGetter(name)],
  ].nonNulls.where((e) => e.documentationComment != null).firstOrNull;
}

/// The first sentence of [element]'s doc comment, its references as plain code,
/// or nothing where it has none.
String firstSentence(Element? element) => _sentences(element).firstOrNull ?? '';

/// The first sentence of [element]'s doc comment on [parameter] and on none of
/// the [others], for one that has no comment of its own. Nothing where there is
/// none.
String sentenceOn(
  Element element,
  String parameter, {
  required Iterable<String> others,
}) =>
    _sentences(element)
        .where((s) => s.contains('`$parameter`'))
        .where((s) => !others.any((other) => s.contains('`$other`')))
        .firstOrNull ??
    '';

/// The sentences of [element]'s doc comment before its first example.
Iterable<String> _sentences(Element? element) {
  final comment = element?.documentationComment;
  if (comment == null) return const [];
  final text = _plain(comment)
      .replaceAllMapped(_macro, (match) => _template(element!, match[1]!) ?? '')
      .split('```')
      .first
      .replaceAllMapped(RegExp(r'\[([\w.<>]+)\]'), (m) => '`${m[1]}`');
  return [
    for (final paragraph in text.trim().split(RegExp(r'\n\s*\n')))
      ...paragraph
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim()
          .split(RegExp(r'(?<=[.!?]) (?=[A-Z`\[])')),
  ].where((sentence) => sentence.isNotEmpty);
}

String _plain(String comment) => comment
    .split('\n')
    .map((line) => line.replaceFirst(RegExp(r'^\s*///? ?'), ''))
    .where((line) => !_frame.hasMatch(line))
    .join('\n');

/// A line that only frames a piece of a doc comment for dartdoc.
final _frame = RegExp(r'^\s*\{@(template .*|endtemplate)\}\s*$');

/// Where a doc comment takes in such a piece.
final _macro = RegExp(r'\{@macro ([\w.]+)\}');

/// The piece called [name] that comments of [element]'s package share, or those
/// of ui_core.
String? _template(Element element, String name) {
  final library = element.library!;
  for (final package in {library.uri.pathSegments.first, 'ui_core'}) {
    final pieces = _templates[package] ??= _readTemplates(
      library.session.uriConverter.uriToPath(Uri.parse('package:$package/')),
    );
    if (pieces[name] case final piece?) return piece;
  }
  return null;
}

Map<String, String> _readTemplates(String? folder) => {
  if (folder != null)
    for (final file in Directory(folder).listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        for (final match in RegExp(
          r'\{@template ([\w.]+)\}\n(.*?)\{@endtemplate\}',
          dotAll: true,
        ).allMatches(file.readAsStringSync()))
          match[1]!: _plain(match[2]!).trim(),
};

final _templates = <String, Map<String, String>>{};
