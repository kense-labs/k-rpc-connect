namespace rpc_connect_core;
import std;

// Protocol ID: 1=connect+json, 2=connect+proto, 3=grpc, 4=grpc-web, 0=unsupported
inline fn detect_protocol(ctype: const u8[:]) -> i64 {
    if ctype == "application/json" || ctype == "application/connect+json" { return 1; }
    if ctype == "application/proto" || ctype == "application/connect+proto" { return 2; }
    if ctype == "application/grpc" { return 3; }
    if ctype == "application/grpc-web" { return 4; }
    return 0;
}

// Validate "/pkg.Service/Method"
inline fn valid_proc_path(path: const u8[:]) -> bool {
    if path.len < 5 || path[0] != 47 { return false; }
    var second_slash: i64 = -1;
    var has_dot = false;
    for i in 1..path.len {
        let c = path[i];
        if c == 47 {
            if second_slash >= 0 { return false; }
            second_slash = i;
        } else if c == 46 {
            if second_slash < 0 { has_dot = true; }
        } else {
            let ok = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 95;
            if !ok { return false; }
        }
    }
    return second_slash > 2 && second_slash + 1 < path.len && has_dot;
}
