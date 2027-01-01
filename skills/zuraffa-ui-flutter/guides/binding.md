# Two-way binding

The binding layer connects a slice of immutable UI state to a text input: the
field reads its value from the state, and every valid edit is written back.
It is the `ui:<jsonPointer>` engine behind two-way text inputs (a
`ZfaTwoWayTextEditingController` adapts a binding to any `TextField`, including
`ZfaInput`) and optimistic form drafts.

`ZfaTwoWayBinding` and its companions are exported from the main barrel:

```dart
import 'package:zuraffa_ui/zfa.dart';
```

## The pieces

| Type | Role |
| :--- | :--- |
| `ZfaUiPointer` | Parses a `ui:<jsonPointer>` binding (RFC 6901). |
| `ZfaInputCoercion<V>` | Converts text to a typed value and back. |
| `ZfaTwoWayBinding<S, V>` | Pairs one `ZorphyLens<S, V>` with a `ZfaSignal<S>`. |
| `ZfaTwoWayTextEditingController<S, V>` | A `TextEditingController` bound to one binding. |

### `ZfaUiPointer`

`ZfaUiPointer.parse('ui:/editDraft/price')` normalizes the binding to the JSON
Pointer `/editDraft/price`; `tryParse` answers `null` instead of throwing.
`segments` returns the RFC 6901-unescaped reference tokens (`~1` → `/`,
`~0` → `~`), and an empty pointer (`ui:`) addresses the state root.

```dart
final pointer = ZfaUiPointer.parse('ui:/editDraft/price');
pointer.pointer;  // '/editDraft/price'
pointer.segments; // ['editDraft', 'price']
```

A malformed pointer (`ui:/a~2b`) or another scheme (`store:Product/1`) is
rejected.

### `ZfaInputCoercion<V>`

Typed text conversion for one input node. `parse` answers a
`ZfaCoercionResult<V>`: `ZfaCoerced<V>(value)` or
`ZfaCoercionFailure<V>(message)`, where the message is written for a user
("Enter a number, e.g. 49.90"). `format` renders a value back to text, and
`fromWireName` resolves the coercion registered for a node's `valueType`:
`string`, `double`, `int`, `bool`, `dateTime`.

```dart
const coercion = ZfaDoubleCoercion();
switch (coercion.parse('49.90')) {
  case ZfaCoerced<double>(:final value):
    print(value); // 49.9
  case ZfaCoercionFailure<double>(:final message):
    print(message);
}
```

### `ZfaTwoWayBinding<S, V>`

One typed binding over an immutable state root `S`:

- `pointer` — the `ui:<jsonPointer>` it was declared for;
- `lens` — a `ZorphyLens<S, V>` addressing exactly one slice of `S`;
- `state` — the live `ZfaSignal<S>`;
- `coercion` — the `ZfaInputCoercion<V>` for the slice's type;
- `patch` — installs a new root (the `ZfaController.patchUiState` seam).

`value` reads through the lens, `text` formats it, and `write`/`writeText`
write immutably through `lens.set` and then `patch`:

```dart
final binding = ZfaTwoWayBinding<UiState, double>(
  pointer: ZfaUiPointer.parse('ui:/editDraft/price'),
  lens: priceLens,
  state: state,                 // ZfaSignal<UiState>
  coercion: const ZfaDoubleCoercion(),
  patch: (next) => state.value = next,
);

binding.writeText('49.90'); // ZfaWriteAccepted, state replaced
binding.writeText('abc');   // ZfaWriteRejected(message), state untouched
```

`ZfaWriteAccepted` carries the written `value`, the produced `root` and
`changed`; `ZfaWriteRejected` carries the verbatim `text` and the validation
`message`. Writing the value already held is a no-op: the patch is not called
and `revision` does not advance, so re-typing an equivalent spelling never
rebuilds a bound leaf nor moves its caret.

`patch` must publish the root into `state` synchronously, so a
`ZfaComputed` preview sees the optimistic value while the user types. The
`.direct` factory is the common case where `patch` simply assigns
`state.value`:

```dart
final direct = ZfaTwoWayBinding<UiState, String>.direct(
  pointer: ZfaUiPointer.parse('ui:/searchQuery'),
  lens: queryLens,
  state: state,
  coercion: const ZfaStringCoercion(),
);
```

### `ZfaUiStateBinder.register` and the patch seam

`ZfaUiStateBinder.register<S, V>(...)` accepts an optional named
`void Function(S next)? patch`. When provided, the binder builds its
`ZfaTwoWayBinding` with that patch seam, so writes install the new root
through the host's `ZfaController.patchUiState` path instead of assigning
`state.value` directly; omitting it keeps the backwards-compatible
`.direct` binding. This is the binder-level passthrough of the patch seam
described above.

### `ZfaTwoWayTextEditingController<S, V>`

Adapts a binding to a `TextField`. Local edits are coerced on every change: a
valid text is written through the binding, an invalid one stays in the field
with `validationError` set.

```dart
final controller = ZfaTwoWayTextEditingController<UiState, double>(
  binding: binding,
  conflictPolicy: ZfaConflictPolicy.localWins, // the default
);
```

Remote patches are reconciled with `applyExternal(revision:)` after the caller
has installed them into `binding.state`. The result is a `ZfaExternalUpdate`:

- `stale` — the revision is not newer than one already applied;
- `unrelated` — the patch did not touch this binding's slice; text and caret
  are intact;
- `applied` — the patch's value replaced the field text;
- `deferred` — the value conflicts with in-progress text and was held back.

A deferred value waits in `pendingExternal` (`hasPendingExternal`) until
`acceptExternal` applies it and drops the local text. `conflictPolicy` decides
whether a conflicting remote edit waits (`localWins`) or replaces the text at
once (`remoteWins`). Applied remote edits keep the caret where it was (clamped
to the new text, with an end-caret pinned to the new end) and preserve an
in-flight IME composition; `acceptExternal` drops it.

`ZfaInputNode` surfaces the controller's pending-external state: while a
remote patch is held back against uncommitted text it renders a non-blocking
conflict affordance — a "Remote update waiting" message with a "Use remote
value" action that calls `acceptExternal()` and clears the local error — and
renders the unchanged widget tree when nothing is pending.

Dispose the controller like any other `TextEditingController`.
