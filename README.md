<!-- ZURAFFA-LAUNCH-PROMO (valid until Dec 1, 2026) -->
## 🦒 [Zuraffa Browser](https://zuraffa.com) — now live

<div align="center">
  <a href="https://zuraffa.com"><img src="https://zuraffa.com/img/zuraffa-browser-home.jpg" alt="Zuraffa Browser — 10 Browsers. One window." width="800"></a>
</div>

**[Zuraffa Browser](https://zuraffa.com)** — the multi-tasking browser for AI agents & humans — is live on the [Mac App Store](https://apps.apple.com/app/id6811352058).

🎁 **Launch offer: 6 months free with code `ZURAFFA`** — no credit card, no subscription, no payment. Redeem in-app until **Dec 1, 2026**.

---

# Zuraffa UI

> `zuraffa_ui` — the skin lane's certified vocabulary: identified Zfa
> components + `ZuraffaApp`, repackaged end to end from the
> [`shadcn_ui`](https://github.com/nank1ro/flutter-shadcn-ui) Flutter port
> (fork of nank1ro/flutter-shadcn-ui at `shadcn_ui` 0.56.3, base fork SHA
> `afc95690e53629324ddbf094ca78021f56848bd4`).

## Skin lane usage (certified surface)

```yaml
dependencies:
  zuraffa_ui: ^8.0.0-dev.72
```

```dart
import 'package:zuraffa_ui/zuraffa_ui.dart';

ZuraffaApp(
  theme: ZfaThemeData(brightness: Brightness.dark),
  home: const SkinShell(),
)
```

`ZfaButton`, `ZfaInput`, `ZfaCard`, `ZfaSheet`, `ZfaDialog`, `ZfaToaster` each
carry the typed contract protocol (`contractId` / `contractEnabled`), so
runtime contract auditors, xray decks and slice manifests can identify them
without grepping.

## Facades and the single-source rule

`zuraffa_ui` >= 8.0.0-dev.66 depends on the `zuraffa_flutter` facade
(`ZuraffaApp`, `ZfaScope`, the runtime seams) — the UI stack composes with the
facade instead of parallel-wiring a second runtime (arrrrny/zuraffa_ui#186).
Pub resolves one package from one source per resolution, so a consumer that
wants `zuraffa_ui` and a `zuraffa_flutter` checkout must take both from the
same source. Three recipes, all measured on this checkout (Flutter 3.50.1,
Dart 3.14.0, 2026-12-31):

1. **Both from pub.dev (default).** `zuraffa_ui: ^8.0.0-dev.72` pulls the
   facade from hosted; nothing else to do.

2. **pub workspace** (what the zuraffa_flutter verification harness uses,
   arrrrny/zuraffa_flutter#141). Put the facade checkout in the same pub
   workspace as the consumer: the workspace root provides `zuraffa_flutter` by
   path and the hosted `zuraffa_ui` constraint resolves against that one facade
   version — no override needed. Measured: the workspace root resolves green,
   with hosted `zuraffa_ui 8.0.0-dev.68` against the path facade dev.72.

3. **Consumer-root `dependency_overrides`** (the path override that stays
   single-source). In the consumer's ROOT pubspec only:

   ```yaml
   dependencies:
     zuraffa_ui: ^8.0.0-dev.72
     zuraffa_flutter:
       path: ../zuraffa_flutter
   dependency_overrides:
     zuraffa_flutter:
       path: ../zuraffa_flutter
   ```

   The override replaces the facade source for the whole resolution, so hosted
   `zuraffa_ui` compiles against the one path facade. Measured: resolves with
   `zuraffa_flutter 8.0.0-dev.72 from path ... (overridden)` and
   `zuraffa_ui 8.0.0-dev.72`, exit 0. Without the override (or a workspace),
   the naive consumer fails with: "zuraffa_ui ... depends on zuraffa_flutter
   ^8.0.0-dev.72, zuraffa_flutter from hosted is required ... because
   facade_consumer depends on zuraffa_flutter from path, version solving
   failed" — the #469 repro.

   The path facade must satisfy `zuraffa_ui`'s `zuraffa_flutter` constraint
   (`>=8.0.0-dev.72 <9.0.0` for zuraffa_ui 8.0.0-dev.72); an older facade is
   a version error, not a source error.

A code-level path override inside zuraffa_ui cannot fix this: pub honors
`dependency_overrides` only in the root package, and the failure is
source-based (one package, two sources), not a constraint issue — no
constraint change on zuraffa_ui's side merges a path facade with a hosted
`zuraffa_ui`. For a verification harness, recipes 2 or 3 both feed the emitted
facade by path; the zuraffa_flutter harness uses recipe 2 and keeps the facade
byte-identical via `zfa self-host verify --strict`.

## Zfa surface (full vocabulary)

`package:zuraffa_ui/zfa.dart` carries the certified components plus a generated
`Zfa*` alias for every public engine name
(`scripts/generate_zfa_aliases.dart`), so consuming code never types a `Shad*`
name:

```dart
import 'package:zuraffa_ui/zfa.dart';

ZfaTooltip(
  builder: (context) => const Text('Refresh the list'),
  child: ZfaButton(onPressed: refresh, child: const Text('Refresh')),
);
```

The engine keeps the upstream `Shad*` spelling underneath — that is what keeps
upstream merges mechanical — and a skin that wants the certified vocabulary
without the engine names imports `package:zuraffa_ui/zuraffa_ui.dart` alone.

## v8 dynamic UI (`UiScreenDocument`)

v8 renders a screen described as data: a `UiScreenDocument` envelope around a
polymorphic `UiNode` tree (`nodeType` discriminator), decoded at a boundary and
rendered by a registry-driven renderer. The AST, boundary, migration, registry
and widget layers are exported from `package:zuraffa_ui/dynamic_ui.dart`
(re-exported by `package:zuraffa_ui/zfa.dart`):

```dart
import 'dart:convert';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/zfa.dart';

final decoded = const UiScreenBoundaryParser().parse(
  jsonDecode(rawJson) as Map<String, Object?>,
);
switch (decoded) {
  case BoundaryOk<UiScreenDocument>(:final value):
    // `value` is bounded and typed; hand it to the renderer
    UiScreenRenderer.fromDocument(value, controller: controller, store: store);
  case BoundaryErr<UiScreenDocument>(:final violations):
    // each violation carries a JSON-pointer path, expected and actual
}
```

`UiScreenBoundaryParser` enforces the runtime caps (`maxDepth` 32,
`maxNodes` 500, `maxCollectionSize` 200), negotiates `schemaVersion` 1..8
(writers emit 8), and reports violations as data instead of throwing.
`UiScreenRenderer.fromWire` does both steps in one widget and renders a
`UiBoundaryErrorCard` for a rejected payload; `UiScreenRenderer.live` morphs one
stored document in place as `UiScreenLivePatchFrame` deltas stream over a
`ZfaLink`. `UiExpressionEvaluator` backs the closed `visibleWhen` / `enabledWhen`
expression language.

### JSON Schema

[`schema/ui_screen_document.schema.json`](schema/ui_screen_document.schema.json)
is a JSON Schema draft 2020-12 document exported from the AST, for LLM/MCP
producers that must generate a valid document on the first try:

- every `UiNode` variant is a `$defs` entry pinned by its `nodeType` const,
  with its own required fields and `additionalProperties: false`;
- `schemaVersion` is an integer in `1..8`;
- `x-resource-limits` mirrors the runtime caps above.

The schema cannot drift from the AST:
`test/schema/ui_screen_schema_validation_test.dart` reads the node vocabulary
and every variant's field set back from the generated
`packages/zuraffa_ast/lib/src/ast/ui_node.zorphy.dart` and fails when a node or field was added
without a schema update. It also validates the migrated v7 corpus and a table
of invalid documents. Unknown optional fields are tolerated by the default
reader but rejected by the schema and by `ZorphyWireMode.strict`; unknown
variants are rejected by both.

### Migrating v7 documents

[`bin/migrate_ui_v8.dart`](bin/migrate_ui_v8.dart) converts a v7
`ShadNodeTree` wire document into a typed v8 `UiScreenDocument` (idempotent,
contract ids preserved, every diagnostic structured). See
[`docs/migration-v8.md`](docs/migration-v8.md) for the version policy, the
mapping table and the report format, and
[`docs/ast-v8-wire-contract.md`](docs/ast-v8-wire-contract.md) for the wire
contract.

```bash
# dry run: prints every decision, writes nothing
dart run bin/migrate_ui_v8.dart test/uinode/fixtures/

# write <name>.v8.json next to each source
dart run bin/migrate_ui_v8.dart --apply test/uinode/fixtures/
```

## Engine (upstream lineage)

Everything below documents the engine underneath — the full shadcn/ui port
component set — and the upstream project it tracks.

[![License: MIT](https://img.shields.io/badge/license-MIT-purple.svg)](https://github.com/nank1ro/flutter-shadcn-ui/blob/main/LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/nank1ro/flutter-shadcn-ui)](https://gitHub.com/nank1ro/flutter-shadcn-ui/stargazers/)
[![GitHub issues](https://img.shields.io/github/issues/nank1ro/flutter-shadcn-ui)](https://gitHub.com/nank1ro/flutter-shadcn-ui/issues/)
[![GitHub pull-requests](https://img.shields.io/github/issues-pr/nank1ro/flutter-shadcn-ui.svg)](https://gitHub.com/nank1ro/flutter-shadcn-ui/pull/)
[![shadcn_ui Pub Version (including pre-releases)](https://img.shields.io/pub/v/shadcn_ui?include_prereleases)](https://pub.dev/packages/shadcn_ui)
![CodeRabbit Pull Request Reviews](https://img.shields.io/coderabbit/prs/github/nank1ro/flutter-shadcn-ui)
[![Join Discord](https://dcbadge.limes.pink/api/server/ZhRMAPNh5Y?style=flat)](https://discord.gg/ZhRMAPNh5Y)
[![Supported by ufirst](https://custom-icon-badges.demolab.com/badge/Supported%20by-ufirst-blue?logo=heart)](https://ufirst.com)

<a href="https://www.buymeacoffee.com/nank1ro" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/default-orange.png" alt="Buy Me A Coffee" height="41" width="174"></a> <a href="https://trendshift.io/repositories/9443?utm_source=trendshift-badge&amp;utm_medium=badge&amp;utm_campaign=badge-trendshift-9443" target="_blank" rel="noopener noreferrer"><img src="https://trendshift.io/api/badge/trendshift/repositories/9443/daily?language=Dart" alt="nank1ro%2Fflutter-shadcn-ui | Trendshift" width="186" height="41"/></a>

The engine: shadcn/ui ported in Flutter. Awesome UI components, fully customizable — carried over unchanged (apart from the package rename) from the upstream fork.

## Documentation

The certified `Zfa*` surface is documented above. The engine components below it
are documented by the upstream project: see the
[upstream documentation](https://mariuti.com/flutter-shadcn-ui/) to interact
with them and see the code.

### Agent Skills

You can install the [Agent Skills](https://agentskills.io) for this project with:

```bash
npx skills add arrrrny/zuraffa_ui
```

## Progress

> Follow the progress on [X (Twitter)](https://twitter.com/nank1ro)

- [x] [Accordion](https://mariuti.com/flutter-shadcn-ui/components/accordion/)
- [x] [Alert](https://mariuti.com/flutter-shadcn-ui/components/alert/)
- [x] [Breadcrumb](https://mariuti.com/flutter-shadcn-ui/components/breadcrumb/)
- [x] [Dialog](https://mariuti.com/flutter-shadcn-ui/components/dialog/)
- [x] [Avatar](https://mariuti.com/flutter-shadcn-ui/components/avatar/)
- [x] [Badge](https://mariuti.com/flutter-shadcn-ui/components/badge/)
- [x] [Button](https://mariuti.com/flutter-shadcn-ui/components/button/)
- [x] [IconButton](https://mariuti.com/flutter-shadcn-ui/components/icon-button/)
- [x] [Calendar](https://mariuti.com/flutter-shadcn-ui/components/calendar/)
- [x] [Card](https://mariuti.com/flutter-shadcn-ui/components/card/)
- [ ] Carousel
- [x] [Checkbox](https://mariuti.com/flutter-shadcn-ui/components/checkbox/)
- [ ] Collapsible
- [x] [Combobox](https://mariuti.com/flutter-shadcn-ui/components/select/#with-search)
- [ ] Command
- [x] [Context Menu](https://mariuti.com/flutter-shadcn-ui/components/context-menu/)
- [ ] Data Table
- [x] [Date Picker](https://mariuti.com/flutter-shadcn-ui/components/date-picker/)
- [ ] Drawer
- [x] <strike>Dropdown Menu</strike> Use Context Menu instead
- [x] [Form](https://mariuti.com/flutter-shadcn-ui/components/form/)
- [x] <strike>Hover Card</strike> Use Popover instead
- [x] [Input](https://mariuti.com/flutter-shadcn-ui/components/input/)
- [x] [Input OTP](https://mariuti.com/flutter-shadcn-ui/components/input-otp/)
- [x] [Item](https://mariuti.com/flutter-shadcn-ui/components/item/)
- [x] <strike>Label</strike> Use Text instead
- [x] [Menubar](https://mariuti.com/flutter-shadcn-ui/components/menubar/)
- [ ] Navigation Menu
- [ ] Pagination
- [x] [Popover](https://mariuti.com/flutter-shadcn-ui/components/popover/)
- [x] [Progress](https://mariuti.com/flutter-shadcn-ui/components/progress/)
- [x] [RadioGroup](https://mariuti.com/flutter-shadcn-ui/components/radio-group/)
- [x] [Resizable](https://mariuti.com/flutter-shadcn-ui/components/resizable/)
- [x] <strike>Scroll Area</strike> Use SingleScrollView, ListView etc. instead
- [x] [Select](https://mariuti.com/flutter-shadcn-ui/components/select/)
- [x] [Separator](https://mariuti.com/flutter-shadcn-ui/components/separator/)
- [x] [Sheet](https://mariuti.com/flutter-shadcn-ui/components/sheet/)
- [ ] Skeleton
- [x] [Slider](https://mariuti.com/flutter-shadcn-ui/components/slider/)
- [x] [Sonner](https://mariuti.com/flutter-shadcn-ui/components/sonner/)
- [x] [Switch](https://mariuti.com/flutter-shadcn-ui/components/switch/)
- [x] [Table](https://mariuti.com/flutter-shadcn-ui/components/table/)
- [x] [Tabs](https://mariuti.com/flutter-shadcn-ui/components/tabs/)
- [x] [TextArea](https://mariuti.com/flutter-shadcn-ui/components/text-area/)
- [x] [Time Picker](https://mariuti.com/flutter-shadcn-ui/components/time-picker/)
- [x] [Toast](https://mariuti.com/flutter-shadcn-ui/components/toast/)
- [x] [Toggle](https://mariuti.com/flutter-shadcn-ui/components/toggle/)
- [x] [ToggleGroup](https://mariuti.com/flutter-shadcn-ui/components/toggle-group/)
- [x] [Tooltip](https://mariuti.com/flutter-shadcn-ui/components/tooltip/)

## FAQs

<details>
<summary>What's the difference with shadcn_flutter</summary>
My repo was created the 05/01/2024 while he started the 12/02/2024. He never contacted me to contribute.
It's an open source project, I'd love to have contributions.

Each widget I make takes some time because I try to solve problems in a simple way, making each widget extremely customizable.

Another library could probably come first with more widgets, but in the long run it's the quality the most important thing.
</details>

## Star History

[![Star History Chart](https://star-history.dera.page/svg?repos=nank1ro/flutter-shadcn-ui&type=Date)](https://star-history.dera.page/#nank1ro/flutter-shadcn-ui&Date)
