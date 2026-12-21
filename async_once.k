namespace async_once;
import std;
import channel;
struct State { ready: bool = false, value: i64 = 0 }
struct Once { id: u64 = 0 }
struct Result { status: i64 = 1, value: i64 = 0, initialized: bool = false }
inline fn once_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "closed"; } return "initializer failed"; }
inline fn open_once() -> Once {
    let c = channel::open<State>(1); if channel::try_send(c, State { .. }) != 1 { channel::release(c); return Once { .. }; }
    return Once { id: c.id };
}
inline fn close_once(o: Once&) -> bool {
    if o.id == 0 { return false; } let c = channel::Channel<State> { id: o.id }; channel::close(c); channel::release(c); o.id = 0; return true;
}
// The only state token returns on success, failed initialization or cancellation.
async fn init_once(o: Once, initializer: task<i64, bool>) -> Result {
    if o.id == 0 { initializer.cancel(); return Result { .. }; } let c = channel::Channel<State> { id: o.id };
    let current, ok = await channel::recv_async(c); if !ok { initializer.cancel(); return Result { .. }; }
    var state = current;
    defer { channel::try_send(c, state); }
    if state.ready { initializer.cancel(); return Result { status: 0, value: state.value, .. }; }
    let value, success = await initializer;
    if !success { return Result { status: 2, .. }; }
    state.ready = true; state.value = value; return Result { status: 0, value: value, initialized: true };
}
