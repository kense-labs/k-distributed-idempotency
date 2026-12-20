import std;
import distributed_idempotency from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for k in 0..3 {
        for ph in 1..3 {
            for cap in 1..3 {
                var st = distributed_idempotency::IdemStore { cap: cap, len: 1, .. };
                st.keys[0] = 1; st.hashes[0] = 1; st.results[0] = 55;
                let exists = k == 1;
                let exp = k > 0 && ((exists && ph == 1) || (!exists && cap > 1));
                let wrep = exp && exists;
                let r = distributed_idempotency::begin_once(st, k, ph, 88);
                let post = if exp {
                    r.rc == 0 && r.replayed == wrep && r.result_val == (if wrep { 55 } else { 88 })
                } else {
                    r.rc > 0 && st.len == 1
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
