import std;
import async_once from "..";
import channel;
import os;
import tasks;
async fn slow() -> i64, bool { let _ = await delay_ms(1000); return 7, true; }
async fn good(ch: channel::Channel<i64>) -> i64, bool { assert(channel::try_send(ch, 1) == 1); let _ = await delay_ms(2); return 42, true; }
async fn bad() -> i64, bool { return 99, false; }
async fn main() {
    let events = channel::open<i64>(4);
    var o = async_once::open_once();
    assert(async_once::is_open(o) && !async_once::is_initialized(o));
    let cancelled, completed = await tasks::timeout(async_once::init_once(o, slow()), 2); assert(!completed);
    let failed = await async_once::init_once(o, bad()); assert(async_once::once_diagnostic(failed.status) == "initializer failed");
    let a, b, c = await tasks::join3(async_once::init_once(o, good(events)), async_once::init_once(o, good(events)), async_once::init_once(o, good(events)));
    assert(a.value == 42 && b.value == 42 && c.value == 42 && (if a.initialized { 1 } else { 0 }) + (if b.initialized { 1 } else { 0 }) + (if c.initialized { 1 } else { 0 }) == 1);
    let gv, gok = async_once::try_get(o);
    assert(gok && gv == 42 && async_once::is_initialized(o));
    let again = await async_once::init_once(o, bad()); assert(again.status == 0 && again.value == 42 && !again.initialized);
    assert(async_once::close_once(o) && !async_once::is_open(o) && !async_once::close_once(o));
    let closed = await async_once::init_once(o, good(events)); assert(closed.status == 1);
    assert(channel::len(events) == 1); channel::close(events); channel::release(events);

    var o2 = async_once::open_once();
    let s1 = async_once::set_once(o2, 77);
    let s2 = async_once::set_once(o2, 88);
    assert(s1.status == 0 && s1.initialized && s1.value == 77);
    assert(s2.status == 0 && !s2.initialized && s2.value == 77);
    assert(async_once::close_once(o2));
    print("E2E OK");
}
