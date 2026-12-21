namespace distributed_idempotency_core;

import std;

inline fn valid_req(key_id: i64, payload_hash: i64) -> bool {
    return key_id > 0 && payload_hash > 0;
}
