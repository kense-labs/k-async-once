import std;
import async_once from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
async fn one() -> i64, bool { return 11, true; }
async fn two() -> i64, bool { return 22, true; }
async fn fail() -> i64, bool { return 33, false; }
async fn main() {
    for mask in 256 {
        var o = async_once::open_once(); var cached = 0; var ok = true; var want = false; var actual = false; var closed = false;
        for j in 4 {
            let op = (mask >> (2 * j)) & 3;
            if op == 3 { async_once::close_once(o); closed = true; }
            var result = async_once::Result { .. };
            if op == 0 { result = await async_once::init_once(o, one()); }
            else if op == 1 { result = await async_once::init_once(o, two()); }
            else { result = await async_once::init_once(o, fail()); }
            let first = !closed && cached == 0 && op < 2; if first { cached = 11 * (op + 1); }
            want = !closed && cached != 0; actual = result.status == 0;
            if want != actual || result.initialized != first || result.value != (if want { cached } else { 0 }) || result.status != (if closed { 1 } else { if want { 0 } else { 2 } }) { ok = false; }
        }
        if !closed { async_once::close_once(o); } law(mask, want, actual, ok);
    }
}
