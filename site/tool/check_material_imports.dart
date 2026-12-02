import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

/// Material also exports Flutter widgets. An import used only for those
/// widgets compiles, even though the example has no Material dependency.
class _MaterialUse extends RecursiveAstVisitor<void> {
  bool found = false;

  void note(Element? element) {
    if (element?.library?.uri.toString().startsWith('package:material_ui/') ==
        true) {
      found = true;
    }
  }

  @override
  void visitNamedType(NamedType node) {
    note(node.element);
    super.visitNamedType(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    note(node.element);
    super.visitSimpleIdentifier(node);
  }
}

Future<void> main() async {
  final site = File.fromUri(Platform.script).parent.parent;
  final sources = [
    Directory.fromUri(site.uri.resolve('examples/lib/')),
    for (final member in Directory.fromUri(
      site.uri.resolve('study/'),
    ).listSync().whereType<Directory>())
      if (Directory.fromUri(member.uri.resolve('lib/')).existsSync())
        Directory.fromUri(member.uri.resolve('lib/')),
  ];
  final analysis = AnalysisContextCollection(
    includedPaths: [site.absolute.path],
  );
  var checked = 0;
  for (final dir in sources) {
    for (final file in dir.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') ||
          !RegExp(r'''import\s+['"]package:material_ui/''')
              .hasMatch(file.readAsStringSync())) {
        continue;
      }
      final session = analysis.contextFor(file.path).currentSession;
      final result = await session.getResolvedLibrary(file.path);
      if (result is! ResolvedLibraryResult) {
        throw StateError('Could not resolve ${file.path}');
      }
      final uses = _MaterialUse();
      for (final unit in result.units) {
        for (final declaration in unit.unit.declarations) {
          declaration.accept(uses);
        }
      }
      if (!uses.found) {
        stderr.writeln(
          'Material import without a Material name in ${file.path}',
        );
        exitCode = 1;
      }
      checked++;
    }
  }
  stdout.writeln('Checked $checked libraries that import Material.');
  await analysis.dispose();
}
