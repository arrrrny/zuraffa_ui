This page explains how the repository delivers guidance to coding agents and how its documentation site turns authored content into a static website. It focuses on **skill packaging, documentation builds, and maintenance boundaries**, rather than component APIs or the internal rules of each development workflow.

Sources: [generate_skills.dart](scripts/generate_skills.dart#L29-L44), [package.json](docs/package.json#L5-L10), [SKILL.md](skills/zuraffa-ui-flutter/SKILL.md#L1-L8)

## One Repository, Two Delivery Paths

An **Agent Skill** in this repository is a collection of Markdown instructions and reference files. The library skill has a root `SKILL.md`, a component reference directory, and a guides directory. The documentation site is a separate Astro/Starlight project that builds Markdown and MDX content into static HTML. Neither system is a Flutter widget or a library runtime.

```mermaid
flowchart LR
  subgraph Library["Library skill"]
    DOC["Selected documentation<br/>Markdown and MDX"]
    EX["Example Dart pages"]
    GEN["generate_skills.dart"]
    SKILL["skills/zuraffa-ui-flutter<br/>Root, components, guides"]
    DOC -->|"Manual generation"| GEN
    EX --> GEN
    GEN --> SKILL
    SKILL --> AGENT["Compatible coding agent"]
  end

  subgraph Website["Documentation site"]
    CONTENT["docs/src/content/docs"]
    CONFIG["astro.config.mjs<br/>apps.json"]
    BUILD["astro check and astro build"]
    DIST["Static output"]
    CONTENT --> BUILD
    CONFIG --> BUILD
    BUILD --> DIST
    DIST -.->|"Parked deployment"| CF["Cloudflare Workers"]
  end

  subgraph Workflow["Spec Kit installation"]
    SPEC[".specify assets"]
    CLIENT[".agents and .kimi-code<br/>installed SKILL.md files"]
    SPEC --> CLIENT
    CLIENT --> SKAGENT["Spec Kit-capable agent"]
  end
```

Read the solid arrows as **file or build-data flow**. The generation arrow is manual, the agent boundary is external to the build, and the dotted deployment arrow is intentionally parked in this fork.

| System | Main location | Build or maintenance mechanism | Primary output |
| :--- | :--- | :--- | :--- |
| Library usage skill | `skills/zuraffa-ui-flutter/` | Dart generator, run manually | Instructions and examples for a compatible agent |
| Installed Spec Kit skills | `.agents/skills/` and `.kimi-code/skills/` | Installed integration files and manifests | Workflow instructions for an agent |
| Documentation website | `docs/` | npm scripts using Astro and Starlight | Static site under `docs/dist/flutter-shadcn-ui/` |

Sources: [generate_skills.dart](scripts/generate_skills.dart#L29-L44), [SKILL.md](skills/zuraffa-ui-flutter/SKILL.md#L1-L27), [astro.config.mjs](docs/astro.config.mjs#L95-L102), [zed.manifest.json](.specify/integrations/zed.manifest.json#L1-L16)

## Repository Map

The following map shows only the files needed to understand skill and documentation delivery. The authored documentation and example application are the important editable sources; the library skill directory is generated output.

```text
.
├── .agents/skills/                  # Installed agent workflow instructions
├── .kimi-code/skills/               # A second client's installed instructions
├── .specify/                        # Spec Kit scripts, templates, and manifests
├── docs/
│   ├── src/content/docs/            # Authored Starlight content
│   ├── src/components/Preview.astro # Interactive documentation preview
│   ├── src/pages/llms.txt.ts        # Plain-text documentation export
│   ├── apps.json                    # Showcase sidebar data
│   ├── astro.config.mjs             # Starlight and build configuration
│   └── package.json                 # Documentation commands
├── example/lib/pages/               # Source Dart examples
├── scripts/generate_skills.dart    # Library skill generator
└── skills/zuraffa-ui-flutter/
    ├── SKILL.md                     # Generated skill entry point
    ├── components/                  # Generated component references
    └── guides/                      # Generated topic guides
```

Sources: [generate_skills.dart](scripts/generate_skills.dart#L29-L44), [astro.config.mjs](docs/astro.config.mjs#L14-L22), [kimi.manifest.json](.specify/integrations/kimi.manifest.json#L5-L15)

## Generating the Library Skill

The generator starts from a small, explicit set of documentation paths and writes into `skills/zuraffa-ui-flutter`. It creates the component and guide subdirectories when needed, then generates the root skill last. The command is run from the repository root, not from `docs/`.

```mermaid
flowchart LR
  A["Edit source documentation<br/>or example Dart"] --> B["dart run scripts/generate_skills.dart"]
  B --> C["Read selected MDX, Markdown,<br/>and Dart files"]
  C --> D["Clean content and append<br/>available examples"]
  D --> E["Write canonical Markdown<br/>with one final newline"]
  E --> F["Inspect the diff and<br/>run the skill EOF test"]
```

Sources: [generate_skills.dart](scripts/generate_skills.dart#L29-L79), [generate_skills.dart](scripts/generate_skills.dart#L156-L172), [skill_eof_test.dart](test/identified/skill_eof_test.dart#L6-L20)

### Inputs and Outputs

| Source | Generated destination | What is preserved or added |
| :--- | :--- | :--- |
| `docs/src/content/docs/Components/*.mdx` | `components/*.md` | Title, cleaned prose and code, plus an example when one exists |
| Theme, typography, interoperability sections, and `Utils/` | `guides/*.md` | Cleaned topic documentation |
| `example/lib/pages/<name>.dart` | The component’s Example section | The source Dart file inside a Markdown code block |
| An optional form-field example | A Form Example section | Included when the corresponding source file exists |
| `docs/src/content/docs/packages.md` | Root `SKILL.md` | Package descriptions appended after the starter setup |

Sources: [generate_skills.dart](scripts/generate_skills.dart#L46-L79), [generate_skills.dart](scripts/generate_skills.dart#L82-L162), [generate_skills.dart](scripts/generate_skills.dart#L363-L397)

The current generated tree contains **44 files**: one root skill, 37 component references, and six guides. The EOF test checks both that count and that every file ends with exactly one newline. This is a useful first check after regeneration, but it does not prove that the generated content is semantically up to date; the source-to-output diff remains important.

Sources: [skill_eof_test.dart](test/identified/skill_eof_test.dart#L6-L20), [generate_skills.dart](scripts/generate_skills.dart#L167-L172)

### What MDX Cleaning Changes

The generator removes authoring constructs that are useful to Starlight but unnecessary in a Markdown skill. It does **not** compile the Dart or rewrite component constructor names.

| Before: authored MDX | After: generated Markdown |
| :--- | :--- |
| Frontmatter such as `title: Button` | A Markdown heading such as `# Button` |
| `import Preview from "...Preview.astro";` | The import line is removed |
| `<Preview src="...">` and `</Preview>` | The wrappers are removed; the enclosed code remains |
| Astro directives such as `:::tip` | The directive markers are removed |

Sources: [button.mdx](docs/src/content/docs/Components/button.mdx#L1-L22), [button.md](skills/zuraffa-ui-flutter/components/button.md#L1-L14), [generate_skills.dart](scripts/generate_skills.dart#L179-L197)

A beginner should treat the appended example as **reference material**, not a guaranteed standalone application. The Button example imports helpers from `package:example`, while the root skill’s basic setup is a separate starter. Likewise, the generator preserves the source’s `ShadButton` spelling rather than silently changing it to another prefix.

Sources: [button.md](skills/zuraffa-ui-flutter/components/button.md#L140-L153), [example/lib/pages/button.dart](example/lib/pages/button.dart#L1-L24), [SKILL.md](skills/zuraffa-ui-flutter/SKILL.md#L67-L94)

### Regeneration Commands

| Command | Working directory | Purpose |
| :--- | :--- | :--- |
| `dart run scripts/generate_skills.dart` | Repository root | Regenerate the library skill |
| `flutter test --concurrency=2 test/identified/skill_eof_test.dart` | Repository root | Check the generated file count and EOF contract |

The repository’s fleet guidance explicitly requires the concurrency limit for Flutter tests. The docs build does not call the Dart generator, so regeneration must be requested separately after changing a relevant source.

Sources: [skill_eof_test.dart](test/identified/skill_eof_test.dart#L17-L20), [AGENTS.md](AGENTS.md#L249-L268), [package.json](docs/package.json#L5-L10)

## Installed Spec Kit Skills

The `speckit-*` files are a different skill family. They contain workflow instructions, pre-execution checks, and operating constraints. For example, `speckit-analyze` declares that it requires the `.specify` project structure and is intended for cross-artifact analysis. These files are not produced by `generate_skills.dart`.

| Location | Installation record | Role |
| :--- | :--- | :--- |
| `.agents/skills/<skill>/SKILL.md` | `zed.manifest.json` | Instructions exposed through the `.agents` client layout |
| `.kimi-code/skills/<skill>/SKILL.md` | `kimi.manifest.json` | Instructions exposed through the Kimi client layout |
| `.specify/scripts/`, `templates/`, and `memory/` | `speckit.manifest.json` | Supporting files referenced by the workflow instructions |
| `.specify/extensions.yml` | Extension configuration | Registered extensions and workflow hooks |

The inspected client manifests each record ten core skills, including specification, clarification, planning, tasks, analysis, and implementation. Additional workflow directories are also present, so the manifests should be read as **installation metadata**, not as an exhaustive inventory of every visible directory.

Sources: [speckit-analyze/SKILL.md](.agents/skills/speckit-analyze/SKILL.md#L1-L8), [zed.manifest.json](.specify/integrations/zed.manifest.json#L1-L16), [kimi.manifest.json](.specify/integrations/kimi.manifest.json#L1-L16), [speckit.manifest.json](.specify/integrations/speckit.manifest.json#L1-L17)

The manifests pair file paths with hash values, and the extension configuration distinguishes optional from mandatory hooks. A beginner should therefore change the source or installed skill deliberately rather than assuming that editing one client’s Markdown updates every client automatically.

Sources: [zed.manifest.json](.specify/integrations/zed.manifest.json#L5-L15), [extensions.yml](.specify/extensions.yml#L1-L10), [extensions.yml](.specify/extensions.yml#L30-L57)

## Running the Documentation Site

The website uses **Astro with the Starlight documentation theme**. Node.js is required; the deployment workflow uses Node 20. All npm commands below run from `docs/`, which is also the working directory configured by the repository’s `docs` Just recipe.

| Command | Purpose |
| :--- | :--- |
| `npm ci` | Install dependencies from the lockfile |
| `npm run dev` or `npm start` | Start the local development server |
| `npm run build` | Run `astro check`, then build the static site |
| `npm run preview` | Preview the production build locally |

The Starlight starter README describes the development server as `localhost:4321`. The production configuration uses static output, the `/flutter-shadcn-ui/` base path, and `docs/dist/flutter-shadcn-ui` as the output directory.

Sources: [package.json](docs/package.json#L5-L21), [README.md](docs/README.md#L40-L51), [astro.config.mjs](docs/astro.config.mjs#L95-L102), [justfile](.justfile#L13-L15)

## Site Content, Navigation, and Agent-Facing Exports

Starlight treats files under `src/content/docs/` as the documentation collection. The content configuration applies Starlight’s schema, while the site configuration autogenerates the Theme, Components, and Utils sidebar sections. The showcase section is loaded from `apps.json` as inert JSON data.

| Site feature | Implementation | Beginner takeaway |
| :--- | :--- | :--- |
| Documentation pages | Markdown and MDX in `src/content/docs/` | Edit the source page, not the static build output |
| Component navigation | Autogenerated from the `Components` directory | Sidebar entries follow the content directory |
| App showcase | `apps.json` loaded with `JSON.parse` | App names and links are data, not generated executable code |
| Plain-text export | `src/pages/llms.txt.ts` | A separate route for agent-readable documentation |
| Color selection | `SelectColor.astro` replaces Starlight’s language selector | The selected color is stored in the document and local storage |

Sources: [config.ts](docs/src/content/config.ts#L1-L6), [astro.config.mjs](docs/astro.config.mjs#L6-L22), [astro.config.mjs](docs/astro.config.mjs#L52-L92)

The `llms.txt` route sorts the documentation collection by sidebar order and then slug. It removes Astro import lines and `Preview` wrappers before joining the content into a plain-text response. This export is **not the same artifact** as the generated `zuraffa-ui-flutter` skill: one is a site route, while the other is a versioned collection of skill files.

Sources: [llms.txt.ts](docs/src/pages/llms.txt.ts#L4-L29), [SKILL.md](skills/zuraffa-ui-flutter/SKILL.md#L1-L8)

The upstream-facing documentation also advertises an Agent Skills installation command pointing to `nank1ro/flutter-shadcn-ui` and links to the site’s `llms.txt`. Keep that external installation path distinct from the local generator and from the separate component-installer CLI.

Sources: [index.md](docs/src/content/docs/index.md#L41-L49)

### Interactive Component Previews

A component MDX file can import `Preview.astro`. The component displays the source snippet in a **Code** tab and loads a live example in a **Preview** tab. The iframe points to the external playground prefix `https://shadcn-ui-playground.pages.dev/` by default.

The preview is lazy-loaded and initially hidden until its load event fires. The parent page passes theme mode and theme color through URL parameters, then uses `postMessage` and a mutation observer to keep the iframe’s theme synchronized.

Sources: [button.mdx](docs/src/content/docs/Components/button.mdx#L7-L22), [Preview.astro](docs/src/components/Preview.astro#L13-L35), [Preview.astro](docs/src/components/Preview.astro#L37-L93), [Preview.astro](docs/src/components/Preview.astro#L103-L123)

## Automated App Showcase Submissions

The documentation includes a form requiring **Site URL** and **Site Name**. When an issue containing both fields is opened or reopened, the `auto-add-app` workflow runs a Node script, creates a branch and pull request, comments on the issue, and closes it. The script does not merge the pull request.

```mermaid
flowchart LR
  A["Submit the app issue form"] --> B["Workflow checks issue body"]
  B --> C["Parse and validate<br/>name and URL"]
  C --> D{"Duplicate name?"}
  D -->|"Yes"| E["Fail without adding data"]
  D -->|"No"| F["Append entry to apps.json"]
  F --> G["Create branch, commit, push, and PR"]
  G --> H["Comment on and close the issue"]
  H --> I["Human review and merge"]
  I --> J["A later docs build includes the app"]
```

Sources: [docs-add-app.yaml](.github/ISSUE_TEMPLATE/docs-add-app.yaml#L27-L40), [auto-add-app.yml](.github/workflows/auto-add-app.yml#L3-L22), [add-app-to-docs.js](.github/scripts/add-app-to-docs.js#L248-L290), [auto-add-app.yml](.github/workflows/auto-add-app.yml#L44-L68)

The script’s safety model is deliberate: issue text is untrusted input, names and URLs are validated, duplicate labels are rejected, and new entries are serialized with `JSON.stringify`. External commands receive argument arrays through `execFileSync` rather than constructed shell strings. The JavaScript tests cover dangerous URL schemes, control characters, duplicate names, and inert JSON storage.

Sources: [add-app-to-docs.js](.github/scripts/add-app-to-docs.js#L5-L20), [add-app-to-docs.js](.github/scripts/add-app-to-docs.js#L205-L231), [add-app-to-docs.test.js](.github/scripts/add-app-to-docs.test.js#L38-L91), [add-app-to-docs.test.js](.github/scripts/add-app-to-docs.test.js#L112-L147)

Run the automation tests from the repository root with `node --test .github/scripts/*.test.js` when changing the submission script or its behavior.

Sources: [add-app-to-docs.test.js](.github/scripts/add-app-to-docs.test.js#L3-L4), [scripts-test.yml](.github/workflows/scripts-test.yml#L22-L27)

## Deployment Is a Separate, Parked Boundary

The `deploy-docs.yaml` workflow declares a push trigger for `docs/**` changes and a manual dispatch option. Its build steps install dependencies, run `npm run build`, and invoke the Cloudflare Wrangler action. However, the workflow’s opening comment explicitly says it is **parked on purpose** because it targets the upstream `mariuti.com` zone and requires a `CLOUDFLARE_API_TOKEN` that this repository does not have.

| Deployment detail | Configured value |
| :--- | :--- |
| Worker name | `shadcn-ui-docs` |
| Static asset directory | `./dist` |
| Configured zone | `mariuti.com` |
| Configured route prefix | `mariuti.com/flutter-shadcn-ui/*` |
| Required workflow secret | `CLOUDFLARE_API_TOKEN` |
| Current fork status | Parked; manual dispatch remains declared |

A successful local documentation build is therefore not evidence that the fork has published to the upstream site. Treat deployment configuration and credentials as a separate operational concern.

Sources: [deploy-docs.yaml](.github/workflows/deploy-docs.yaml#L1-L32), [wrangler.jsonc](docs/wrangler.jsonc#L1-L17)

## Maintenance Checklist

| When you change… | Do this | Check |
| :--- | :--- | :--- |
| A source component page or example | Regenerate the library skill from the repository root | Inspect the generated diff and run the EOF test |
| A guide under `Utils/` or a selected theme page | Regenerate and review the corresponding guide | Confirm that the root skill links are still appropriate |
| A documentation page or Starlight configuration | Run the docs build from `docs/` | `astro check` and static generation complete |
| `apps.json` or the submission script | Review the JSON or run the Node script tests | No duplicate entries or unsafe URL data |
| Deployment settings | Confirm the target and credentials outside the local build | Do not assume the parked workflow publishes automatically |

Sources: [generate_skills.dart](scripts/generate_skills.dart#L29-L44), [skill_eof_test.dart](test/identified/skill_eof_test.dart#L6-L20), [package.json](docs/package.json#L5-L10), [add-app-to-docs.test.js](.github/scripts/add-app-to-docs.test.js#L1-L4), [deploy-docs.yaml](.github/workflows/deploy-docs.yaml#L3-L12)

For the rules behind installed development workflows, continue to [Spec-Driven Development Workflow and Templates](24-spec-driven-development-workflow-and-templates) and [TDD Lane, Verification and Mutation Testing](25-tdd-lane-verification-and-mutation-testing). For validation beyond the checks on this page, read [Local CI Runner and Import Hygiene Gates](26-local-ci-runner-and-import-hygiene-gates). For the separate component installation tool, continue to [CLI Component Installer](29-cli-component-installer).