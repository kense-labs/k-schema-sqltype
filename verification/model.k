import std;
import schema_sqltype from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for t_i in 8 {
        for nn in 2 {
            let st = if t_i == 0 { "BIGINT" }
                else if t_i == 1 { "BOOLEAN" }
                else if t_i == 2 { "TEXT" }
                else if t_i == 3 { "BYTEA" }
                else if t_i == 4 { "VARCHAR(64)" }
                else if t_i == 5 { "VARCHAR(0)" }
                else if t_i == 6 { "VARCHAR(99999)" }
                else { "MONEY" };
            let expected = t_i <= 4;
            var ct = schema_sqltype::ColumnType { .. };
            let rc = schema_sqltype::map_column(st, nn == 1, ct);
            let actual = rc == 0;
            let post = if expected {
                ct.k_type.len > 0 && ct.nullable == (nn == 0)
            } else {
                ct.k_type[..] == "" && rc != 0
            };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }
}
