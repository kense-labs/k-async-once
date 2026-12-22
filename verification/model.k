import std;
import async_once from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
async fn initialize(v: i64, ok: bool) -> i64, bool { return v, ok; }
async fn main() {
    for mask in 256 {
        var o = async_once::open_once(); var cached = 0; var ok = async_once::is_open(o) && !async_once::is_initialized(o); var want = false; var actual = false; var closed = false;
        for j in 4 {
            let op = (mask >> (2 * j)) & 3;
            if op == 3 { async_once::close_once(o); closed = true; }
            var result = async_once::Result { .. };
            if op == 0 { result = async_once::set_once(o, 11); }
            else if op == 1 { result = async_once::set_once(o, 22); }
            else {
                let gv, gok = async_once::try_get(o);
                result = if closed { async_once::Result { status: 1, .. } } else if gok { async_once::Result { status: 0, value: gv, initialized: false } } else { async_once::Result { status: 2, .. } };
            }
            let first = !closed && cached == 0 && op < 2; if first { cached = 11 * (op + 1); }
            want = !closed && cached != 0; actual = result.status == 0;
            let gv, gok = async_once::try_get(o);
            if gok != want || (want && gv != cached) { ok = false; }
            if want != actual || result.initialized != first || result.value != (if want { cached } else { 0 }) || result.status != (if closed { 1 } else { if want { 0 } else { 2 } }) { ok = false; }
        }
        if !closed { async_once::close_once(o); }
        law(mask, want, actual, ok && !async_once::is_open(o));
    }

    // Successful publication is observable both by try_get and the next initializer.
    for first in 2 {
        var o = async_once::open_once();
        let a = await async_once::init_once(o, initialize(41, first == 1));
        let value, ready = async_once::try_get(o);
        let b = await async_once::init_once(o, initialize(42, true));
        let final_value, final_ready = async_once::try_get(o);
        let expected = if first == 1 { 41 } else { 42 };
        let first_ok = if first == 1 { a.status == 0 && a.initialized && value == 41 } else { a.status == 2 && !a.initialized };
        let ok = first_ok && b.status == 0 && b.initialized == (first == 0) && b.value == expected && final_ready && final_value == expected;
        let closed_ok = async_once::close_once(o);
        law(256 + first, first == 1, ready, ok && closed_ok);
    }
}
