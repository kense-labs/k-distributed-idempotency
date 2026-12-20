import std;
import distributed_idempotency from "..";

fn main() {
    var st = distributed_idempotency::IdemStore { cap: 2, .. };
    let r1 = distributed_idempotency::begin_once(st, 10, 100, 42);
    assert(r1.ok && !r1.replayed && r1.result_val == 42);
    let r2 = distributed_idempotency::begin_once(st, 10, 100, 99);
    assert(r2.ok && r2.replayed && r2.result_val == 42);

    let conf = distributed_idempotency::begin_once(st, 10, 200, 99);
    assert(!conf.ok && conf.rc == 2 && st.len == 1);
    assert(distributed_idempotency::idempotency_diagnostic(conf.rc) == "idempotency key reused with conflicting payload");
    print("E2E OK");
}
