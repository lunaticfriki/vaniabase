// Native AST indexer for the vaniabase monorepo, built on package:analyzer.
//
// Used by ast_graph.py (`--engine dart`), which owns import resolution and
// the boundary rules. Run from tools/ai_governance:
//
//   dart run dart_ast_engine.dart --index --root ../.. --package=core --package=frontend
//   dart run dart_ast_engine.dart --root ../.. --package=core entities/item.dart
//
// Output: a single JSON line {"engine", "files": [{path, imports, classes, methods}]}.
import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class DartAstVisitor extends RecursiveAstVisitor<void> {
  final List<String> classes = [];
  final List<String> methods = [];
  final Set<String> imports = {};

  @override
  void visitImportDirective(ImportDirective node) {
    imports.add(node.uri.stringValue ?? '');
    super.visitImportDirective(node);
  }

  @override
  void visitExportDirective(ExportDirective node) {
    imports.add(node.uri.stringValue ?? '');
    super.visitExportDirective(node);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    classes.add(node.namePart.typeName.lexeme);
    super.visitClassDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    methods.add(node.name.lexeme);
    super.visitMethodDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    methods.add(node.name.lexeme);
    super.visitFunctionDeclaration(node);
  }
}

void main(List<String> args) {
  var root = '.';
  final packages = <String>[];
  String? target;

  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (a == '--root') {
      root = args[++i];
    } else if (a.startsWith('--package=')) {
      packages.add(a.substring('--package='.length));
    } else if (a == '--index') {
      // default mode; kept for explicitness
    } else {
      target = a;
    }
  }
  if (packages.isEmpty) packages.addAll(['core', 'frontend']);

  final rootDir = Directory(root).absolute;
  final rootPath = rootDir.uri.normalizePath().toFilePath();
  final files = <Map<String, dynamic>>[];

  for (final pkg in packages) {
    final libDir = Directory('${rootDir.path}/$pkg/lib');
    if (!libDir.existsSync()) {
      stderr.writeln('Warning: $pkg/lib not found under $rootPath');
      continue;
    }
    final dartFiles = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    for (final file in dartFiles) {
      final absPath = file.absolute.uri.normalizePath().toFilePath();
      final relPath = absPath.substring(rootPath.length).replaceAll('\\', '/');
      if (target != null && !(relPath == target || relPath.endsWith('/$target'))) continue;
      try {
        final parseResult = parseString(content: file.readAsStringSync(), throwIfDiagnostics: false);
        final visitor = DartAstVisitor();
        parseResult.unit.accept(visitor);
        files.add({
          'path': relPath,
          'imports': visitor.imports.toList()..sort(),
          'classes': visitor.classes,
          'methods': visitor.methods,
        });
      } catch (e) {
        stderr.writeln('Skipping unparseable $relPath: $e');
      }
    }
  }

  files.sort((a, b) => (a['path'] as String).compareTo(b['path'] as String));
  print(jsonEncode({'engine': 'package:analyzer', 'files': files}));
}
