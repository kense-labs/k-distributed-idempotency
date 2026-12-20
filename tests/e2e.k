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
    // diagnostic coverage
    assert(distributed_idempotency::idempotency_diagnostic(0) == "ok");
    assert(distributed_idempotency::idempotency_diagnostic(1) == "invalid idempotency key or payload hash");
    assert(distributed_idempotency::idempotency_diagnostic(2) == "idempotency key reused with conflicting payload");
    assert(distributed_idempotency::idempotency_diagnostic(99) == "idempotency store full");
    assert(distributed_idempotency::idempotency_diagnostic(-1) == "idempotency store full");
    // edge coverage
    let e_inv = distributed_idempotency::begin_once(st, 0, 100, 1);
    assert(!e_inv.ok && e_inv.rc == 1);
    assert(distributed_idempotency::begin_once(st, 20, 100, 2).ok);
    let e_full = distributed_idempotency::begin_once(st, 30, 100, 3);
    assert(!e_full.ok && e_full.rc == 3);
    print("E2E OK");
}
