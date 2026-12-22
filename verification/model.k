import std;
import schema_sqltype from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    // Retain all eight original type cases first, then append the four new types.
    let cases: i64[12] = [0, 1, 2, 3, 4, 9, 10, 11, 5, 6, 7, 8];
    for t_i in cases {
        for nn in 2 {
            let st = if t_i == 0 { "BIGINT" }
                else if t_i == 1 { "BOOLEAN" }
                else if t_i == 2 { "TEXT" }
                else if t_i == 3 { "BYTEA" }
                else if t_i == 4 { "VARCHAR(64)" }
                else if t_i == 5 { "UUID" }
                else if t_i == 6 { "DOUBLE PRECISION" }
                else if t_i == 7 { "CHAR(12)" }
                else if t_i == 8 { "JSONB" }
                else if t_i == 9 { "VARCHAR(0)" }
                else if t_i == 10 { "VARCHAR(99999)" }
                else { "MONEY" };

            let expected = t_i <= 8;
            var ct = schema_sqltype::ColumnType { .. };
            let rc = schema_sqltype::map_column(st, nn == 1, ct);
            let actual = rc == 0;
            let post = if expected {
                ct.k_type.len > 0 && ct.nullable == (nn == 0)
                    && schema_sqltype::is_supported_sql_type(st)
                    && schema_sqltype::k_to_sql_type(ct.k_type[..], ct.max_len).len > 0
                    && (schema_sqltype::is_numeric_type(ct.k_type[..]) == (t_i == 0 || t_i == 6))
                    && (schema_sqltype::column_is_variable_length(ct) == (t_i == 2 || t_i == 3 || t_i == 4 || t_i == 7 || t_i == 8))
            } else {
                ct.k_type[..] == "" && rc != 0 && !schema_sqltype::is_supported_sql_type(st)
            };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }
}
