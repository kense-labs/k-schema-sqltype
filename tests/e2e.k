import std;
import schema_sqltype from "..";

fn main() {
    var ct = schema_sqltype::ColumnType { .. };
    assert(schema_sqltype::map_column("BIGINT", true, ct) == 0 && ct.k_type[..] == "i64" && !ct.nullable);
    assert(schema_sqltype::map_column("VARCHAR(255)", false, ct) == 0 && ct.max_len == 255 && ct.nullable);

    let rc_v = schema_sqltype::map_column("VARCHAR(0)", true, ct);
    assert(rc_v == 1 && schema_sqltype::sqltype_diagnostic(rc_v) == "invalid_varchar_length");

    assert(schema_sqltype::map_column("XML", false, ct) == 2);
    assert(schema_sqltype::map_column("BOOLEAN", true, ct) == 0 && ct.k_type[..] == "bool");
    assert(schema_sqltype::map_column("TEXT", false, ct) == 0 && ct.k_type[..] == "const u8[:]");
    assert(schema_sqltype::map_column("BYTEA", true, ct) == 0 && ct.k_type[..] == "u8[>..]");
    assert(schema_sqltype::map_column("VARCHAR(12", true, ct) == 1);
    assert(schema_sqltype::map_column("VARCHAR()", true, ct) == 1);
    assert(schema_sqltype::sqltype_diagnostic(0) == "ok");
    assert(schema_sqltype::sqltype_diagnostic(2) == "unsupported_sql_type");
    print("E2E OK");
}
