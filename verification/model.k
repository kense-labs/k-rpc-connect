import std;
import rpc_connect from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let paths = ["/pkg.Svc/Call", "/Bad/Call"];
    let ctypes = ["application/json", "application/grpc", "text/html"];
    let tms = [0, 100, 60000, 60001];
    for pi in 2 {
        for ci in 3 {
            for ti in 4 {
                for can in 2 {
                    let r = rpc_connect::dispatch_call(paths[pi], ctypes[ci], tms[ti], can == 1);
                    let exp = can == 0 && pi == 0 && ci < 2 && tms[ti] >= 1 && tms[ti] <= 60000;
                    let post = if exp {
                        r.rc == 0 && r.protocol > 0 && r.effective_timeout_ms == tms[ti]
                    } else {
                        r.rc != 0 && r.protocol == 0
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
