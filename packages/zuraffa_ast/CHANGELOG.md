## 8.0.0-dev.82 - 2027-01-02

Lockstep 8.0.0-dev.82 release: `zorphy`/`zorphy_annotation ^5.0.1`, `build_runner ^2.17.2`, `test ^1.32.0`, Dart `^3.14.0`.

## 8.0.0-dev.72 - 2026-12-30

Release 8.0.0-dev.72: core/codegen 8.0.0-dev.72, zorphy 3.11.8, zuraffa_ci 1.5.13, mutation_test 2.0.11, mutation_gate 0.20.2

## 8.0.0-dev.70 - 2026-12-28

8.0.0-dev.70 train line: zorphy_annotation ^3.11.7, zorphy 3.11.7; version bumped with the zuraffa_ui root to 8.0.0-dev.70.

## 8.0.0-dev.66 - 2026-12-25

8.0.0-dev.66 train line (core/codegen/zuraffa/flutter dev.66), zorphy 3.11.4, mutation_gate 0.19.0, mutation_test 2.0.7, zuraffa_ci 1.5.8.

## 8.0.0-dev.63 - 2026-12-23

dev.63 release: zorphy 3.11.2, zuraffa_ci 1.5.7, mutation_test 2.0.5, mutation_gate 0.18.7

## 8.0.0-dev.61 - 2026-12-23

dev.61 release: zorphy 3.11.1, zuraffa_ci 1.5.5, mutation_test 2.0.4, mutation_gate 0.18.6

## 8.0.0-dev.60 - 2026-12-22

dev.60 release: zorphy 3.11.0, zuraffa_ci 1.5.4, mutation_test 2.0.3, mutation_gate 0.18.5

## 8.0.0-dev.59 - 2026-12-22

dev.59 release: zorphy 3.11.0, zuraffa_ci 1.5.4, mutation_test 2.0.3, mutation_gate 0.18.5

## 8.0.0-dev.58 - 2026-12-21

- Mono-version fleet alignment to 8.0.0-dev.58; internal dependencies refreshed; xml override 7.1.0.

## 8.0.0-dev.55 - 2026-12-20

- Align the AST package to 8.0.0-dev.55 and Zorphy / Zorphy Annotation 3.10.1.

## 8.0.0-dev.47 - 2026-12-17

8.0.0-dev.47: zorphy 3.9.6 line alignment

## 8.0.0-dev.46 - 2026-12-17

8.0.0-dev.46: carry the closed-upstream fix #2156 so locked consumers can proceed

## 8.0.0-dev.45 - 2026-12-17

Zuraffa 8.0.0-dev.45: zorphy ^3.9.5, zuraffa_core ^8.0.0-dev.45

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
