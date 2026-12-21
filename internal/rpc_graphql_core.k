namespace rpc_graphql_core;
import std;

inline fn is_ident(c: u8) -> bool {
    return (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 95;
}

// Parse query structure; returns op_kind (1=query, 2=mutation, 0=invalid), max_depth, field_count
inline fn analyze_query(q: const u8[:], op_kind: i64&, max_depth: i64&, fields: i64&) -> bool {
    var i: i64 = 0;
    while i < q.len && (q[i] == 32 || q[i] == 10 || q[i] == 9) { i += 1; }
    if i >= q.len { return false; }

    op_kind = 1;
    if i + 8 <= q.len && q[i..i + 8] == "mutation" {
        op_kind = 2;
        i += 8;
    } else if i + 5 <= q.len && q[i..i + 5] == "query" {
        op_kind = 1;
        i += 5;
    }

    var depth:  i64 = 0;
    var best_d: i64 = 0;
    var fcnt:   i64 = 0;
    var seen_brace = false;
    var in_tok = false;
    while i < q.len {
        let c = q[i];
        if c == 123 { // '{'
            in_tok = false;
            depth += 1;
            seen_brace = true;
            if depth > best_d { best_d = depth; }
        } else if c == 125 { // '}'
            in_tok = false;
            depth -= 1;
            if depth < 0 { return false; }
        } else if is_ident(c) {
            if depth > 0 && !in_tok {
                fcnt += 1;
                in_tok = true;
            }
        } else {
            in_tok = false;
        }
        i += 1;
    }
    if depth != 0 || !seen_brace || fcnt == 0 { return false; }
    max_depth = best_d;
    fields = fcnt;
    return true;
}
