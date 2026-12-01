This page documents the form subsystem of Zuraffa UI: the `ShadForm` container that owns a single value map for a widget subtree, the `ShadFormBuilderField` base class that every field variant extends, the concrete field widgets (input, textarea, select, checkbox, switch, radio group, date/time pickers, OTP), and the validation and error-presentation machinery that binds them together. It also covers how forms surface in the generative-UI substrate as `formItem` nodes, and how the same API is reachable under the `Zfa*` brand aliases. The scope stops at field-level concerns; pure input visuals live in [Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays), and the JSON node pipeline is described end-to-end in [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree).

## The Two-Layer Architecture

Forms in this package rest on a deliberate division of labour inherited from the upstream `Shad*` engine: Flutter's own `Form`/`FormField` primitives supply the validation lifecycle, while Zuraffa layers a **registry-based value map** and a **decoration envelope** on top. `ShadForm` is a `StatefulWidget` that internally mounts a Flutter `Form` keyed by a `GlobalKey<FormState>`, and publishes itself to descendants through a `ShadFormScope` inherited widget. Every field resolves that scope in `initState` and registers itself under an id, so the form never needs to own a controller per field. The consequence is that reading all values is a single `Map<String, dynamic>` access rather than N controller reads.

```mermaid
flowchart TD
    A["ShadForm (StatefulWidget)"] --> B["ShadFormState"]
    B --> C["Flutter Form + GlobalKey&lt;FormState&gt;"]
    B --> D["ShadFormScope (InheritedWidget)"]
    B --> E["_fields registry<br/>id → field state"]
    B --> F["_value map<br/>id → raw value"]
    B --> G["transformer maps<br/>to / from"]
    D --> H["ShadFormBuilderField&lt;T&gt;<br/>(FormField&lt;T&gt; subclass)"]
    H --> I["ShadInputDecorator<br/>label / description / error"]
    I --> J["ShadInput, ShadSelect,<br/>ShadCheckbox, ..."]
    H --> K["ShadFormBuilderFieldState<br/>registers, focuses, validates"]
```

Sources: [form.dart](lib/src/components/form/form.dart#L31-L105), [form.dart](lib/src/components/form/form.dart#L107-L165), [form.dart](lib/src/components/form/form.dart#L352-L395), [field.dart](lib/src/components/form/field.dart#L29-L72)

The field base class is generic over the value type and wraps Flutter's `FormField<T>`. Its constructor replaces the caller's builder with one that pipes the field state into `ShadInputDecorator`, which renders the label above, the description below, and the error text below that; the error string is produced by the field's own `error` callback or defaults to a `Text` widget. Because the decorator is applied in the base constructor, every concrete field inherits identical label/description/error chrome without repeating it. Field ids beginning with the reserved prefix `__shad_field_` are rejected at construction time, since the state class generates ids from that namespace when no explicit id is supplied.

Sources: [field.dart](lib/src/components/form/field.dart#L54-L81), [field.dart](lib/src/components/form/field.dart#L20-L20), [input_decorator.dart](lib/src/theme/components/input_decorator.dart#L62-L98)

## Field Catalogue

Ten concrete field widgets ship in `lib/src/components/form/fields`, all exported from the engine barrel. Each is a thin subclass that supplies a `decorationBuilder` (merging the ambient component theme decoration with the caller's), a `builder` that instantiates the raw component, and a state class that bridges the raw component's controller to the form value.

| Field widget | Value type | Backing state | Extra coupling |
| --- | --- | --- | --- |
| `ShadInputFormField` | `String` | `ShadFormBuilderInputState` | optional `TextEditingController` |
| `ShadTextareaFormField` | `String` | `ShadFormBuilderTextareaState` | optional `TextEditingController` |
| `ShadSelectFormField<T>` | `T` | `ShadFormBuilderSelectState<T>` | optional `ShadSelectController<T>` |
| `ShadSelectMultipleFormField<T>` | `Set<T>` | `ShadFormBuilderSelectMultipleState<T>` | multi-select controller |
| `ShadCheckboxFormField` | `bool` | `ShadFormBuilderCheckboxState` | none (stateless bridge) |
| `ShadSwitchFormField` | `bool` | `ShadFormBuilderSwitchState` | none |
| `ShadRadioGroupFormField<T>` | `T` | `ShadFormBuilderRadioGroupState<T>` | optional `ShadRadioController<T>` |
| `ShadDatePickerFormField` | `DateTime` | `ShadFormBuilderDatePickerState` | calendar popover |
| `ShadDateRangePickerFormField` | range | `ShadFormBuilderDateRangePickerState` | calendar popover |
| `ShadTimePickerFormField` | `ShadTimeOfDay` | `ShadFormBuilderTimePickerState` | `.period` named constructor |
| `ShadInputOTPFormField` | `String` | `ShadFormBuilderInputOTPState` | required `maxLength`, `children` |

Sources: [input.dart](lib/src/components/form/fields/input.dart#L12-L12), [textarea.dart](lib/src/components/form/fields/textarea.dart#L11-L11), [select.dart](lib/src/components/form/fields/select.dart#L11-L11), [select.dart](lib/src/components/form/fields/select.dart#L552-L552), [checkbox.dart](lib/src/components/form/fields/checkbox.dart#L7-L7), [switch.dart](lib/src/components/form/fields/switch.dart#L7-L7), [radio.dart](lib/src/components/form/fields/radio.dart#L7-L7), [date_picker.dart](lib/src/components/form/fields/date_picker.dart#L16-L16), [date_range_picker.dart](lib/src/components/form/fields/date_range_picker.dart#L16-L16), [time_picker.dart](lib/src/components/form/fields/time_picker.dart#L6-L6), [input_otp.dart](lib/src/components/form/fields/input_otp.dart#L6-L6)

Two families behave differently enough to warrant separate treatment. Checkbox and switch states are empty subclasses: the raw widgets call `state.didChange` directly, so no listener plumbing exists. Controller-backed fields instead create an internal controller when the caller supplies none, attach `onControllerChanged`, and forward to `didChange` only when the controller text or selection actually differs from the registered value — this guard prevents feedback loops between the form map and the controller.

Sources: [checkbox.dart](lib/src/components/form/fields/checkbox.dart#L69-L97), [input.dart](lib/src/components/form/fields/input.dart#L361-L383), [input.dart](lib/src/components/form/fields/input.dart#L410-L414)

## Registration, Value Flow and Field Lifecycle

Registration is the pivotal moment in a field's life. On `initState` the field resolves the nearest `ShadFormState` via `ShadForm.maybeOf`, then calls `registerField(effectiveId, this)`. The form stores the field state, seeds the value map from the field's own `initialValue` (which may itself be resolved from the form's nested initial map through `getFieldValue`), registers both transformers, and pushes the value back down with `setValue`. Registration is symmetric: `didUpdateWidget` re-registers when the id changes, and `dispose` unregisters, optionally clearing the value when `clearValueOnUnregister` is true.

```mermaid
sequenceDiagram
    participant F as FieldState
    participant S as ShadFormState
    participant M as _value map
    F->>S: initState → maybeOf(context)
    F->>S: registerField(id, this)
    S->>M: _value[id] = field.initialValue ?? getFieldValue(id)
    S->>F: register transformers, setValue(v)
    Note over F: user edits raw widget
    F->>S: didChange(v) → setFieldValue(id, v, notifyField:false)
    S->>M: _value[id] = v
    S->>S: Form.onChanged → widget.onChanged
    F->>F: super.didChange → validation + listeners
```

Sources: [field.dart](lib/src/components/form/field.dart#L233-L242), [field.dart](lib/src/components/form/field.dart#L269-L274), [form.dart](lib/src/components/form/form.dart#L173-L188), [form.dart](lib/src/components/form/form.dart#L201-L216)

Writes flow in both directions with an explicit notification switch. `setFieldValue` updates the map and, unless `notifyField: false`, calls the field's `didChange` so the widget rebuilds; `setValue` merges a whole map and notifies only fields whose value actually changed, with `removeMissing` and `notifyRemovedFields` controlling deletion semantics. `removeFieldValue` drops a key without notifying by default. The field side mirrors this: `setValue(populateForm: false)` updates the widget without informing the form, which is the seam the controller-backed states use when they must avoid a `setState` during build.

Sources: [form.dart](lib/src/components/form/form.dart#L218-L255), [form.dart](lib/src/components/form/form.dart#L270-L280), [field.dart](lib/src/components/form/field.dart#L300-L314)

Two read paths exist and the distinction matters. `rawValue` returns the merged map exactly as stored, while `value` applies each field's `toValueTransformer` before merging. Both start from a deep copy of `initialValue` and deep-merge the registered values over it, so keys present only in `initialValue` — including keys with no corresponding field — survive into the result. Both are unmodifiable.

Sources: [form.dart](lib/src/components/form/form.dart#L125-L152), [map.dart](lib/src/utils/extensions/map.dart#L134-L155)

## Dot Notation and Nested Values

Field ids are paths by default. `ShadForm.fieldIdSeparator` defaults to `'.'`, and the state converts the flat id map into a nested structure via `toNestedMap` before merging, while `getFieldValue` reads back through `getByPath`. Passing a different separator (`'/'`, `':'`) changes the split character globally; passing `null` disables the feature entirely and ids remain flat keys, which is the escape hatch for ids that legitimately contain dots. `initialValue`, by contrast, is always supplied as a nested map and is never split.

| Form of the id | `fieldIdSeparator` | Resulting key in `value` |
| --- | --- | --- |
| `'user.name'` | `'.'` (default) | `{'user': {'name': ...}}` |
| `'user/name'` | `'/'` | `{'user': {'name': ...}}` |
| `'user.name'` | `null` | `{'user.name': ...}` |
| `'company.department.team.member.name'` | `'.'` | five-level nested map |

Sources: [form.dart](lib/src/components/form/form.dart#L78-L83), [form.dart](lib/src/components/form/form.dart#L190-L199), [map.dart](lib/src/utils/extensions/map.dart#L32-L61), [map.dart](lib/src/utils/extensions/map.dart#L84-L99)

The behaviour is pinned by an extensive test group covering flat/nested mixing, custom separators, disabled notation, deep nesting, preservation of unrelated initial keys, and in-place updates of nested values through `setFieldValue`. The runnable example demonstrates the same with a `profile.age` field whose initial value arrives as `{'profile': {'age': 18}}`.

Sources: [form_test.dart](test/src/components/form_test.dart#L14-L315), [input_form_field.dart](example/lib/pages/input_form_field.dart#L26-L91)

## Value Transformers

Transformers decouple the field's working type from the form's wire type. `fromValueTransformer` converts a stored form value into the type the field expects and is applied when the field's `initialValue` is resolved; `toValueTransformer` converts back when `value` is read. The canonical case is a date field that edits `DateTime` while the form map carries an ISO string in both directions. The older `valueTransformer` parameter is deprecated in favour of `toValueTransformer` and is still honoured by the registration code, which prefers the new name when both are present.

Sources: [field.dart](lib/src/components/form/field.dart#L6-L18), [field.dart](lib/src/components/form/field.dart#L212-L224), [field.dart](lib/src/components/form/field.dart#L316-L327), [form.dart](lib/src/components/form/form.dart#L139-L152)

## Validation

Validation is Flutter's, with a Zuraffa scheduling policy on top. `ShadAutovalidateMode` has four values; `always` and `onUserInteraction` map straight through to Flutter's `AutovalidateMode`, while `alwaysAfterFirstValidation` (the default) and `disabled` both start as `AutovalidateMode.disabled`. The difference appears on the first explicit `validate()` call: in `alwaysAfterFirstValidation` the notifier flips to `AutovalidateMode.always`, so every subsequent change validates; in `disabled` it never flips. `reset()` restores the initial mode, which makes the flip a per-cycle behaviour rather than a permanent one.

| `ShadAutovalidateMode` | Initial Flutter mode | After first `validate()` |
| --- | --- | --- |
| `disabled` | `disabled` | stays `disabled` |
| `always` | `always` | `always` |
| `onUserInteraction` | `onUserInteraction` | `onUserInteraction` |
| `alwaysAfterFirstValidation` (default) | `disabled` | flips to `always` |

Sources: [form.dart](lib/src/components/form/form.dart#L5-L22), [form.dart](lib/src/components/form/form.dart#L154-L165), [form.dart](lib/src/components/form/form.dart#L296-L305), [form.dart](lib/src/components/form/form.dart#L334-L345)

`validate()` returns `true` when the form is valid and, on failure, collects every field state whose `hasError` is true, then optionally focuses the first offender and scrolls it into view. `saveAndValidate()` saves first and then validates with the same options. Beyond validator-returned messages, a host can force an error on any registered field with `setFieldError(id, error)`, which throws a `FlutterError` if the id is not registered — the mechanism intended for server-side validation failures. Forced errors take precedence over validator errors because `errorText` and `hasError` both consult `forceErrorText` before delegating to the base implementation.

Sources: [form.dart](lib/src/components/form/form.dart#L306-L332), [form.dart](lib/src/components/form/form.dart#L257-L268), [field.dart](lib/src/components/form/field.dart#L192-L207)

Two configuration flags on `ShadForm` deserve caution. `enabled` propagates into every field through the state's `enabled` getter, which ANDs the widget flag with the parent form flag, so disabling the form disables its fields without touching each one. `skipDisabled` is declared and documented as "skip disabled fields during validation", but no code path in the form or field states reads it — treat it as reserved rather than functional.

Sources: [form.dart](lib/src/components/form/form.dart#L68-L72), [field.dart](lib/src/components/form/field.dart#L226-L227), [form.dart](lib/src/components/form/form.dart#L296-L320)

## Error Presentation and Decoration

Error rendering is entirely decoration-driven. The field state computes `decoration` by taking either the caller's `decorationBuilder` result or an empty `ShadDecoration` and applying `copyWith(hasError: hasError)`. `ShadInputDecorator` merges that with the ambient theme decoration and, when `hasError` is true, selects `errorBorder`/`secondaryErrorBorder` and the error label style; the default error text style is the muted text theme recoloured with `colorScheme.destructive`. A `fallbackToLabelStyle` switch (default true) decides whether an unset error label style falls back to the normal label style or to the error style. Because each field's `decorationBuilder` seeds from its component theme (`inputTheme`, `selectTheme`, `checkboxTheme`, …), per-component theming composes with the error state rather than being overridden by it.

Sources: [field.dart](lib/src/components/form/field.dart#L187-L190), [decorator.dart](lib/src/theme/components/decorator.dart#L129-L158), [input_decorator.dart](lib/src/theme/components/input_decorator.dart#L23-L56), [input.dart](lib/src/components/form/fields/input.dart#L263-L266), [checkbox.dart](lib/src/components/form/fields/checkbox.dart#L65-L68)

## Controller-Backed Fields in Depth

The select and radio-group states carry the most intricate reconciliation logic in the subsystem, because they must keep three things coherent: the form's registered value, the controller's selection, and the widget's `initialValue`. The rules they implement are consistent: a caller-owned controller is never disposed and keeps its selection across id changes; a field-created controller is disposed when an external one arrives; swapping from external to internal seeds the replacement from the external selection rather than from `initialValue`; and writes that would call `didChange` during a build are routed through `setValue` with the listener temporarily detached, because `didChange` triggers a `setState` on the enclosing `Form` and invokes the user's `onChanged` synchronously.

Sources: [select.dart](lib/src/components/form/fields/select.dart#L467-L543), [radio.dart](lib/src/components/form/fields/radio.dart#L106-L151), [field.dart](lib/src/components/form/field.dart#L269-L274)

`ShadInputOTPFormField` shows the type-adaptation pattern in miniature: since the raw widget may report a partially filled code, both `validator` and `onChanged` are wrapped so a null value becomes `''.padRight(maxLength)`, letting a validator detect gaps by testing for spaces.

Sources: [input_otp.dart](lib/src/components/form/fields/input_otp.dart#L52-L58)

## Forms in the Generative UI Substrate

The UINode vocabulary has no `form` node; instead it has `formItem`, a layout-and-caption wrapper that composes any field node. The node carries `label`, a required `field` child, optional `helper`, `errorText`, and a `required` flag that the mapper renders as an asterisk suffix on the label. Error text wins over helper text: the mapper emits the error line when present and the muted helper otherwise. This is presentation only — a `formItem` subtree carries no validation state, and interactive state for the nested input/checkbox/switch/select/radio nodes lives in the renderer-scoped store keyed by structural path or host id.

```mermaid
flowchart LR
    J["JSON: widgetType formItem<br/>label, required, helper, errorText"] --> P["ShadNodeParser<br/>allowed-key gate + factory"]
    P --> N["FormItemNode"]
    N --> R["ShadNodeRenderer._formItem"]
    R --> M["ShadFormItemMapper"]
    M --> T["Text: 'Label *'"]
    M --> F["ShadNodeMapper(path/field)"]
    F --> S["NodeRenderScope store<br/>renderer-local state"]
```

Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L207-L214), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L580-L580), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L748-L755), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L359-L372), [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L455-L489), [renderer_scope.dart](lib/src/uinode/render/renderer_scope.dart#L3-L35)

Sources: [14-form-item.json](test/uinode/fixtures/14-form-item.json#L1-L21), [renderer_form_test.dart](test/uinode/renderer_form_test.dart#L80-L95)

## Naming and Import Surfaces

The engine keeps upstream `Shad*` spellings so upstream merges stay mechanical; the `Zfa*` names are generated typedefs. Every form type has an alias, including `ZfaForm`, `ZfaFormState`, `ZfaFormScope`, `ZfaAutovalidateMode`, `ZfaFormBuilderField<T>`, and one alias per concrete field. Import `package:zuraffa_ui/zfa.dart` to write `Zfa*` names alongside the raw engine exports; the certified skin barrel `package:zuraffa_ui/zuraffa_ui.dart` deliberately exports no form types at all, because forms are not yet part of the certified contract vocabulary — `certifiedIds` lists only app, button, input, card, sheet, dialog, and toaster.

Sources: [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L597-L651), [zfa.dart](lib/src/zfa.dart#L61-L72), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L17), [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L130-L142)

## Verification

Three test surfaces cover this subsystem. `test/src/components/form_test.dart` exercises dot notation, `onChanged` ordering (the callback observes the new value already present in `value`), transformer application to nested values, and internal-id invariants — including a regression test that generates 2^20 + 1 internal ids to prove uniqueness, since the previous `UniqueKey().toString()` scheme had only 2^20 possible values. `test/uinode/renderer_form_test.dart` covers the generative path: input chrome, checkbox/switch toggling with renderer-scoped state, radio options, `formItem` label/error rendering, and independence of two renderers over the same tree. The `example` and `playground` apps provide runnable references for every field variant.

Sources: [form_test.dart](test/src/components/form_test.dart#L360-L466), [renderer_form_test.dart](test/uinode/renderer_form_test.dart#L18-L148), [form.dart](playground/lib/pages/form.dart#L43-L74), [form.dart](playground/lib/pages/form.dart#L235-L246)

## Where to Go Next

For the raw visual components that fields wrap, read [Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays). For the JSON side of `formItem` and the renderer state store, continue with [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree) and [Action Registry and Renderer-Scoped State](22-action-registry-and-renderer-scoped-state). To understand why the `Zfa*` aliases exist and which surfaces are certified, see [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation) and [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface). For the decoration and error styling system referenced throughout, see [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes).