namespace async_once;
import std;
import channel;
struct State { ready: bool = false, value: i64 = 0 }
struct Once { id: u64 = 0 }
struct Result { status: i64 = 1, value: i64 = 0, initialized: bool = false }

inline fn once_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "closed"; }
    return "initializer failed";
}

inline fn is_open(o: Once&) -> bool {
    return o.id != 0;
}

inline fn open_once() -> Once {
    let c = channel::open<State>(1);
    if channel::try_send(c, State { .. }) != 1 { channel::release(c); return Once { .. }; }
    return Once { id: c.id };
}

inline fn close_once(o: Once&) -> bool {
    if o.id == 0 { return false; }
    let c = channel::Channel<State> { id: o.id };
    channel::close(c);
    channel::release(c);
    o.id = 0;
    return true;
}

inline fn try_get(o: Once) -> i64, bool {
    if o.id == 0 { return 0, false; }
    let c = channel::Channel<State> { id: o.id };
    let current, rc = channel::try_recv(c);
    if rc != 1 { return 0, false; }
    let ready = current.ready;
    let val = current.value;
    let _ = channel::try_send(c, current);
    return if ready { val } else { 0 }, ready;
}

inline fn is_initialized(o: Once) -> bool {
    let _, ok = try_get(o);
    return ok;
}

inline fn set_once(o: Once, value: i64) -> Result {
    if o.id == 0 { return Result { .. }; }
    let c = channel::Channel<State> { id: o.id };
    let current, rc = channel::try_recv(c);
    if rc != 1 { return Result { .. }; }
    if current.ready {
        let _ = channel::try_send(c, current);
        return Result { status: 0, value: current.value, initialized: false };
    }
    let _ = channel::try_send(c, State { ready: true, value: value });
    return Result { status: 0, value: value, initialized: true };
}

// The only state token returns on success, failed initialization or cancellation.
async fn init_once(o: Once, initializer: task<i64, bool>) -> Result {
    if o.id == 0 { initializer.cancel(); return Result { .. }; }
    let c = channel::Channel<State> { id: o.id };
    let current, ok = await channel::recv_async(c);
    if !ok { initializer.cancel(); return Result { .. }; }
    var state = current;
    defer { channel::try_send(c, state); }
    if state.ready { initializer.cancel(); return Result { status: 0, value: state.value, .. }; }
    let value, success = await initializer;
    if !success { return Result { status: 2, .. }; }
    state.ready = true;
    state.value = value;
    return Result { status: 0, value: value, initialized: true };
}
