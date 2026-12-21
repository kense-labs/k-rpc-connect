namespace rpc_connect;
import std;
import .internal.rpc_connect_core;

struct DispatchResult {
    ok:                   bool = false,
    rc:                   i64  = 0,
    protocol:             i64  = 0,
    framed:               bool = false,
    effective_timeout_ms: i64  = 0,
}

inline fn connect_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_procedure_path"; }
    if rc == 2 { return "unsupported_content_type"; }
    if rc == 3 { return "invalid_timeout_ms"; }
    if rc == 4 { return "call_cancelled_before_dispatch"; }
    return "unknown_connect_error";
}

inline fn dispatch_call(
    path:         const u8[:],
    content_type: const u8[:],
    timeout_ms:   i64,
    cancelled:    bool,
) -> DispatchResult {
    if cancelled {
        return DispatchResult { ok: false, rc: 4, .. };
    }
    if !rpc_connect_core::valid_proc_path(path) {
        return DispatchResult { ok: false, rc: 1, .. };
    }
    let proto = rpc_connect_core::detect_protocol(content_type);
    if proto == 0 {
        return DispatchResult { ok: false, rc: 2, .. };
    }
    if timeout_ms <= 0 || timeout_ms > 60000 {
        return DispatchResult { ok: false, rc: 3, .. };
    }
    let framed = proto >= 3 || content_type == "application/connect+json" || content_type == "application/connect+proto";
    return DispatchResult {
        ok:                   true,
        rc:                   0,
        protocol:             proto,
        framed:               framed,
        effective_timeout_ms: timeout_ms,
    };
}
