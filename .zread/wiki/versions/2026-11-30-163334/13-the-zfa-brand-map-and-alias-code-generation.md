To maintain a frictionless, continuously merging lineage with upstream `nank1ro/flutter-shadcn-ui` while presenting a cohesive, brand-pure API to downstream consumers, Zuraffa UI separates **engine identity** from **consumer vocabulary**. Rather than rewriting thousands of lines of upstream `Shad*` widget declarations across `lib/src/`—which would guarantee perpetual merge conflicts—the engine remains byte-compatible with upstream under its original `Shad*` names. Above this substrate, the **Zfa brand map** (`lib/src/identified/mapping/zfa_engine_aliases.dart`) projects a complete one-to-one `Zfa*` naming surface via code generation (`scripts/generate_zfa_aliases.dart`) and continuous drift verification (`test/identified/zfa_alias_coverage_test.dart`). This page analyzes the first principles of the brand map, the mechanics of the alias code generator, how certified wrappers and theme seams interact with generated aliases, and how automated CI gates prevent vocabulary drift across upstream syncs.

## First Principles: Preserving Engine Topology for Mechanical Upstream Merges
The foundational constraint governing Zuraffa UI's architecture is **upstream merge linearity**. Because the fork continuously tracks `nank1ro/flutter-shadcn-ui`, any modification to upstream engine files inside `lib/src/` (such as renaming `ShadButton` to `ZfaButton` directly in `lib/src/components/button.dart`) transforms routine upstream merges into large-scale textual conflicts. By keeping all engine declarations in their upstream `Shad*` spelling and isolating fork-specific code inside `lib/src/identified/`, upstream commits apply cleanly and mechanically. However, leaving raw `Shad*` names exposed to skin developers would leak the upstream lineage into consumer codebases. Resolving this tension requires an **anti-corruption vocabulary layer** that satisfies two opposing requirements simultaneously: the engine must never be mutated to accommodate the brand, and the consumer must never have to type an upstream `Shad*` identifier.

Dart's `typedef` and top-level `final`/`const` alias constructs provide a **zero-cost, compile-time projection** that satisfies both constraints without runtime dispatch overhead or wrapper instantiation. When a consumer writes `ZfaTooltip`, the Dart analyzer and VM resolve it identically to `ShadTooltip` at compile time, while the source code remains completely insulated from upstream naming. Across the engine's 120 exported libraries, this projection covers **256 public declarations**, ranging from core widgets and controllers to theme definitions, responsive breakpoints, form fields, and UINode generative-UI primitives.

Sources: [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L1-L12), [zfa.dart](lib/zfa.dart#L1-L17), [AGENTS.md](AGENTS.md#L154-L172)

## Vocabulary Topology and Module Interaction
Zuraffa UI exposes a layered vocabulary topology in which three distinct categories of `Zfa*` symbols coexist across two public library barrels: `package:zuraffa_ui/zuraffa_ui.dart` (the restricted skin barrel), `package:zuraffa_ui/zfa.dart` (the full engine + certified surface barrel), and the internal `lib/src/identified/` implementation directory. Understanding how these modules interact is prerequisite to understanding why the alias generator maintains an exemption list and why certified wrappers selectively import the generated map.

In the diagram below, solid arrows represent Dart `export` directives that compose each public barrel, while dashed arrows represent internal `import` dependencies from the identified layer into the raw engine and the generated brand map.

```mermaid
graph TD
    ConsumerSkin["Consumer Skin (Restricted)"] -->|import| BarrelSkin["lib/zuraffa_ui.dart<br/>(Certified Barrel)"]
    ConsumerFull["Consumer App / Engine User"] -->|import| BarrelEngine["lib/zfa.dart<br/>(Full Engine + Certified Barrel)"]

    BarrelSkin -->|exports| AppShell["src/identified/app/zuraffa_app.dart<br/>ZuraffaApp"]
    BarrelSkin -->|exports| CertifiedComps["src/identified/components/*.dart<br/>ZfaButton, ZfaCard, ZfaInput,<br/>ZfaSheet, ZfaDialog, ZfaToaster"]
    BarrelSkin -->|exports| ThemeSeam["src/identified/theme/zfa_theme.dart<br/>ZfaTheme, ZfaThemeData"]
    BarrelSkin -->|exports| ContractKit["src/identified/contract/skin_contract_kit.dart<br/>ZfaContract, ZfaAuditBus"]

    BarrelEngine -->|exports| EngineExports["src/app.dart, src/components/*,<br/>src/theme/*, src/utils/*, uinode.dart"]
    BarrelEngine -->|exports| BrandMap["src/identified/mapping/zfa_engine_aliases.dart<br/>(256 Generated Zfa* Aliases)"]
    BarrelEngine -->|exports| BarrelSkin

    CertifiedComps -.->|imports ZfaButtonVariant,<br/>ZfaButtonSize, ZfaToasterState| BrandMap
    CertifiedComps -.->|composes| EngineExports
    AppShell -.->|composes| EngineExports
    ThemeSeam -.->|aliases| EngineExports
    BrandMap -.->|typedef / const aliases| EngineExports

    Generator["scripts/generate_zfa_aliases.dart"] -->|reads BarrelEngine & EngineExports| Generator
    Generator -->|writes| BrandMap
    CoverageTest["test/identified/zfa_alias_coverage_test.dart"] -->|verifies zero drift| BrandMap
    CoverageTest -->|walks export graph| BarrelEngine
```

### Comparison of Vocabulary Categories and Import Surfaces
The brand map does not blindly alias every symbol exported by the engine; instead, it cooperates with hand-written certified wrappers and theme seams to ensure that each engine concept has a single, unambiguous `Zfa*` identity. The table below contrasts the three categories of `Zfa*` symbols, their physical locations, how they relate to `Shad*` engine declarations, and which public barrel exposes them.

| Vocabulary Category | Physical Location | Mechanism & Relationship to Engine | Exposed by `zuraffa_ui.dart` | Exposed by `zfa.dart` |
| --- | --- | --- | --- | --- |
| **Certified Wrappers & App Shell** | `lib/src/identified/app/`, `lib/src/identified/components/` | Hand-written `StatelessWidget`/`StatefulWidget` wrappers composing `Shad*` widgets and implementing `ZfaContract` (`contractId`, `contractEnabled`) | Yes (direct export) | Yes (re-exported via `export 'zuraffa_ui.dart'`) |
| **Theme Alias Seam** | `lib/src/identified/theme/zfa_theme.dart` | Manual `typedef ZfaTheme = ShadTheme;` and `typedef ZfaThemeData = ShadThemeData;` plus `ThemeMode` re-export | Yes (direct export) | Yes (re-exported via `export 'zuraffa_ui.dart'`) |
| **Generated Engine Brand Map** | `lib/src/identified/mapping/zfa_engine_aliases.dart` | Automated `typedef ZfaX = ShadX;` and `const zfaFn = shadFn;` for 256 remaining public engine symbols | No (except enum re-exports in `zfa_button.dart`) | Yes (direct export) |

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [zfa.dart](lib/zfa.dart#L19-L203), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L1-L23), [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L1-L12)

## The Alias Generation Pipeline (`scripts/generate_zfa_aliases.dart`)
The code generator (`scripts/generate_zfa_aliases.dart`) is a standalone Dart script executed via `dart run scripts/generate_zfa_aliases.dart`. It operates as a deterministic compiler pass over the engine's source tree, transforming raw `Shad*` declarations into formatted `Zfa*` Dart declarations. Its execution proceeds through five sequential phases: **barrel traversal**, **line-level declaration parsing**, **exemption and seam filtering**, **identifier rewriting and generic resolution**, and **formatted artifact emission**.

```mermaid
flowchart TD
    Start(["dart run scripts/generate_zfa_aliases.dart"]) --> ReadBarrel["Read lib/zfa.dart"]
    ReadBarrel --> WalkGraph["_exportedEngineFiles:<br/>Walk relative export & part directives<br/>Skip package:/dart: and _mappingPath"]
    WalkGraph --> ParseLines["_parseDeclaration on each line:<br/>type | variable | function | extension"]
    ParseLines --> Filter{"Passes Filters?"}
    Filter -->|"Contains 'Shad', not private (_),<br/>not in _alreadyIdentified, not $$ seam"| Rewrite["_aliasFor(name):<br/>name.replaceFirst('Shad', 'Zfa')"]
    Filter -->|"Named Shad* extension"| DocExt["Record in extensions list<br/>for header comment"]
    Filter -->|"Unrelated or $$ seam"| Skip["Skip"]
    Rewrite --> GenParams["Extract generic type parameters<br/>(keep bounds, strip defaults)"]
    GenParams --> Emit["Emit typedef or const<br/>with 80-char line wrapping"]
    DocExt --> Emit
    Emit --> Write["Write lib/src/identified/mapping/zfa_engine_aliases.dart"]
```

### Phase 1: Recursive Export and Part Graph Traversal
The generator begins by reading `lib/zfa.dart` and invoking `_exportedEngineFiles`. Starting from the relative `export` directives in `lib/zfa.dart`, it performs a depth-first traversal of all relative `export` and `part` directives across the `lib/` directory. External directives (`package:` and `dart:`) terminate traversal branches because they leave the repository's engine tree. Crucially, `_exportedEngineFiles` explicitly skips `_mappingPath` (`src/identified/mapping/zfa_engine_aliases.dart`) so that the generator never reads back its own previously generated `Zfa*` declarations as if they were engine inputs. Each `part` file is mapped to its parent library file so that the generator emits the proper `import 'package:zuraffa_ui/<library>';` statement when aliasing declarations defined in a `part` file. Because `lib/zfa.dart` re-exports both the raw engine files and `zuraffa_ui.dart` (which in turn re-exports `src/identified/**`), the graph walk covers the entire `lib/` tree while skipping `src/identified/mapping/zfa_engine_aliases.dart`.

Sources: [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L242-L318), [zfa.dart](lib/zfa.dart#L46-L199)

### Phase 2: Declaration Parsing and Classification
For each line in every traversed library file, `_parseDeclaration` evaluates four ordered regular expressions (`_typeDeclaration`, `_extensionDeclaration`, `_variableDeclaration`, `_functionDeclaration`) to construct `_Declaration` objects. Each `_Declaration` records the identifier `name`, a `kind` (`type`, `variable`, `function`, or `extension`), and—for generic types—the raw `<...>` type parameter substring extracted by balanced angle-bracket scanning (`_typeParameters`). Distinguishing between `type` declarations (`class`, `mixin`, `enum`, `typedef`, including `abstract`, `sealed`, `final`, `base`, and `interface` modifiers) and `variable`/`function` declarations is essential because Dart requires `typedef ZfaX<T> = ShadX<T>;` for types, whereas top-level functions and constants are aliased via `const showZfaDialog = showShadDialog;`.

Sources: [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L35-L62), [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L320-L350)

### Phase 3: Filtering, Exemptions, and Zorphy Seam Exclusion
Before a parsed declaration is aliased, it passes through four exclusion gates in `main()`:
1. **Upstream Name Filter**: The declaration's name must contain `'Shad'` and must not start with `'_'`. Non-`Shad` helper symbols exported by the engine are left untouched.
2. **Certified & Theme Exemption (`_alreadyIdentified`)**: Eight engine classes (`ShadButton`, `ShadCard`, `ShadDialog`, `ShadInput`, `ShadSheet`, `ShadToaster`, `ShadTheme`, `ShadThemeData`) already possess hand-authored `Zfa*` counterparts in `lib/src/identified/components/` and `lib/src/identified/theme/zfa_theme.dart`. Aliasing them in the generated map would create duplicate `Zfa*` declarations when `lib/zfa.dart` exports both `zfa_engine_aliases.dart` and `zuraffa_ui.dart`.
3. **Zorphy Codegen Seam Exclusion (`$$*`)**: The UINode substrate uses `zorphy` (`zorphy_annotation` / `zorphy`) to generate sealed union classes from written `abstract class $$ShadNode` templates. Because Dart cannot export or alias an abstract `$$ShadNode` into a valid public identifier (a naive rewrite would produce an illegal `$$Zfa*` shape), the generator skips any declaration starting with `$$` (both types and extensions), aliasing only the generated sealed `ShadNode`.
4. **Extension Documentation**: Because Dart does not permit `typedef` aliases for `extension` declarations (extensions are invoked via dot notation and never referenced as standalone types), named `Shad*` extensions (such as `ShadNodeX`, `ShadDurationExt`, `ShadDateTime`, `ShadBreakpointsExt`) are collected and documented in the generated file's header comments rather than emitted as `typedef`s.

Sources: [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L19-L33), [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L82-L121), [zfa_alias_codegen_seam_test.dart](test/identified/zfa_alias_codegen_seam_test.dart#L5-L64)

### Phase 4 & 5: Alias Shape Transformation, Generic Preservation, and Emission
The core naming function `_aliasFor(String name)` is defined as `name.replaceFirst('Shad', 'Zfa')`. Replacing only the **first** occurrence of `'Shad'` produces two valid syntactic shapes and prevents mid-identifier corruption (such as mangling `ShadShadows` into `ZfaZfaows`). For generic types, `_typeParameterDeclarations` preserves generic bounds (e.g., `<F extends ShadFormBuilderField<T>, T>`) while stripping default values via `_stripDefault`, and `_typeParameterNames` extracts the parameter names (`F, T`) for the right-hand side of the `typedef`. Finally, `_write` wraps lines exceeding 80 characters after `=`, matching `dart format` conventions so that regenerating the map produces zero formatting diffs.

| Engine Declaration Shape | Example Engine Identifier | Generated Zfa Alias | Emission Form in `zfa_engine_aliases.dart` |
| --- | --- | --- | --- |
| **Leading `Shad*` Type (Non-generic)** | `ShadTooltip` | `ZfaTooltip` | `typedef ZfaTooltip = ShadTooltip;` |
| **Leading `Shad*` Generic Type** | `ShadSelect<T>` | `ZfaSelect<T>` | `typedef ZfaSelect<T> = ShadSelect<T>;` |
| **Bounded Generic Type** | `ShadFormBuilderFieldState<F, T>` | `ZfaFormBuilderFieldState<F, T>` | `typedef ZfaFormBuilderFieldState<F extends ShadFormBuilderField<T>, T> = ShadFormBuilderFieldState<F, T>;` |
| **Imperative Helper (`showShad*`)** | `showShadDialog` | `showZfaDialog` | `const showZfaDialog = showShadDialog;` |
| **Imperative Sheet Helper (`showShad*`)** | `showShadSheet` | `showZfaSheet` | `const showZfaSheet = showShadSheet;` |
| **Restorable State (`RestorableShad*`)** | `RestorableShadTabsController` | `RestorableZfaTabsController` | `typedef RestorableZfaTabsController<T> = RestorableShadTabsController<T>;` |
| **Localization Globals (`GlobalShad*`)** | `GlobalShadLocalizations` | `GlobalZfaLocalizations` | `const GlobalZfaLocalizations = GlobalShadLocalizations;` |
| **Zorphy Seam (`$$Shad*`)** | `$$ShadNode` | *(Skipped; aliases `ShadNode`)* | `typedef ZfaNode = ShadNode;` |
| **Named Extension (`Shad*Ext`)** | `ShadDurationExt` | *(Unaliasable in Dart)* | Documented in header comment (`//   ShadDurationExt`) |

Sources: [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L181-L240), [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L352-L425), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L488-L494), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L518-L527), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L648-L656)

## Integration with Certified Wrappers and Theme Seams
While `lib/zuraffa_ui.dart` strictly limits its exports to `lib/src/identified/` to shield skin developers from raw engine types, certified components occasionally require specific engine enums or state types in their public constructor signatures—most notably `ZfaButton` and `ZfaToaster`. Rather than duplicating enum declarations or forcing consumers to import `package:zuraffa_ui/zfa.dart` just to pass a button variant or size, `zfa_button.dart` selectively re-exports `ZfaButtonSize` and `ZfaButtonVariant` from `zfa_engine_aliases.dart`, and `zfa_toaster.dart` imports `ZfaToasterState` from the same map. Because `zfa_engine_aliases.dart` only aliases the 256 engine symbols not already certified (having skipped `ShadButton`, `ShadToaster`, `ShadTheme`, etc.), there is zero collision between the certified wrappers in `zuraffa_ui.dart` and the generated aliases in `zfa.dart`. Similarly, `zfa_theme.dart` manually defines `typedef ZfaTheme = ShadTheme;` and `typedef ZfaThemeData = ShadThemeData;` and re-exports `ThemeMode` from `material_ui`, providing a single canonical declaration shared by both barrels.

Sources: [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L5-L11), [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L156-L176), [zfa_toaster.dart](lib/src/identified/components/zfa_toaster.dart#L1-L45), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L4-L23), [zfa.dart](lib/zfa.dart#L39-L43)

## Drift Verification and Mutation Guards
A generated artifact is only reliable if the generator and the artifact cannot silently diverge from the engine. Zuraffa UI enforces this invariant through two complementary test suites in `test/identified/`: **structural coverage and shape verification** (`test/identified/zfa_alias_coverage_test.dart`) and **isolated generator fixture execution** (`test/identified/zfa_alias_codegen_seam_test.dart`).

`zfa_alias_coverage_test.dart` independently re-implements the export-graph walker (`_exportedEngineFiles`) and declaration regexes over `lib/zfa.dart`, then parses `lib/src/identified/mapping/zfa_engine_aliases.dart` to assert five structural properties:
1. **Complete Type Coverage**: Every public `Shad*` type reachable from `lib/zfa.dart` (minus `_alreadyIdentified`) has a corresponding `typedef Zfa* = Shad*;`.
2. **Complete Value Coverage**: Every public `Shad*` top-level function and variable has a corresponding `Zfa* = Shad*;` alias.
3. **Zero Stale Aliases**: Every alias present in `zfa_engine_aliases.dart` corresponds to an active `Shad*` declaration in the engine.
4. **Strict Alias Shape Compliance**: Every alias key either starts with `Zfa` or belongs to the documented prefixed families (`showShad*`, `GlobalShad*`, `RestorableShad*`), preventing regressions of the `replaceFirst` bug class.
5. **Extension Header Completeness & Compile-Time Resolution**: Every non-exempt `Shad*` extension is documented in the generated header, and 18 representative `Zfa*` types plus the generic `showZfaDialog<int>` function compile and resolve through `package:zuraffa_ui/zfa.dart`.

In addition, mutation verification records confirm that deleting a real alias (such as `typedef ZfaState = ShadState;`) immediately triggers a test failure in `zfa_alias_coverage_test.dart`, while `zfa_alias_codegen_seam_test.dart` executes `scripts/generate_zfa_aliases.dart` against a temporary fixture repository containing `$$ShadNode` to verify that Zorphy codegen seams are never emitted as `$$Zfa*` declarations.

Sources: [zfa_alias_coverage_test.dart](test/identified/zfa_alias_coverage_test.dart#L6-L27), [zfa_alias_coverage_test.dart](test/identified/zfa_alias_coverage_test.dart#L69-L199), [zfa_alias_codegen_seam_test.dart](test/identified/zfa_alias_codegen_seam_test.dart#L14-L65), [verification.md](tdd/verification.md#L51-L76)

## Automated Regeneration in the Upstream Sync Workflow
The brand map's resilience to upstream evolution is operationalized in `.github/workflows/sync-upstream.yml` and `.github/FORK_OWNED_FILES`. Both `lib/zfa.dart` (via its `export 'src/identified/mapping/zfa_engine_aliases.dart';` marker), `lib/src/identified/mapping/zfa_engine_aliases.dart`, and `scripts/generate_zfa_aliases.dart` are registered as fork-owned files with survival markers. Whenever the scheduled daily sync merges `upstream/main` cleanly, the workflow verifies all fork-owned markers, executes `dart scripts/generate_zfa_aliases.dart` (followed by `.github/scripts/generate_hashes.sh`), and commits any newly added or removed engine aliases on top of the merge commit before pushing to `master`. If a merge conflict occurs, the procedure in the opened `sync`-labelled issue instructs maintainers to resolve conflicts preserving the fork surface and rerun `dart run scripts/generate_zfa_aliases.dart`.

Sources: [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L16-L32), [sync-upstream.yml](.github/workflows/sync-upstream.yml#L1-L17), [sync-upstream.yml](.github/workflows/sync-upstream.yml#L289-L313), [AGENTS.md](AGENTS.md#L159-L172)

## Next Steps
Having examined how the Zfa brand map and code generation pipeline maintain a complete `Zfa*` projection over the upstream engine, continue your exploration of the package's layered architecture and verification gates:
- **Explore the remaining public libraries and their boundaries**: [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface)
- **Examine the hand-written wrappers and contract protocol built atop the brand map**: [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol)
- **Review the fork lineage model and upstream merge policy**: [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model)
- **Inspect the local and CI verification gates that enforce repository invariants**: [Local CI Runner and Import Hygiene Gates](26-local-ci-runner-and-import-hygiene-gates)