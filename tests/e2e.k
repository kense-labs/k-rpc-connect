import std;
import rpc_connect from "..";

fn main() {
    // 01: dispatch connect+json unary and grpc framed calls
    let r1 = rpc_connect::dispatch_call("/kense.v1.Echo/Say", "application/json", 5000, false);
    assert(r1.ok && r1.protocol == 1 && !r1.framed && r1.effective_timeout_ms == 5000);
    let r2 = rpc_connect::dispatch_call("/kense.v1.Echo/Say", "application/grpc", 1000, false);
    assert(r2.ok && r2.protocol == 3 && r2.framed);

    // 02: diagnostics for bad path, bad content-type, zero timeout, cancelled
    let e1 = rpc_connect::dispatch_call("/NoDot/Say", "application/grpc", 1000, false);
    assert(!e1.ok && e1.rc == 1 && rpc_connect::connect_diagnostic(e1.rc) == "invalid_procedure_path");
    let e2 = rpc_connect::dispatch_call("/a.B/C", "text/plain", 1000, false);
    assert(!e2.ok && e2.rc == 2 && rpc_connect::connect_diagnostic(e2.rc) == "unsupported_content_type");
    let e3 = rpc_connect::dispatch_call("/a.B/C", "application/grpc", 0, false);
    assert(!e3.ok && e3.rc == 3 && rpc_connect::connect_diagnostic(e3.rc) == "invalid_timeout_ms");
    let e4 = rpc_connect::dispatch_call("/a.B/C", "application/grpc", 1000, true);
    assert(!e4.ok && e4.rc == 4 && rpc_connect::connect_diagnostic(e4.rc) == "call_cancelled_before_dispatch");

    // 03: isolated replay
    let r3 = rpc_connect::dispatch_call("/a.B/C", "application/grpc-web", 60000, false);
    assert(r3.ok && r3.protocol == 4 && r3.framed);
    // diagnostic coverage
    assert(rpc_connect::connect_diagnostic(0) == "ok");
    assert(rpc_connect::connect_diagnostic(1) == "invalid_procedure_path");
    assert(rpc_connect::connect_diagnostic(2) == "unsupported_content_type");
    assert(rpc_connect::connect_diagnostic(3) == "invalid_timeout_ms");
    assert(rpc_connect::connect_diagnostic(4) == "call_cancelled_before_dispatch");
    assert(rpc_connect::connect_diagnostic(99) == "unknown_connect_error");
    assert(rpc_connect::connect_diagnostic(-1) == "unknown_connect_error");
    print("E2E OK");
}
