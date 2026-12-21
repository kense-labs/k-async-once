# async_once API

Namespace: `async_once`

## Types

- `struct State` — Internal one-shot cell state (`ready`, `value`).
- `struct Once` — Handle to an async one-shot initialization cell.
- `struct Result` — Outcome of an initialization attempt (`status`: `0` ok, `1` closed, `2` initializer failed; `value`; `initialized`).

## Functions

- `once_diagnostic(rc: i64) -> const u8[:]` — Human-readable diagnostic for `Result.status`.
- `is_open(o: Once&) -> bool` — Return `true` if the `Once` handle is open.
- `open_once() -> Once` — Create a new uninitialized `Once` cell.
- `close_once(o: Once&) -> bool` — Close and release the `Once` cell.
- `try_get(o: Once) -> i64, bool` — Non-blocking read of the initialized value.
- `is_initialized(o: Once) -> bool` — Non-blocking check whether a value has been initialized.
- `set_once(o: Once, value: i64) -> Result` — Synchronously initialize the cell with `value` if not yet initialized.
- `init_once(o: Once, initializer: task<i64, bool>) -> Result` (async) — Run `initializer` at most once across concurrent callers, caching the first successful result.
