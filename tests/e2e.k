import std;
import rpc_graphql from "..";

fn main() {
    // 01: valid nested query & writable mutation
    let r1 = rpc_graphql::execute_query("query { user { id name } }", 2, 10, true);
    assert(r1.ok && !r1.is_mutation && r1.depth == 2 && r1.fields == 3);
    let r2 = rpc_graphql::execute_query("mutation { setName { ok } }", 2, 10, false);
    assert(r2.ok && r2.is_mutation && r2.depth == 2);

    // 02: diagnostics for read-only mutation, depth breach, unbalanced braces
    let e1 = rpc_graphql::execute_query("mutation { setName { ok } }", 3, 10, true);
    assert(!e1.ok && e1.rc == 2 && rpc_graphql::graphql_diagnostic(e1.rc) == "mutation_forbidden_readonly");
    let e2 = rpc_graphql::execute_query("query { a { b { c } } }", 2, 10, true);
    assert(!e2.ok && e2.rc == 3 && rpc_graphql::graphql_diagnostic(e2.rc) == "query_depth_limit_exceeded");
    let e3 = rpc_graphql::execute_query("query { a { b }", 5, 10, true);
    assert(!e3.ok && e3.rc == 1 && rpc_graphql::graphql_diagnostic(e3.rc) == "syntax_error_or_empty_selection");

    // 03: isolated replay
    let r3 = rpc_graphql::execute_query("{ ping }", 1, 1, true);
    assert(r3.ok && r3.depth == 1 && r3.fields == 1);
    // diagnostic coverage
    assert(rpc_graphql::graphql_diagnostic(0) == "ok");
    assert(rpc_graphql::graphql_diagnostic(1) == "syntax_error_or_empty_selection");
    assert(rpc_graphql::graphql_diagnostic(2) == "mutation_forbidden_readonly");
    assert(rpc_graphql::graphql_diagnostic(3) == "query_depth_limit_exceeded");
    assert(rpc_graphql::graphql_diagnostic(4) == "query_field_limit_exceeded");
    assert(rpc_graphql::graphql_diagnostic(99) == "unknown_graphql_error");
    assert(rpc_graphql::graphql_diagnostic(-1) == "unknown_graphql_error");
    // edge coverage
    let e4 = rpc_graphql::execute_query("query { a b c }", 2, 2, true);
    assert(!e4.ok && e4.rc == 4 && rpc_graphql::graphql_diagnostic(e4.rc) == "query_field_limit_exceeded");
    print("E2E OK");
}
