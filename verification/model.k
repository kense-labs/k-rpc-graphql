import std;
import rpc_graphql from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let docs = [
        "{ a }",
        "query { a { b } }",
        "query { a { b { c } } }",
        "mutation { x }",
        "query { a",
    ];
    let depths = [1, 2, 3, 1, -1];
    for di in 5 {
        for md in 1..4 {
            for ro in 2 {
                let r = rpc_graphql::execute_query(docs[di], md, 10, ro == 1);
                let exp = depths[di] > 0 && depths[di] <= md && !(di == 3 && ro == 1);
                let post = if exp {
                    r.rc == 0 && r.depth == depths[di] && r.is_mutation == (di == 3)
                } else {
                    r.rc != 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
