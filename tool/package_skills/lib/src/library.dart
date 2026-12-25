import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/file_system/overlay_file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:path/path.dart' as p;

import 'workspace.dart';

/// A package's public names, as the analyzer resolves them.
class PackageLibrary {
  PackageLibrary._(this.package, this._folder, this._files, this._contexts);

  /// Opens [package] of [workspace].
  static Future<PackageLibrary> open(
    Workspace workspace,
    String package,
  ) async {
    final folder = p.join(workspace.root, 'packages', package);
    final files = OverlayResourceProvider(PhysicalResourceProvider.INSTANCE);
    final contexts = AnalysisContextCollection(
      includedPaths: [folder],
      resourceProvider: files,
      sdkPath: workspace.dartSdk,
    );
    final library = PackageLibrary._(package, folder, files, contexts);
    final result = await contexts
        .contextFor(folder)
        .currentSession
        .getLibraryByUri('package:$package/$package.dart');
    if (result is! LibraryElementResult) {
      throw StateError('$package does not resolve: $result');
    }
    library._names = result.element.exportNamespace.definedNames2;
    return library;
  }

  /// The package.
  final String package;

  final String _folder;
  final OverlayResourceProvider _files;
  final AnalysisContextCollection _contexts;
  late final Map<String, Element> _names;
  int _count = 0;

  /// What the package calls [name], or null.
  Element? operator [](String name) => _names[name];

  /// Whether [name], or one of its constructors and static functions, takes a
  /// parameter called [parameter].
  bool takes(String name, String parameter) {
    final element = this[name];
    return [
      if (element is TopLevelFunctionElement) element,
      if (element is InterfaceElement) ...[
        ...element.constructors,
        ...element.methods.where((method) => method.isStatic),
      ],
    ].any((maker) => maker.formalParameters.any((q) => q.name == parameter));
  }

  /// What [name] takes: the arguments written without a name, the named ones it
  /// needs, and the others.
  (List<String> first, List<String> needs, List<String> takes) parameters(
    String name,
  ) {
    final [type, ...rest] = name.split('.');
    final element = this[type];
    final maker = switch (element) {
      TopLevelFunctionElement() => element,
      InterfaceElement() when rest.isNotEmpty => _named(element, rest.single),
      InterfaceElement() =>
        element.constructors
                .where((c) => !c.name!.startsWith('_'))
                .firstOrNull ??
            element.methods
                .where((m) => m.isStatic && m.name!.startsWith('show'))
                .firstOrNull,
      _ => null,
    };
    if (maker == null) return (const [], const [], const []);
    const everywhere = {'focusNode', 'autofocus', 'semanticLabel'};
    final all = [
      for (final q in _shown(maker))
        if (!everywhere.contains(q.name)) q,
    ];
    return (
      [
        for (final q in all)
          if (q.isPositional) q.name!,
      ],
      [
        for (final q in all)
          if (q.isNamed && q.isRequired) q.name!,
      ],
      [
        for (final q in all)
          if (q.isNamed && !q.isRequired) q.name!,
      ],
    );
  }

  /// The errors in [code], read as a file of the package's tests. Nothing is
  /// written to disk.
  Future<List<CodeError>> errors(String code) async {
    final path = p.join(_folder, 'test', 'skill_code_${_count++}.dart');
    _files.setOverlay(path, content: code, modificationStamp: _count);
    final context = _contexts.contextFor(_folder)..changeFile(path);
    await context.applyPendingFileChanges();
    final result = await context.currentSession.getResolvedUnit(path);
    if (result is! ResolvedUnitResult) {
      throw StateError('The code does not resolve: $result');
    }
    return [
      for (final diagnostic in result.diagnostics)
        CodeError(
          diagnostic.diagnosticCode.lowerCaseName,
          diagnostic.message,
          result.lineInfo.getLocation(diagnostic.offset).lineNumber,
          diagnostic.severity.name.toLowerCase() == 'error',
        ),
    ];
  }

  /// [name] as a reference entry: how it is made, with every parameter.
  /// [notes] are the documentation's own words for some parameters.
  String describe(String name, {Map<String, String> notes = const {}}) {
    final [type, ...rest] = name.split('.');
    final element = this[type];
    if (element == null) throw StateError('$package has no $type');
    if (element is TopLevelFunctionElement) {
      return _signature(element, element.name!, notes);
    }
    if (element is EnumElement) return _enumLine(element);
    if (element is! InterfaceElement) return '`$type`';
    if (rest.isNotEmpty) {
      final maker = _named(element, rest.single);
      if (maker == null) throw StateError('$type has no ${rest.single}');
      return _signature(maker, name, notes);
    }
    final makers = [
      if (element is! ClassElement || !element.isAbstract)
        for (final constructor in element.constructors)
          if (!constructor.name!.startsWith('_')) constructor,
    ];
    final show = [
      for (final method in element.methods)
        if (method.isStatic &&
            method.name!.startsWith('show') &&
            method.metadata.annotations.every((a) => !a.isDeprecated))
          method,
    ];
    final out = StringBuffer();
    Set<String>? first;
    for (final maker in makers) {
      final typed = _typed(element);
      final called = maker.name == 'new' ? typed : '$typed.${maker.name}';
      final names = {for (final q in _shown(maker)) q.name!};
      if (first == null) {
        first = names;
        out.writeln(_signature(maker, called, notes));
      } else {
        final more = _shown(maker).where((q) => !first!.contains(q.name));
        final less = first.difference(names);
        out.writeln(
          [
            '`$called(…)`: ${_sentence(maker.documentationComment)}',
            if (more.isNotEmpty)
              'Also takes ${more.map((q) => '`${_short(q)}`').join(', ')}.',
            if (less.isNotEmpty)
              'Without ${less.map((n) => '`$n`').join(', ')}.',
          ].join(' ').replaceAll('  ', ' '),
        );
      }
      out.writeln();
    }
    for (final method in show) {
      out
        ..writeln(_signature(method, '$type.${method.name}', notes))
        ..writeln();
    }
    return out.toString().trim();
  }

  /// The look's own classes that [names] take as parameters, and those in
  /// [code], each once, without the [except]ed.
  List<String> related(
    Iterable<String> names, {
    required String prefix,
    String code = '',
    Set<String> except = const {},
  }) {
    final found = <String>{};
    void take(DartType type) {
      if (type is InterfaceType) {
        final name = type.element.name!;
        if (name.startsWith(prefix)) found.add(name);
        type.typeArguments.forEach(take);
      } else if (type is FunctionType) {
        take(type.returnType);
        for (final q in type.formalParameters) {
          take(q.type);
        }
      }
    }

    for (final name in names) {
      final [type, ...rest] = name.split('.');
      final element = this[type];
      final makers = <ExecutableElement>[
        if (element is TopLevelFunctionElement) element,
        if (element is InterfaceElement && rest.isEmpty) ...[
          ...element.constructors,
          ...element.methods.where(
            (m) => m.isStatic && m.name!.startsWith('show'),
          ),
        ],
        if (element is InterfaceElement && rest.isNotEmpty)
          ?element.getMethod(rest.single),
      ];
      for (final maker in makers) {
        _shown(maker).map((q) => q.type).forEach(take);
      }
    }
    for (final match in RegExp('\\b$prefix\\w+').allMatches(code)) {
      found.add(match[0]!);
    }
    return [
      for (final name in found)
        if (!except.contains(name) &&
            !names.any((n) => n.split('.').first == name) &&
            _usable(this[name]))
          name,
    ]..sort();
  }

  static bool _usable(Element? element) =>
      element is EnumElement ||
      element is TopLevelFunctionElement ||
      element is ClassElement &&
          (!element.isAbstract ||
              element.methods.any(
                (m) => m.isStatic && m.name!.startsWith('show'),
              ));

  /// The public values of [name], each with the first sentence written of it.
  List<(String name, String about)> values(String name) {
    final element = this[name];
    if (element is EnumElement) {
      return [
        for (final value in element.constants)
          (value.name!, _sentence(value.documentationComment)),
      ];
    }
    if (element is! InterfaceElement) {
      throw StateError('$package has no $name to list');
    }
    final statics = [
      for (final getter in element.getters)
        if (getter.isStatic && _listed(getter)) getter,
    ];
    final getters = statics.isNotEmpty
        ? statics
        : [
            for (final getter in element.getters)
              if (_listed(getter)) getter,
          ];
    return [
      for (final getter in getters)
        (
          getter.name!,
          _sentence(
            getter.documentationComment ?? getter.variable.documentationComment,
          ),
        ),
      if (statics.isNotEmpty)
        for (final method in element.methods)
          if (method.isStatic && _isPublic(method))
            (
              '${method.name}(${[for (final q in method.formalParameters)
                if (q.isPositional) q.name].join(', ')})',
              _sentence(method.documentationComment),
            ),
    ];
  }

  static bool _isPublic(Element element) =>
      !element.name!.startsWith('_') &&
      element.metadata.annotations.every((a) => !a.isDeprecated);

  static bool _listed(GetterElement getter) =>
      _isPublic(getter) &&
      getter.returnType.element?.name != 'Map' &&
      !const {'hashCode', 'runtimeType'}.contains(getter.name);

  // Parameters every part has and no screen needs explained.
  static const _common = {'key', 'style', 'restorationId'};

  static List<FormalParameterElement> _shown(ExecutableElement element) => [
    for (final parameter in element.formalParameters)
      if (!_common.contains(parameter.name) &&
          parameter.metadata.annotations.every((a) => !a.isDeprecated))
        parameter,
  ];

  static String _typed(InterfaceElement element) {
    final types = element.typeParameters.map((t) => t.name).join(', ');
    return types.isEmpty ? element.name! : '${element.name}<$types>';
  }

  /// The function or the constructor of [type] with this name.
  static ExecutableElement? _named(InterfaceElement type, String name) =>
      type.getMethod(name) ?? type.getNamedConstructor(name);

  static String _signature(
    ExecutableElement element,
    String called,
    Map<String, String> notes,
  ) {
    final positional = [
      for (final q in _shown(element))
        if (q.isPositional) q.name,
    ].join(', ');
    final returns = element is ConstructorElement
        ? ''
        : ' gives `${_type(element.returnType)}`';
    final generic = element is ConstructorElement
        ? ''
        : element.typeParameters.isEmpty
        ? ''
        : '<${element.typeParameters.map((t) => t.name).join(', ')}>';
    final about = _sentence(element.documentationComment);
    return [
      '`$called$generic($positional${_shown(element).any((q) => q.isNamed)
              ? positional.isEmpty
                    ? '…'
                    : ', …'
              : ''})`'
          '$returns${about.isEmpty || element is ConstructorElement ? '' : ': $about'}',
      '',
      for (final q in _shown(element)) '- `${_short(q)}`${_note(q, notes)}',
    ].join('\n').trim();
  }

  static String _short(FormalParameterElement q) {
    final value = q.defaultValueCode;
    return [
      if (q.isRequiredNamed) 'required ',
      _type(q.type),
      ' ',
      q.name,
      if (value != null && value != 'null' && value.length <= 48) ' = $value',
    ].join();
  }

  static String _note(
    FormalParameterElement parameter,
    Map<String, String> notes,
  ) {
    final said = notes[parameter.name] ?? _sentence(_commentOf(parameter));
    return said.isEmpty ? '' : ': $said';
  }

  static String? _commentOf(FormalParameterElement parameter) {
    FormalParameterElement? q = parameter;
    while (q is SuperFormalParameterElement) {
      q = q.superConstructorParameter;
    }
    if (q is FieldFormalParameterElement) {
      return q.field?.documentationComment ??
          q.field?.getter?.documentationComment;
    }
    final maker = parameter.enclosingElement;
    final type = maker?.enclosingElement;
    if (maker is ConstructorElement && type is InterfaceElement) {
      return type.getField(parameter.name!)?.documentationComment;
    }
    return null;
  }

  static String _type(DartType type) {
    final alias = type.alias;
    if (alias == null) return type.getDisplayString();
    final arguments = alias.typeArguments.map(_type).join(', ');
    final suffix = type.getDisplayString().endsWith('?') ? '?' : '';
    return '${alias.element.name}${arguments.isEmpty ? '' : '<$arguments>'}$suffix';
  }

  static String _enumLine(EnumElement element) =>
      '`${element.name}`: '
      '${element.constants.map((c) => '`${c.name}`').join(', ')}';

  static String _plain(String? comment) => (comment ?? '')
      .split('\n')
      .map((line) => line.replaceFirst(RegExp(r'^\s*///? ?'), ''))
      .join('\n');

  /// The first sentence of a doc comment, its references as plain code.
  static String _sentence(String? comment) {
    if (comment == null || comment.contains('{@macro')) return '';
    final text = _plain(comment)
        .split(RegExp(r'\n\s*\n|```'))
        .first
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final end = RegExp(r'[.!?](?= [A-Z`\[]|$)').firstMatch(text);
    return (end == null ? text : text.substring(0, end.end)).replaceAllMapped(
      RegExp(r'\[([\w.<>]+)\]'),
      (m) => '`${m[1]}`',
    );
  }
}

/// One thing the analyzer says of a piece of code.
class CodeError {
  /// [message], filed under [code], at [line].
  const CodeError(this.code, this.message, this.line, this.isError);

  /// The analyzer's name for it, such as undefined_named_parameter.
  final String code;

  /// What is wrong.
  final String message;

  /// The line, from 1.
  final int line;

  /// Whether it is an error, not a warning or a hint.
  final bool isError;

  /// Whether the code uses a name that does not exist.
  bool get isUnknownName =>
      code.startsWith('undefined_') ||
      code.contains('_undefined_') ||
      const {
        'not_a_type',
        'creation_with_non_type',
        'const_with_non_type',
        'new_with_non_type',
        'non_type_as_type_argument',
        'uri_does_not_exist',
        'invocation_of_non_function',
        'extra_positional_arguments',
        'extra_positional_arguments_could_be_named',
      }.contains(code);

  @override
  String toString() => 'line $line: $message ($code)';
}
