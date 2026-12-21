namespace distributed_idempotency;

import std;
import .internal.distributed_idempotency_core;

struct IdemStore {
    cap:     i64    = 4,
    len:     i64    = 0,
    keys:    i64[8] = [0; 8],
    hashes:  i64[8] = [0; 8],
    results: i64[8] = [0; 8],
}

struct BeginReply {
    ok:         bool = false,
    rc:         i64  = 0,
    replayed:   bool = false,
    result_val: i64  = 0,
}

fn idempotency_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid idempotency key or payload hash"; }
    if rc == 2 { return "idempotency key reused with conflicting payload"; }
    return "idempotency store full";
}

fn begin_once(st: IdemStore&, key_id: i64, payload_hash: i64, res_val: i64) -> BeginReply {
    if !distributed_idempotency_core::valid_req(key_id, payload_hash) || st.cap <= 0 || st.cap > 8 {
        return BeginReply { ok: false, rc: 1, replayed: false, result_val: 0 };
    }
    for i in 0..st.len {
        if st.keys[(i) & 7] == key_id {
            if st.hashes[i] == payload_hash {
                return BeginReply { ok: true, rc: 0, replayed: true, result_val: st.results[(i) & 7] };
            }
            return BeginReply { ok: false, rc: 2, replayed: false, result_val: 0 };
        }
    }
    if st.len >= st.cap {
        return BeginReply { ok: false, rc: 3, replayed: false, result_val: 0 };
    }
    st.keys[(st.len) & 7] = key_id;
    st.hashes[(st.len) & 7] = payload_hash;
    st.results[(st.len) & 7] = res_val;
    st.len += 1;
    return BeginReply { ok: true, rc: 0, replayed: false, result_val: res_val };
}
