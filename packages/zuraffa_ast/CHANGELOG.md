## 8.0.0-dev.41

- First release: the pure-Dart v8 AST extracted from `zuraffa_ui` (#194). The
  document/node/patch wire API is importable as
  `package:zuraffa_ast/zuraffa_ast.dart` with no Flutter SDK in the dependency
  graph; the Flutter-bound theme tokens stay in `zuraffa_ui`.
- The remaining pure-Dart v8 libraries join the package (#196): the binding
  grammar (`ZfaBindingUri`), `UiScreenSchemaVersion`,
  `UiScreenBoundaryParser`, `UiActionTemplate`, and the JSON-pointer and
  template-span helpers they share. Their pure-Dart tests come along, so
  `dart test` covers the whole AST closure.
