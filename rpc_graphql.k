namespace rpc_graphql;
import std;
import .internal.rpc_graphql_core;

struct QueryExec {
    ok:          bool = false,
    rc:          i64  = 0,
    is_mutation: bool = false,
    depth:       i64  = 0,
    fields:      i64  = 0,
}

inline fn graphql_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "syntax_error_or_empty_selection"; }
    if rc == 2 { return "mutation_forbidden_readonly"; }
    if rc == 3 { return "query_depth_limit_exceeded"; }
    if rc == 4 { return "query_field_limit_exceeded"; }
    return "unknown_graphql_error";
}

inline fn execute_query(
    query_doc:  const u8[:],
    max_depth:  i64,
    max_fields: i64,
    read_only:  bool,
) -> QueryExec {
    var op_kind: i64 = 0;
    var max_d:   i64 = 0;
    var fcnt:    i64 = 0;
    if max_depth < 1 || max_fields < 1 || !rpc_graphql_core::analyze_query(query_doc, op_kind, max_d, fcnt) {
        return QueryExec { ok: false, rc: 1, .. };
    }
    let is_mut = op_kind == 2;
    if read_only && is_mut {
        return QueryExec { ok: false, rc: 2, is_mutation: true, depth: max_d, fields: fcnt };
    }
    if max_d > max_depth {
        return QueryExec { ok: false, rc: 3, is_mutation: is_mut, depth: max_d, fields: fcnt };
    }
    if fcnt > max_fields {
        return QueryExec { ok: false, rc: 4, is_mutation: is_mut, depth: max_d, fields: fcnt };
    }
    return QueryExec { ok: true, rc: 0, is_mutation: is_mut, depth: max_d, fields: fcnt };
}
